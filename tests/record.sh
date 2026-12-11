#!/usr/bin/env bash
# Records a choreographed tour of the shell (styles, palettes, panels, lock)
# to docs/videos/tour.mp4 so transitions can be reviewed frame by frame.
source "$(dirname "$0")/lib.sh"
trap stop_all EXIT

VIDEO_DIR="${VIDEO_DIR:-$REPO/docs/videos}"
mkdir -p "$VIDEO_DIR"

start_session
start_shell

raw="$RUN/tour.mkv"
wf-recorder -y -f "$raw" -r 30 > "$RUN/recorder.log" 2>&1 &
rec=$!
sleep 2

step() { ipc "$@"; sleep "${PAUSE:-1.6}"; }

for style in expressive pill glass block terminal y2k pixel clay; do
    step setStyle "$style"
    sleep 1
    step launcher
    step closeAll
    step controlCenter
    step closeAll
    step setPalette 1
    step setPalette 0
done

step setStyle expressive
step testNotify calendar
step testNotify message
PAUSE=0.6 step volume 0.1
PAUSE=0.6 step volume 0.1
PAUSE=2 step brightness -0.2
step lock
sleep 1.5
step unlock
sleep 1.5

kill -INT "$rec"
wait "$rec" || true

# Re-encode to a small, widely playable MP4.
ffmpeg -loglevel error -y -i "$raw" -c:v libx264 -preset veryslow -crf 30 -pix_fmt yuv420p -movflags +faststart -vf "scale=1280:-2" "$VIDEO_DIR/tour.mp4"
log "video: $VIDEO_DIR/tour.mp4 ($(du -h "$VIDEO_DIR/tour.mp4" | cut -f1))"
