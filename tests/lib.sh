#!/usr/bin/env bash
# Shared helpers for the headless test harness.
#
# Spins up a nested-free sway on the headless wlroots backend, a private
# session D-Bus and the shell in demo mode, so every screen can be captured
# without a GPU or a real session.
#
# Requirements: sway, grim, quickshell (qs) and, for video, wf-recorder + ffmpeg.
# Without a GPU set MESA_EGL_VENDOR to Mesa's 50_mesa.json to render on llvmpipe.

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT:-$REPO/docs/screenshots}"
RUN="${RUN:-/tmp/cassette-test}"
WIDTH="${WIDTH:-1440}"
HEIGHT="${HEIGHT:-900}"

export XDG_RUNTIME_DIR="$RUN/xdg"
export CASSETTE_DEMO=1
export CASSETTE_CONFIG_DIR="$RUN/config"
export CASSETTE_CACHE_DIR="$RUN/cache"
export QT_QPA_PLATFORM=wayland
export LANG="${LANG:-C.UTF-8}"
if [[ -n "${MESA_EGL_VENDOR:-}" ]]; then
    export __EGL_VENDOR_LIBRARY_FILENAMES="$MESA_EGL_VENDOR" LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe
fi

log() { printf '\033[1;35m[cassette]\033[0m %s\n' "$*" >&2; }

start_session() {
    rm -rf "$RUN"
    mkdir -p "$XDG_RUNTIME_DIR" "$CASSETTE_CONFIG_DIR" "$CASSETTE_CACHE_DIR" "$OUT"
    chmod 700 "$XDG_RUNTIME_DIR"
    # Skip the first-run wizard unless a test asks for it (tests/welcome.sh).
    [[ "${FIRST_RUN:-0}" == 1 ]] || echo '{"welcomeDone": true}' > "$CASSETTE_CONFIG_DIR/config.json"

    dbus-daemon --session --address="unix:path=$XDG_RUNTIME_DIR/bus" --fork --nopidfile >/dev/null
    export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"

    cat > "$RUN/sway.conf" <<EOF
output HEADLESS-1 resolution ${WIDTH}x${HEIGHT} bg #000000 solid_color
default_border none
for_window [title="cassette · Ajustes"] floating enable, resize set 1120 760, move position center
EOF
    WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 \
        sway -c "$RUN/sway.conf" > "$RUN/sway.log" 2>&1 &
    for _ in $(seq 50); do
        WAYLAND_DISPLAY=$(ls "$XDG_RUNTIME_DIR" 2>/dev/null | grep -m1 '^wayland-[0-9]*$' || true)
        [[ -n "$WAYLAND_DISPLAY" ]] && break
        sleep 0.1
    done
    export WAYLAND_DISPLAY
    log "sway headless en $WAYLAND_DISPLAY (${WIDTH}x${HEIGHT})"
}

start_shell() {
    qs -p "$REPO" > "$RUN/shell.log" 2>&1 &
    sleep "${BOOT_WAIT:-8}"
    if grep -aq "has crashed" "$RUN/shell.log"; then
        log "el shell se cayó:"; cat "$RUN/shell.log" >&2; exit 1
    fi
    log "shell arriba"
}

ipc() { qs -p "$REPO" ipc call cassette "$@" >/dev/null; }
status() { qs -p "$REPO" ipc call cassette status; }

shot() {
    sleep "${SETTLE:-1.4}"
    grim "$OUT/$1.png"
    log "captura $1.png"
}

qml_errors() {
    grep -aE "WARN|ERROR" "$RUN/shell.log" | grep -avE "textinput|pipewire|DBus|FileView|dropped operation|Mpris|notification server|Registration will be attempted" || true
}

stop_all() {
    pkill -f "qs -p $REPO" 2>/dev/null || true
    pkill -f "sway -c $RUN/sway.conf" 2>/dev/null || true
    pkill -f "dbus-daemon --session --address=unix:path=$XDG_RUNTIME_DIR/bus" 2>/dev/null || true
}
