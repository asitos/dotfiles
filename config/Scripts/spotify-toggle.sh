#!/usr/bin/env bash

exec bash "$(dirname "$(realpath "${BASH_SOURCE[0]}")")/_toggle_workspace_app.sh" \
    "spotify" \
    "spotify" \
    "$HOME/.cache/spotify/Singleton*" \
    "spotify"
