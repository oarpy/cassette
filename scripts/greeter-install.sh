#!/usr/bin/env bash
# Installs the cassette greeter for greetd.
#
#   sudo scripts/greeter-install.sh             install or update
#   sudo scripts/greeter-install.sh --uninstall restore the previous greetd config
#   add --yes to skip the confirmation
#
# What it touches:
#   /usr/local/share/cassette          copy of the shell (greetd's user cannot read ~)
#   /var/lib/cassette-greeter          greeter state, owned by greetd's user
#   /var/lib/cassette-greeter/theme    your style, palette and wallpaper, owned by
#                                      you so the shell can keep it in sync
#   /etc/greetd/config.toml            points greetd at the greeter; the old one is
#                                      kept as config.toml.cassette-bak
# It never enables or disables display managers: it tells you what to run.
set -euo pipefail

prefix="/usr/local/share/cassette"
state="/var/lib/cassette-greeter"
greetd_conf="/etc/greetd/config.toml"
backup="$greetd_conf.cassette-bak"
src="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"

yes=0 uninstall=0
for arg in "$@"; do
    case "$arg" in
    -y|--yes) yes=1 ;;
    --uninstall) uninstall=1 ;;
    -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
    *) echo "opción desconocida: $arg" >&2; exit 2 ;;
    esac
done

say() { printf '\033[1m::\033[0m %s\n' "$*"; }
die() { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }
confirm() {
    (( yes )) && return 0
    read -r -p "¿Seguimos? [s/N] " answer
    [[ "$answer" =~ ^[sSyY]$ ]] || { echo "Cancelado."; exit 1; }
}

(( EUID == 0 )) || die "corré el script con sudo"

# ----- uninstall ---------------------------------------------------------------------
if (( uninstall )); then
    say "Voy a borrar $prefix y $state"
    [[ -f "$backup" ]] && say "y a restaurar $greetd_conf desde $backup"
    confirm
    [[ -f "$backup" ]] && mv -f "$backup" "$greetd_conf"
    rm -rf "$prefix" "$state"
    say "Listo. greetd vuelve a su configuración anterior."
    exit 0
fi

# ----- checks --------------------------------------------------------------------------
command -v greetd >/dev/null || [[ -d /etc/greetd ]] || die "no encuentro greetd; instalalo primero (paquete greetd)"
command -v qs >/dev/null || command -v quickshell >/dev/null || die "no encuentro quickshell"
command -v Hyprland >/dev/null || command -v sway >/dev/null || die "el greeter necesita Hyprland o sway"

owner="${SUDO_USER:-}"
[[ -n "$owner" && "$owner" != root ]] || die "corrélo con sudo desde tu usuario, así la carpeta del tema queda a tu nombre"
owner_home="$(getent passwd "$owner" | cut -d: -f6)"

# greetd's own user: the one already in its config, else the usual "greeter".
greeter_user="greeter"
if [[ -f "$greetd_conf" ]]; then
    found="$(sed -n 's/^[[:space:]]*user[[:space:]]*=[[:space:]]*"\(.*\)".*/\1/p' "$greetd_conf" | tail -1)"
    [[ -n "$found" ]] && greeter_user="$found"
fi
id "$greeter_user" >/dev/null 2>&1 || die "no existe el usuario '$greeter_user' de greetd"

vt="1"
if [[ -f "$greetd_conf" ]]; then
    found="$(sed -n 's/^[[:space:]]*vt[[:space:]]*=[[:space:]]*\(.*\)/\1/p' "$greetd_conf" | head -1)"
    [[ -n "$found" ]] && vt="$found"
fi

# Keyboard layout for the password field: what the system console uses.
kb_layout="" kb_variant=""
if command -v localectl >/dev/null; then
    # Optional probes: without systemd localectl fails, and that is fine.
    kb_layout="$(localectl status 2>/dev/null | sed -n 's/.*X11 Layout: *//p' | cut -d, -f1 || true)"
    kb_variant="$(localectl status 2>/dev/null | sed -n 's/.*X11 Variant: *//p' | cut -d, -f1 || true)"
fi
if [[ -z "$kb_layout" && -r /etc/vconsole.conf ]]; then
    kb_layout="$(sed -n 's/^KEYMAP=\([a-z]*\).*/\1/p' /etc/vconsole.conf || true)"
