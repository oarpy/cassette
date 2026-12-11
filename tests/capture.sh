#!/usr/bin/env bash
# Captures every screen of every style (and the four palettes + dynamic) into
# docs/screenshots. Usage: tests/capture.sh [style ...]
source "$(dirname "$0")/lib.sh"
trap stop_all EXIT

STYLES=("${@:-expressive pill glass block terminal y2k pixel clay}")
read -r -a STYLES <<< "${STYLES[*]}"

start_session
start_shell

for style in "${STYLES[@]}"; do
    ipc setStyle "$style"; ipc setPalette 0
    SETTLE=2.2 shot "$style-desktop"

    ipc launcher;      shot "$style-launcher";      ipc closeAll
    ipc controlCenter; shot "$style-controlcenter"; ipc closeAll
    ipc testNotify calendar; SETTLE=1.2 shot "$style-notification"
    ipc clearNotifications
    ipc volume 0.1;    SETTLE=0.5 shot "$style-osd"
    ipc settings style; SETTLE=1.8 shot "$style-settings"; ipc closeSettings
    ipc lock;          SETTLE=2.2 shot "$style-lock";   ipc unlock
    for p in 1 2 3; do
        ipc setPalette "$p"; SETTLE=1.2 shot "$style-palette$p"
    done
    ipc setPalette 0
done

errors=$(qml_errors)
if [[ -n "$errors" ]]; then
    log "advertencias de QML:"; echo "$errors" >&2
fi
