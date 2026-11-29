#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$(realpath "${BASH_SOURCE[0]}")")" && pwd)"

# Set library paths for bundled QML shims
export QML2_IMPORT_PATH="$DIR/imports${QML2_IMPORT_PATH:+:$QML2_IMPORT_PATH}"
export QML_XHR_ALLOW_FILE_READ=1

# Detect session type
if [ -z "${XDG_SESSION_TYPE:-}" ]; then
    session_id="$(loginctl show-user "${USER:-$(id -un)}" -p Display --value 2>/dev/null || true)"
    XDG_SESSION_TYPE="$(loginctl show-session "${session_id:-self}" -p Type --value 2>/dev/null || echo wayland)"
    export XDG_SESSION_TYPE
fi

# Resolve theme: arg -> ~/.config/qylock/theme -> default
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/qylock/theme"
if [ -n "${1:-}" ]; then
    QS_THEME="$1"
elif [ -s "$CONFIG_FILE" ]; then
    QS_THEME="$(tr -d '\r\n' < "$CONFIG_FILE")"
else
    QS_THEME="clockwork/orbital"
fi
export QS_THEME="${QS_THEME:-clockwork/orbital}"

# Resolve theme directory
if [ -d "$DIR/themes/$QS_THEME" ]; then
    export QS_THEME_PATH="$DIR/themes/$QS_THEME"
elif [ -d "$DIR/../themes/$QS_THEME" ] && [ ! -e "$DIR/themes_link" ]; then
    export QS_THEME_PATH="$DIR/../themes/$QS_THEME"
else
    export QS_THEME_PATH="$DIR/themes_link/$QS_THEME"
fi

# Clean existing lock processes
for proc in hyprlock swaylock wlogout; do
    pkill -9 -x "$proc" 2>/dev/null || true
done

# Execute lock
exec quickshell -p "$DIR/lock_shell.qml"
