#!/usr/bin/env bash
# Toggle blue-light filter cleanly on both Hyprland (hyprshade) and Niri (jalpari gamma).

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v hyprshade >/dev/null 2>&1; then
    if [ "$(hyprshade current)" = "blue-light-filter" ]; then
        hyprshade on vibrance
        notify-send -t 1500 "Night Light" "Off (Vibrance active)" -h string:x-canonical-private-synchronous:nightlight
    else
        hyprshade on blue-light-filter
        notify-send -t 1500 "Night Light" "On (Blue light filter active)" -h string:x-canonical-private-synchronous:nightlight
    fi
elif command -v jalpari >/dev/null 2>&1; then
    if [ "$(jalpari display gamma status 2>/dev/null)" = "running" ]; then
        jalpari display gamma stop >/dev/null 2>&1
        notify-send -t 1500 "Night Light" "Off" -h string:x-canonical-private-synchronous:nightlight
    else
        jalpari display gamma set 4500 >/dev/null 2>&1
        notify-send -t 1500 "Night Light" "On (4500K)" -h string:x-canonical-private-synchronous:nightlight
    fi
fi
