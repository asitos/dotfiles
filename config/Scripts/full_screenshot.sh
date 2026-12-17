#!/usr/bin/env bash

set -euo pipefail

DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"

TIME=$(date +"%d-%m-%Y_%H-%M-%S")
FILE="$DIR/Screenshot_${TIME}.png"

focused_output() {
    if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v hyprctl >/dev/null 2>&1; then
        hyprctl monitors -j 2>/dev/null | jq -r '.[] | select(.focused) | .name // empty' | head -n 1
    elif [ -n "${NIRI_SOCKET:-}" ] && command -v niri >/dev/null 2>&1; then
        niri msg -j focused-output 2>/dev/null | jq -r '.name // empty' | head -n 1
    fi
}

GRIM_ARGS=()
if [ "${1:-}" != "--all" ]; then
    MON="$(focused_output || true)"
    [ -n "$MON" ] && GRIM_ARGS+=(-o "$MON")
fi

if grim "${GRIM_ARGS[@]}" - | tee "$FILE" | wl-copy; then
    notify-send -t 800 "screenshot captured" "saved to $(basename "$FILE")\ncopied to clipboard!"
else
    notify-send "screenshot failed" "could not capture screen."
    exit 1
fi
