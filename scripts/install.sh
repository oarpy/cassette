#!/usr/bin/env bash
# Links this checkout as a named Quickshell config so it runs with `qs -c cassette`.
set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
dest="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/cassette"

mkdir -p "$(dirname "$dest")"
if [[ -e "$dest" && ! -L "$dest" ]]; then
    echo "Ya existe $dest y no es un enlace; movelo antes de instalar." >&2
    exit 1
fi
ln -sfn "$src" "$dest"
mkdir -p "$HOME/Pictures/Wallpapers"
cp -n "$src"/assets/wallpapers/*.png "$HOME/Pictures/Wallpapers/" 2>/dev/null || true

echo "Listo: $dest → $src"
echo "Arrancalo con:  qs -c cassette"
