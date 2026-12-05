#!/usr/bin/env bash
# Shared helper to launch/focus a workspace app on Hyprland (special workspace) or Niri (named workspace).

set -u

PROC_LIST="$1"
APP_CMD="$2"
SINGLETON_GLOB="$3"
WORKSPACE="$4"

is_running=false
for proc_name in $PROC_LIST; do
    if pgrep -x "$proc_name" >/dev/null 2>&1; then
        is_running=true
        break
    fi
done

if [ "$is_running" = false ] && command -v "$APP_CMD" >/dev/null 2>&1; then
    if [ -n "$SINGLETON_GLOB" ]; then
        # shellcheck disable=SC2086
        rm -f $SINGLETON_GLOB
    fi
    "$APP_CMD" >/dev/null 2>&1 &
    sleep 0.5
fi

if [ -n "${NIRI_SOCKET:-}" ] && command -v niri >/dev/null 2>&1; then
    focused_ws=""
    if command -v jq >/dev/null 2>&1; then
        focused_ws="$(niri msg -j workspaces 2>/dev/null | jq -r '.[] | select(.is_focused) | .name // empty')"
    fi
    if [ "$focused_ws" = "$WORKSPACE" ]; then
        niri msg action focus-workspace-previous >/dev/null 2>&1
    else
        niri msg action focus-workspace "$WORKSPACE" >/dev/null 2>&1
    fi
elif command -v hyprctl >/dev/null 2>&1; then
    hyprctl eval "local ok, m = pcall(require, \"hyprland_modules/Monitors\"); if ok and type(m) == \"table\" and m.toggle_special then m.toggle_special(\"$WORKSPACE\") else hl.dispatch(hl.dsp.workspace.toggle_special(\"$WORKSPACE\")) end" >/dev/null 2>&1
fi
