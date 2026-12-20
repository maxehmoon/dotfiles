#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
if [[ ${1:-} == --packages ]]; then
    mapfile -t packages < packages/pacman.txt
    exec sudo pacman -S --needed "${packages[@]}"
fi
exec python3 desktop.py install "$@"
