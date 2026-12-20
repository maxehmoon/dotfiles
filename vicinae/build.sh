#!/usr/bin/env bash
# Build only the server. The packaged CLI, helpers and systemd unit stay in place.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
out=${1:?Pass an output directory}
server=/usr/libexec/vicinae/vicinae-server
runtime=$HOME/.local/share/vicinae/extension-manager.js
commit=ed0e22a9e3466d5fb8020d53b408cbe2ec183184
expected=818ae79188c4ddde5a8a8bfc60bd7b3672f0f2c6c7a7be7fc8d4c9f1d8fd7cfd
if ! echo "$expected  $server" | sha256sum -c -; then
    echo "This patch targets vicinae-bin 0.31.2-1. Use the theme-only install on other builds." >&2
    exit 1
fi
if ! echo "be1856fd06acd561bac0d76ddc4fe014d2cc57a8a16c8a7c17ecbb8642c0ec34  $runtime" | sha256sum -c -; then
    echo "Start the matching packaged Vicinae once to extract its extension runtime." >&2
    exit 1
fi
mkdir -p "$out"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
git clone --depth 1 --branch v0.31.2 https://github.com/vicinaehq/vicinae.git "$tmp/src"
test "$(git -C "$tmp/src" rev-parse HEAD)" = "$commit"
git -C "$tmp/src" apply "$here/patches/vicinae-0.31.2-appearance.patch"
mkdir "$tmp/build"
cp "$runtime" "$tmp/build/extension-runtime.js"
cmake -S "$tmp/src" -B "$tmp/build" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr -DUSE_SYSTEM_CMARK_GFM=OFF -DUSE_PRECOMPILED_HEADERS=ON \
    -DLOCAL_AI=ON -DUSE_SYSTEM_NUMEN=OFF -DVICINAE_NODE_RUNTIME_DOWNLOAD=OFF \
    -DWAYLAND_PROTOCOLS_DATADIR="${WAYLAND_PROTOCOLS_DATADIR:-/usr/share/wayland-protocols}"
CPLUS_INCLUDE_PATH="/usr/include/qt6/QtSql${CPLUS_INCLUDE_PATH:+:$CPLUS_INCLUDE_PATH}" \
    nice -n 12 cmake --build "$tmp/build" --target vicinae-server --parallel "${JOBS:-4}"
strip --strip-unneeded -o "$out/vicinae-server" "$tmp/build/bin/vicinae-server"
install -m644 "$here/patches/vicinae-0.31.2-appearance.patch" "$out/highlight-spacing.patch"