fi

cat <<EOF
Voy a instalar el greeter de cassette:
  código        $prefix (copia de $src)
  estado        $state (dueño: $greeter_user)
  tema          $state/theme (dueño: $owner, se sincroniza solo)
  teclado       ${kb_layout:-us}${kb_variant:+ ($kb_variant)}
  greetd        $greetd_conf → $prefix/greeter/cassette-greeter (vt $vt)
EOF
[[ -f "$greetd_conf" ]] && ! grep -q cassette-greeter "$greetd_conf" && echo "                (la configuración actual queda en $backup)"
confirm

# ----- code ------------------------------------------------------------------------------
say "Copiando el shell"
mkdir -p "$(dirname "$prefix")"
tmp="$(mktemp -d "${prefix}.XXXXXX")"
tar -C "$src" --exclude=.git --exclude=docs --exclude=tests --exclude=result -cf - . | tar -C "$tmp" -xf -
chmod -R a+rX "$tmp"
chmod 755 "$tmp/greeter/cassette-greeter"
rm -rf "$prefix"
mv "$tmp" "$prefix"

# ----- state and theme ------------------------------------------------------------------
say "Preparando $state"
install -d -m 755 -o "$greeter_user" "$state"
install -d -m 755 -o "$owner" "$state/theme"
cat > "$state/greeter.env" <<EOF
# Leído por cassette-greeter. COMPOSITOR: auto | hyprland | sway
KB_LAYOUT=${kb_layout:-us}
KB_VARIANT=$kb_variant
COMPOSITOR=auto
EOF
chmod 644 "$state/greeter.env"

# First theme: your current config without the wallpaper image (greetd's user
# cannot read your home). The running shell then copies the real wallpaper.
user_cfg="$owner_home/.config/cassette/config.json"
if [[ -f "$user_cfg" && ! -f "$state/theme/config.json" ]]; then
    sed -e 's/"wallpaperMode": *"image"/"wallpaperMode": "decor"/' "$user_cfg" > "$state/theme/config.json"
    [[ -f "$owner_home/.cache/cassette/matugen.json" ]] && cp "$owner_home/.cache/cassette/matugen.json" "$state/theme/"
    chown "$owner" "$state/theme/"*
    chmod 644 "$state/theme/"*
fi

# Ask a running shell to sync right away (harmless if it is not running).
uid="$(id -u "$owner")"
if [[ -d "/run/user/$uid" ]]; then
    runuser -u "$owner" -- env XDG_RUNTIME_DIR="/run/user/$uid" \
        sh -c 'qs -c cassette ipc call cassette syncGreeter' >/dev/null 2>&1 || true
fi

# ----- greetd -------------------------------------------------------------------------------
say "Configurando greetd"
mkdir -p "$(dirname "$greetd_conf")"
if [[ -f "$greetd_conf" ]] && ! grep -q cassette-greeter "$greetd_conf"; then
    cp -f "$greetd_conf" "$backup"
fi
cat > "$greetd_conf" <<EOF
# Generado por cassette (scripts/greeter-install.sh).
# La configuración anterior quedó en $backup.
[terminal]
vt = $vt

[default_session]
command = "$prefix/greeter/cassette-greeter"
user = "$greeter_user"
EOF

# ----- next steps -------------------------------------------------------------------------
say "Listo."
current="$(basename "$(readlink -f /etc/systemd/system/display-manager.service 2>/dev/null)" .service 2>/dev/null || true)"
if [[ -n "$current" && "$current" != "greetd" && "$current" != "display-manager" ]]; then
    echo "Ahora el gestor de inicio es $current. Para pasar a greetd:"
    echo "  sudo systemctl disable $current && sudo systemctl enable greetd"
elif [[ "$current" != "greetd" ]]; then
    echo "Activá greetd para el próximo arranque:"
    echo "  sudo systemctl enable greetd"
else
    echo "greetd ya está activo: el greeter aparece en el próximo inicio de sesión."
fi
echo "Vista previa sin cerrar tu sesión (modo demo, Esc para salir):"
echo "  CASSETTE_DEMO=1 CASSETTE_CONFIG_DIR=$state/theme CASSETTE_CACHE_DIR=$state/theme qs -p $prefix/greeter.qml"
echo "Después de actualizar cassette (git pull), volvé a correr este script."
