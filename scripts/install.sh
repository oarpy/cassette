#!/usr/bin/env bash
# Installs cassette as a real git checkout inside the Quickshell config dir,
# so it runs with `qs -c cassette` and updates with `git pull`.
#
#   ~/.config/quickshell/cassette   code (this repo)
#   ~/.config/cassette              user settings (config.json)
#   ~/.cache/cassette               matugen palette cache
#
# Run it from any checkout: if that checkout is not already the install dir,
# it is cloned there (keeping its upstream remote) and can be deleted after.
set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
dest="$config_home/quickshell/cassette"

say() { printf '\033[1m::\033[0m %s\n' "$*"; }
die() { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }

# Older versions installed a symlink; replace it with a real checkout.
if [[ -L "$dest" ]]; then
    say "Quito el enlace anterior $dest"
    rm "$dest"
fi

if [[ -e "$dest" ]]; then
    dest_real="$(cd "$dest" && pwd -P)"
    if [[ "$dest_real" == "$src" ]]; then
        say "Ya está instalado en $dest"
    elif git -C "$dest" rev-parse --git-dir >/dev/null 2>&1 \
        && [[ -f "$dest/shell.qml" && -f "$dest/theme/Theme.qml" ]]; then
        say "Actualizo la instalación existente en $dest"
        git -C "$dest" pull --ff-only
    else
        die "$dest ya existe y no es una instalación de cassette; movelo y volvé a correr el script."
    fi
else
    say "Instalo en $dest"
    mkdir -p "$(dirname "$dest")"
    branch="$(git -C "$src" rev-parse --abbrev-ref HEAD)"
    git clone --quiet --branch "$branch" "$src" "$dest"
    # Point the new checkout at the same upstream as the source, so
    # `git pull` inside ~/.config fetches from GitHub, not from $src.
    if upstream="$(git -C "$src" remote get-url origin 2>/dev/null)"; then
        git -C "$dest" remote set-url origin "$upstream"
        if git -C "$dest" fetch --quiet origin "$branch" 2>/dev/null; then
            git -C "$dest" branch --quiet --set-upstream-to="origin/$branch"
        else
            say "No pude contactar $upstream; el remoto queda configurado igual."
        fi
    fi
fi

mkdir -p "$config_home/cassette" "${XDG_CACHE_HOME:-$HOME/.cache}/cassette"

# Sample wallpapers, without overwriting anything the user already has.
walls="$HOME/Pictures/Wallpapers"
mkdir -p "$walls"
cp -n "$dest"/assets/wallpapers/*.png "$walls/" 2>/dev/null || true

say "Listo. Arrancalo con:  qs -c cassette"
if [[ "$src" != "$(cd "$dest" && pwd -P)" ]]; then
    say "Ya podés borrar $src: el shell vive en $dest"
fi
