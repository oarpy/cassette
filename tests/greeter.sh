#!/usr/bin/env bash
# greetd greeter, end to end:
#   1. every style in demo mode (captures, failed login, exit to black);
#   2. the real greetd protocol against tests/fake-greetd.py: users from a
#      passwd file, sessions from .desktop files, wrong and right password,
#      the launch command and env, and the remembered user/session;
#   3. the shell keeping the greeter theme in sync (GreeterSync).
# With RECORD=1 also records docs/videos/greeter.mp4.
# Usage: tests/greeter.sh [style ...]
source "$(dirname "$0")/lib.sh"
trap stop_all EXIT

STYLES=("${@:-expressive pill glass block terminal y2k pixel clay}")
read -r -a STYLES <<< "${STYLES[*]}"
VIDEO_DIR="${VIDEO_DIR:-$REPO/docs/videos}"
G="$REPO/greeter.qml"

gipc() { qs -p "$G" ipc call cassette-greeter "$@"; }
GREETER_PID=""
start_greeter() {
    qs -p "$G" > "$RUN/greeter.log" 2>&1 &
    GREETER_PID=$!
    sleep "${BOOT_WAIT:-8}"
    grep -aq "has crashed" "$RUN/greeter.log" && { log "el greeter se cayó:"; cat "$RUN/greeter.log" >&2; exit 1; }
    log "greeter arriba"
}
stop_greeter() {
    stop_pid "$GREETER_PID"
    GREETER_PID=""
}
expect() {  # expect <description> <command…>
    local what="$1"; shift
    if "$@"; then log "ok: $what"; else log "FALLA: $what"; exit 1; fi
}
greeter_errors() {
    grep -aE "WARN|ERROR" "$RUN/greeter.log" | grep -avE "pipewire|DBus|Mpris" || true
}

start_session

if [[ "${RECORD:-0}" == 1 ]]; then
    mkdir -p "$VIDEO_DIR"
    wf-recorder -y -f "$RUN/greeter.mkv" -r 30 > "$RUN/recorder.log" 2>&1 &
    rec=$!
    sleep 1
fi

# ----- 1. demo, every style ---------------------------------------------------------------
start_greeter
for style in "${STYLES[@]}"; do
    gipc setStyle "$style" >/dev/null; gipc setPalette 0 >/dev/null
    SETTLE=2.2 shot "greeter-$style"
done
gipc setStyle expressive >/dev/null
gipc cycleSession 1 >/dev/null; sleep 0.8; gipc cycleSession -1 >/dev/null
gipc login mal >/dev/null; SETTLE=1.2 shot "greeter-fail"
expect "contraseña mala rechazada" grep -q '"error":"Contraseña incorrecta"' <(gipc status)
gipc login secreto >/dev/null; sleep 3.5; SETTLE=0.3 shot "greeter-launch"
expect "demo llega a launched" grep -q '"phase":"launched"' <(gipc status)
errors=$(greeter_errors)

if [[ -n "${rec:-}" ]]; then
    stop_recorder "$rec"
    ffmpeg -loglevel error -y -i "$RUN/greeter.mkv" -c:v libx264 -preset veryslow -crf 30 -pix_fmt yuv420p \
        -movflags +faststart -vf "scale=1280:-2" "$VIDEO_DIR/greeter.mp4"
    log "video: $VIDEO_DIR/greeter.mp4 ($(du -h "$VIDEO_DIR/greeter.mp4" | cut -f1))"
fi
stop_greeter

