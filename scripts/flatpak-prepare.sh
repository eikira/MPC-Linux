#!/usr/bin/env bash
# Collects everything the Flatpak build needs into packaging/flatpak/stage/ (offline wheels, program, launcher, desktop file).
# usage: scripts/flatpak-prepare.sh x86_64|aarch64   (needs build/wheels/<arch>, see scripts/fetch-wheels.sh)
set -euo pipefail
cd "$(dirname "$0")/.."
ARCH="${1:?usage: $0 x86_64|aarch64}"
ID=io.github.mpclinux.MPCLinux
S=packaging/flatpak/stage
[ -d "build/wheels/$ARCH" ] || { echo "run scripts/fetch-wheels.sh $ARCH first"; exit 1; }
rm -rf "$S"; mkdir -p "$S/wheels" "$S/program"
cp build/wheels/"$ARCH"/*.whl "$S/wheels/"
cp src/mpc_*.py src/mpc-linux.svg "$S/program/"
cp packaging/io.github.mpclinux.MPCLinux.metainfo.xml "$S/"
sed 's/^Icon=.*/Icon=io.github.mpclinux.MPCLinux/' src/mpc-linux.desktop > "$S/$ID.desktop"
printf '#!/bin/sh\nexec /app/venv/bin/python3 /app/lib/mpc-linux/mpc_linux.py "$@"\n' > "$S/mpc-linux.sh"
echo "staged for $ARCH in $S"
