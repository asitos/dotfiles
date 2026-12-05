#!/usr/bin/env bash
# Unified per-monitor brightness control: backlight for eDP-* panels, wlr-gamma-control LUT for external outputs.

set -u

SCRIPT_DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
BIN_PATH="$HOME/.local/bin/wl-gamma-dim"
SRC_PATH="$SCRIPT_DIR/wl-gamma-dim.c"
MAIN_QML="$(realpath "$HOME/.config/quickshell/Shell.qml" 2>/dev/null || echo "$HOME/.config/quickshell/Shell.qml")"

ensure_bin() {
    if [ ! -x "$BIN_PATH" ] || [ "$SRC_PATH" -nt "$BIN_PATH" ]; then
        mkdir -p "$(dirname "$BIN_PATH")"
        gcc -O2 -Wall -Wextra "$SRC_PATH" -lwayland-client -lm -o "$BIN_PATH" || return 1
    fi
}

active_monitor() {
    if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v hyprctl >/dev/null 2>&1; then
        hyprctl monitors -j 2>/dev/null | jq -r '.[] | select(.focused) | .name // empty' | head -n 1
    fi
}

is_laptop_output() {
    local mon="$1"
    [ -z "$mon" ] || [[ "$mon" == eDP-* ]]
}

clamp() {
    local val="$1" min="$2" max="$3"
    if [ "$val" -lt "$min" ]; then val="$min"; fi
    if [ "$val" -gt "$max" ]; then val="$max"; fi
    echo "$val"
}

get_brightness() {
    local mon="${1:-$(active_monitor)}"
    if is_laptop_output "$mon"; then
        if command -v brightnessctl >/dev/null 2>&1; then
            brightnessctl -m 2>/dev/null | cut -d, -f4 | tr -d '%'
        elif command -v jalpari-core >/dev/null 2>&1; then
            jalpari-core brightness get 2>/dev/null
        else
            echo 100
        fi
    else
        ensure_bin >/dev/null 2>&1 || { echo 100; return; }
        "$BIN_PATH" get "$mon" 2>/dev/null || echo 100
    fi
}

notify_osd() {
    local mon="$1" val="$2"
    if command -v quickshell >/dev/null 2>&1 && [ -f "$MAIN_QML" ]; then
        quickshell -p "$MAIN_QML" ipc call osd showBrightness "$mon" "$val" >/dev/null 2>&1 &
    fi
}

set_brightness() {
    local raw="$1" mon="${2:-$(active_monitor)}" show_osd="${3:-1}"
    if is_laptop_output "$mon"; then
        local target
        target=$(clamp "$raw" 5 100)
        if command -v brightnessctl >/dev/null 2>&1; then
            brightnessctl s "${target}%" >/dev/null 2>&1
        elif command -v jalpari-core >/dev/null 2>&1; then
            jalpari-core brightness set "$target" >/dev/null 2>&1
        fi
        [ "$show_osd" = "1" ] && [ -n "$mon" ] && notify_osd "$mon" "$target"
        echo "$target"
    else
        local target
        target=$(clamp "$raw" 10 100)
        ensure_bin || return 1
        "$BIN_PATH" set "$mon" "$target" >/dev/null
        [ "$show_osd" = "1" ] && notify_osd "$mon" "$target"
        echo "$target"
    fi
}

cmd="${1:-get}"
case "$cmd" in
    active-monitor)
        active_monitor
        ;;
    get)
        get_brightness "${2:-}"
        ;;
    set)
        val="${2:-100}"
        mon=""
        osd=1
        for arg in "${@:3}"; do
            if [ "$arg" = "--no-osd" ]; then osd=0
            elif [ -z "$mon" ]; then mon="$arg"
            fi
        done
        set_brightness "$val" "$mon" "$osd"
        ;;
    step)
        delta="${2:-0}"
        mon="${3:-$(active_monitor)}"
        cur=$(get_brightness "$mon")
        [[ "$cur" =~ ^[0-9]+$ ]] || cur=100
        next=$(( cur + delta ))
        set_brightness "$next" "$mon" 1
        ;;
    *)
        echo "Usage: $0 <get|set <pct> [mon] [--no-osd]|step <delta> [mon]|active-monitor>" >&2
        exit 1
        ;;
esac
