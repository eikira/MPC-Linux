#!/usr/bin/env bash
# Downloads the Python wheels that get bundled into the packages (no internet needed at install time).
# usage: scripts/fetch-wheels.sh x86_64|aarch64   ->  build/wheels/<arch>/
set -euo pipefail
cd "$(dirname "$0")/.."
. packaging/versions.env
ARCH="${1:?usage: $0 x86_64|aarch64}"
case "$ARCH" in
  x86_64)  PLAT=manylinux_2_34_x86_64 ;;   # needs glibc >= 2.34 (Ubuntu 22.04+, Debian 12+)
  aarch64) PLAT=manylinux_2_39_aarch64 ;;  # needs glibc >= 2.39 (Ubuntu 24.04+, Debian 13+)
  *) echo "unknown arch $ARCH"; exit 2 ;;
esac
OUT="build/wheels/$ARCH"; mkdir -p "$OUT"
python3 -m pip download -q --only-binary=:all: --no-deps -d "$OUT" --platform "$PLAT" \
    --python-version 3.10 --implementation cp --abi abi3 \
    "PySide6-Essentials==$PYSIDE_VERSION" "shiboken6==$PYSIDE_VERSION"
python3 -m pip download -q --only-binary=:all: --no-deps -d "$OUT" "python-mpv==$PYTHON_MPV_VERSION"
ls -la "$OUT"
