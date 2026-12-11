#!/usr/bin/env bash
# Runs greeter/cassette-greeter the way greetd does: it must write its own
# compositor config (with the keyboard layout from greeter.env), start the
# greeter inside it, and once the login is handed to greetd, the greeter,
# the compositor and the launcher must all exit on their own.
# Uses sway on the headless backend and tests/fake-greetd.py.
RUN="${RUN:-/tmp/cassette-launcher}"
source "$(dirname "$0")/lib.sh"

LAUNCHER_PID=""
cleanup() {
    stop_pid "$LAUNCHER_PID"
    stop_pid "${FAKE_GREETD_PID:-}"
    pkill -f "sway --config $XDG_RUNTIME_DIR/cassette-greeter/sway.conf" 2>/dev/null || true
}
trap cleanup EXIT
expect() {
    local what="$1"; shift
    if "$@"; then log "ok: $what"; else log "FALLA: $what"; tail -20 "$RUN/launcher.log" >&2; exit 1; fi
}

rm -rf "$RUN"
mkdir -p "$XDG_RUNTIME_DIR" "$RUN/state/theme" "$RUN/sessions" "$OUT"
chmod 700 "$XDG_RUNTIME_DIR"
printf 'KB_LAYOUT=es\nKB_VARIANT=\nCOMPOSITOR=sway\n' > "$RUN/state/greeter.env"
printf 'ana:x:1000:1000:Ana:/home/ana:/bin/bash\n' > "$RUN/passwd"
printf '[Desktop Entry]\nName=Hyprland\nExec=Hyprland\nDesktopNames=Hyprland\n' > "$RUN/sessions/hyprland.desktop"

python3 "$REPO/tests/fake-greetd.py" "$RUN/greetd.sock" "$RUN/greetd.log" cassette &
FAKE_GREETD_PID=$!
sleep 0.5

# Exactly what greetd provides, plus the test overrides.
env GREETD_SOCK="$RUN/greetd.sock" \
    CASSETTE_GREETER_STATE="$RUN/state" \
    CASSETTE_GREETER_PASSWD="$RUN/passwd" \
    CASSETTE_GREETER_SESSIONS="$RUN/sessions" \
    WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 \
    "$REPO/greeter/cassette-greeter" > "$RUN/launcher.log" 2>&1 &
LAUNCHER_PID=$!
sleep "${BOOT_WAIT:-10}"

expect "el lanzador sigue vivo" kill -0 "$LAUNCHER_PID"
# qs ipc only sees instances on the caller's display: use the launcher's sway.
export WAYLAND_DISPLAY
WAYLAND_DISPLAY=$(ls "$XDG_RUNTIME_DIR" | grep -m1 '^wayland-[0-9]*$')
expect "config de sway con el teclado de greeter.env" grep -q "xkb_layout es" "$XDG_RUNTIME_DIR/cassette-greeter/sway.conf"
st=$(qs -p "$REPO/greeter.qml" ipc call cassette-greeter status)
log "status: $st"
expect "greeter conectado a greetd dentro de sway" grep -q '"available":true' <<< "$st"
expect "teclado visible en el greeter" grep -q '"keyboard":"es"' <<< "$st"

grim "$OUT/greeter-launcher.png" && log "captura greeter-launcher.png"

qs -p "$REPO/greeter.qml" ipc call cassette-greeter login cassette >/dev/null
for _ in $(seq 50); do kill -0 "$LAUNCHER_PID" 2>/dev/null || break; sleep 0.2; done
expect "greeter, sway y lanzador terminan solos" bash -c "! kill -0 $LAUNCHER_PID 2>/dev/null"
LAUNCHER_PID=""
expect "greetd recibió start_session" grep -q '"type": "start_session"' "$RUN/greetd.log"
