#!/usr/bin/env bash

entries="Lock\nSuspend\nLogout\nReboot\nShutdown"
selected=$(echo -e "$entries" | tofi --prompt-text "Session: ")

case "$selected" in
    *Lock*)
        ~/.config/qylock/lock.sh
        ;;
    *Suspend*)
        systemctl suspend
        ;;
    *Logout*)
        if [ -n "${NIRI_SOCKET:-}" ] || pgrep -x niri >/dev/null 2>&1; then
            niri msg action quit --skip-confirmation
        elif [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || pgrep -x Hyprland >/dev/null 2>&1; then
            hyprctl dispatch exit
        else
            loginctl terminate-session "${XDG_SESSION_ID:-self}"
        fi
        ;;
    *Reboot*)
        systemctl reboot
        ;;
    *Shutdown*)
        systemctl poweroff
        ;;
esac
