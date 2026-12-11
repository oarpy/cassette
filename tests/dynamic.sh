#!/usr/bin/env bash
# Checks the matugen pipeline: picks each bundled wallpaper, switches to the
# dynamic palette and captures how several styles translate the same colours.
source "$(dirname "$0")/lib.sh"
trap stop_all EXIT

start_session
start_shell

for wp in "$REPO"/assets/wallpapers/*.png; do
    name=$(basename "$wp" .png)
    ipc setWallpaper "$wp"
    sleep 6
    ipc setPalette dynamic
    for style in ${STYLES:-expressive glass pill terminal}; do
        ipc setStyle "$style"
        SETTLE=2 shot "dynamic-$name-$style"
    done
done
qml_errors
