#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
out=${1:?Pass an output directory}
if [[ $(pacman -Q latte-dock-ng) != 'latte-dock-ng 1.5.12-1' ]]; then
    echo "Review the preview integration before using a different Latte Dock NG package." >&2
    exit 1
fi
cmake -S "$here/graphite" -B "$out/build" -DCMAKE_BUILD_TYPE=Release
cmake --build "$out/build" --parallel "${JOBS:-4}"
python3 "$here/graphite/stage.py" "$out/build" "$out/org.kde.latte.plasmoid"
