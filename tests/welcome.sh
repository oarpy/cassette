#!/usr/bin/env bash
# First-run wizard: starts with an empty config (so the wizard must open by
# itself), captures every step in each style and checks that finishing it
# persists welcomeDone. With RECORD=1 also records docs/videos/welcome.mp4.
# Usage: tests/welcome.sh [style ...]
export FIRST_RUN=1
source "$(dirname "$0")/lib.sh"
trap stop_all EXIT

STYLES=("${@:-expressive pill glass block terminal y2k pixel clay}")
read -r -a STYLES <<< "${STYLES[*]}"
VIDEO_DIR="${VIDEO_DIR:-$REPO/docs/videos}"

start_session
# Fresh config (welcomeDone unset) pointing the wallpaper picker at the samples.
printf '{"wallpaperDir": "%s"}\n' "$REPO/assets/wallpapers" > "$CASSETTE_CONFIG_DIR/config.json"
start_shell

if [[ "${RECORD:-0}" == 1 ]]; then
    mkdir -p "$VIDEO_DIR"
    wf-recorder -y -f "$RUN/welcome.mkv" -r 30 > "$RUN/recorder.log" 2>&1 &
    rec=$!
    sleep 1.5
fi

# No ipc call yet: the wizard has to be on screen on its own.
SETTLE=2.5 shot "welcome-firstrun"
status | grep -q '"welcome":true' || { log "ERROR: la bienvenida no se abrió en el primer inicio"; exit 1; }

for style in "${STYLES[@]}"; do
    ipc setStyle "$style"; ipc setPalette 0
    for step in 0 1 2 3 4 5; do
        ipc welcomeStep "$step"
        SETTLE=2 shot "welcome-$style-$step"
    done
done

# Walk through like a user would: pick a style and a palette mid-wizard.
ipc welcomeStep 1; sleep 1.5
ipc setStyle expressive; sleep 1.5
ipc welcomeStep 2; sleep 1.5
ipc setPalette 2; sleep 1.5
ipc welcomeStep 5; sleep 2
ipc closeWelcome; sleep 1.5
SETTLE=0.5 shot "welcome-closed"

if [[ -n "${rec:-}" ]]; then
    kill -INT "$rec"; wait "$rec" || true
    ffmpeg -loglevel error -y -i "$RUN/welcome.mkv" -c:v libx264 -preset veryslow -crf 30 -pix_fmt yuv420p \
        -movflags +faststart -vf "scale=1280:-2" "$VIDEO_DIR/welcome.mp4"
    log "video: $VIDEO_DIR/welcome.mp4 ($(du -h "$VIDEO_DIR/welcome.mp4" | cut -f1))"
fi

sleep 1
if grep -q '"welcomeDone": *true' "$CASSETTE_CONFIG_DIR/config.json"; then
    log "welcomeDone quedó guardado"
else
    log "ERROR: welcomeDone no se guardó"; cat "$CASSETTE_CONFIG_DIR/config.json" >&2; exit 1
fi

# Second start: the wizard must stay closed (guards the config-load race).
pkill -f "qs -p $REPO" || true
while pgrep -f "qs -p $REPO" >/dev/null; do sleep 0.2; done
sleep 1   # let D-Bus release the notification server name
start_shell
if status | grep -q '"welcome":false'; then
    log "segundo inicio: la bienvenida no reaparece"
else
    log "ERROR: la bienvenida reapareció en el segundo inicio"; exit 1
fi

errors=$(qml_errors)
if [[ -n "$errors" ]]; then
    log "advertencias de QML:"; echo "$errors" >&2
fi
