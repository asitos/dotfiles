#!/usr/bin/env bash

set -euo pipefail

# ==============================================================================
# CONFIGURATION
# ==============================================================================
RES="1920x1080"      # Display resolution
HIGH_HZ="144"        # Performance refresh rate
LOW_HZ="60"          # Power-saving refresh rate (fallback to safest hardware-supported minimum)
SCALE="1.20"         # Monitor scale (non-negotiable)
STATE_FILE="$HOME/.cache/hypr_college_mode"

# ==============================================================================
# COMMAND CHECKS
# ==============================================================================
# Helper to check if a command exists without failing the script due to 'set -e'
cmd_exists() {
    command -v "$1" >/dev/null 2>&1
}

if [ -n "${NIRI_SOCKET:-}" ] && cmd_exists niri; then
    COMPOSITOR="niri"
    MONITOR=$(niri msg -j outputs | jq -r 'keys[] | select(startswith("eDP"))' | head -n 1 || true)
    MONITOR=${MONITOR:-eDP-1}
elif cmd_exists hyprctl; then
    COMPOSITOR="hyprland"
    MONITOR=$(hyprctl monitors all | awk '/Monitor eDP/ {print $2}' | head -n 1 || true)
    MONITOR=${MONITOR:-eDP-1}
else
    echo "Error: neither niri nor hyprctl found!" >&2
    exit 1
fi

set_monitor_hz() {
    local target_hz="$1"
    if [ "$COMPOSITOR" = "niri" ]; then
        local mode_str
        mode_str=$(niri msg -j outputs | jq -r --arg out "$MONITOR" --argjson hz "$target_hz" '
            (.[$out].modes // [])
            | map(select(.width == 1920 and .height == 1080))
            | sort_by(((.refresh_rate / 1000) - $hz) | fabs)
            | .[0]
            | if . then "\(.width)x\(.height)@\((.refresh_rate / 1000 | tostring))" else empty end
        ')
        [ -n "$mode_str" ] && niri msg output "$MONITOR" mode "$mode_str" >/dev/null
    else
        hyprctl eval "hl.monitor({ output = '$MONITOR', mode = '${RES}@${target_hz}', scale = ${SCALE} })" >/dev/null
    fi
}

# ==============================================================================
# TOGGLE LOGIC
# ==============================================================================
if [ ! -f "$STATE_FILE" ]; then
    # ==============================
    # STATE A: POWER-SAVING (COLLEGE)
    # ==============================
    touch "$STATE_FILE"

    # Save current brightness
    if cmd_exists brightnessctl; then
        echo "BRIGHTNESS=$(brightnessctl get)" >> "$STATE_FILE"
        brightnessctl set 30% >/dev/null
    fi

    # Save bluetooth state (0 = was unblocked, 1 = was already blocked)
    if cmd_exists rfkill; then
        if rfkill list bluetooth | grep -q "Soft blocked: no"; then
            echo "BT_BLOCKED=0" >> "$STATE_FILE"
        else
            echo "BT_BLOCKED=1" >> "$STATE_FILE"
        fi
        rfkill block bluetooth
    fi

    # 1. Lower refresh rate
    set_monitor_hz "$LOW_HZ"


    # 3. Set CPU to power-saver profile
    if cmd_exists powerprofilesctl; then
        powerprofilesctl set power-saver >/dev/null
    fi

    # 4. Send desktop notification
    if cmd_exists notify-send; then
        notify-send -u low "majdoor mode"
    fi

else
    # ==============================
    # STATE B: PERFORMANCE (DEFAULT)
    # ==============================

    # Read saved states
    if [ -f "$STATE_FILE" ]; then
        # shellcheck disable=SC1090
        source "$STATE_FILE"
        rm -f "$STATE_FILE"
    fi

    # Restore brightness
    if cmd_exists brightnessctl && [ -n "${BRIGHTNESS:-}" ]; then
        brightnessctl set "$BRIGHTNESS" >/dev/null
    fi

    # Restore bluetooth (only unblock if it was previously unblocked)
    if cmd_exists rfkill && [ "${BT_BLOCKED:-0}" = "0" ]; then
        rfkill unblock bluetooth
    fi

    # 1. Restore high refresh rate
    set_monitor_hz "$HIGH_HZ"


    # 3. Restore CPU governor to balanced
    if cmd_exists powerprofilesctl; then
        powerprofilesctl set balanced >/dev/null
    fi

    # 4. Send desktop notification
    if cmd_exists notify-send; then
        notify-send -u low "masti mode"
    fi
fi
