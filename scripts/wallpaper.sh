#!/usr/bin/env bash
# Sets a wallpaper and regenerates the dynamic palette.
#   scripts/wallpaper.sh ~/Pictures/Wallpapers/foo.png
set -euo pipefail

img="$(realpath "${1:?uso: wallpaper.sh <imagen>}")"
qs -c cassette ipc call cassette setWallpaper "$img"
qs -c cassette ipc call cassette setPalette dynamic