# ----- 2. real protocol against a fake greetd ----------------------------------------------
mkdir -p "$RUN/sessions" "$RUN/greeter-state"
cat > "$RUN/passwd" <<'EOF'
root:x:0:0:root:/root:/bin/bash
ana:x:1000:1000:Ana García,,,:/home/ana:/bin/zsh
bruno:x:1001:1001:Bruno:/home/bruno:/bin/bash
nixbld1:x:30001:30000:Nix build user 1:/var/empty:/run/current-system/sw/bin/nologin
EOF
printf '[Desktop Entry]\nName=Hyprland\nExec=Hyprland\nDesktopNames=Hyprland\n' > "$RUN/sessions/hyprland.desktop"
printf '[Desktop Entry]\nName=Sway\nExec=sway --unsupported-gpu %%U\nDesktopNames=sway\n' > "$RUN/sessions/sway.desktop"
printf '[Desktop Entry]\nName=Oculta\nExec=nada\nHidden=true\n' > "$RUN/sessions/hidden.desktop"

python3 "$REPO/tests/fake-greetd.py" "$RUN/greetd.sock" "$RUN/greetd.log" cassette &
FAKE_GREETD_PID=$!
sleep 0.5
export GREETD_SOCK="$RUN/greetd.sock"
export CASSETTE_GREETER_PASSWD="$RUN/passwd"
export CASSETTE_GREETER_SESSIONS="$RUN/sessions"
export CASSETTE_GREETER_STATE="$RUN/greeter-state"

start_greeter
st=$(gipc status)
log "status: $st"
expect "usa greetd real" grep -q '"available":true' <<< "$st"
expect "usuarios de passwd (sin root ni nologin)" grep -q '"users":\["ana","bruno"\]' <<< "$st"
expect "sesiones de .desktop (sin las ocultas)" grep -q '"sessions":\["Hyprland","Sway"\]' <<< "$st"
SETTLE=1 shot "greeter-greetd"

gipc selectUser bruno >/dev/null; gipc selectSession Sway >/dev/null
gipc login incorrecta >/dev/null; sleep 1.5
expect "greetd rechaza la contraseña mala" grep -q '"error":"Contraseña incorrecta"' <(gipc status)
gipc login cassette >/dev/null; sleep 4
expect "el greeter se cierra al lanzar" bash -c "! kill -0 $GREETER_PID 2>/dev/null"
expect "create_session para bruno" grep -q '"type": "create_session", "username": "bruno"' "$RUN/greetd.log"
expect "start_session con sway, sin %U" grep -q '"cmd": \["/bin/sh", "-c", "exec sway --unsupported-gpu"\]' "$RUN/greetd.log"
expect "entorno de la sesión" grep -q '"XDG_CURRENT_DESKTOP=sway"' "$RUN/greetd.log"
expect "recuerda usuario y sesión" grep -q '"lastSession": "Sway"' "$RUN/greeter-state/state.json"

start_greeter
st=$(gipc status)
expect "al volver arranca con bruno y Sway" grep -q '"user":"bruno","session":"Sway"' <<< "$st"
errors+=$(greeter_errors)
stop_greeter
stop_pid "$FAKE_GREETD_PID"
unset GREETD_SOCK CASSETTE_GREETER_PASSWD CASSETTE_GREETER_SESSIONS CASSETTE_GREETER_STATE

# ----- 3. the shell keeps the greeter theme in sync -------------------------------------------
export CASSETTE_GREETER_THEME="$RUN/theme"
mkdir -p "$CASSETTE_GREETER_THEME"
start_shell
ipc setStyle pixel
ipc setWallpaper "$REPO/assets/wallpapers/oceano.png"
sleep 6
expect "config.json del greeter con el estilo" grep -q '"style": "pixel"' "$RUN/theme/config.json"
expect "fondo copiado al tema" test -f "$RUN/theme/wallpaper.png"
expect "paleta de matugen copiada" test -f "$RUN/theme/matugen.json"
stop_shell

export CASSETTE_CONFIG_DIR="$RUN/theme" CASSETTE_CACHE_DIR="$RUN/theme"
start_greeter
SETTLE=1.5 shot "greeter-synced"
errors+=$(greeter_errors)

errors+=$(qml_errors)
if [[ -n "$errors" ]]; then
    log "advertencias de QML:"; echo "$errors" >&2
fi
