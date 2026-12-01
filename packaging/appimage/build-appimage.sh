#!/usr/bin/env bash
# Builds the AppImage  ->  dist/MPC-Linux-<ver>-<arch>.AppImage      (build on a machine of the SAME architecture)
# usage: packaging/appimage/build-appimage.sh x86_64|aarch64
# Needs on the build host: libmpv2, mediainfo, ffmpeg (apt install libmpv2 mediainfo ffmpeg), curl, tar, file
# Run scripts/fetch-wheels.sh <arch> first.
set -euo pipefail
cd "$(dirname "$0")/../.."
. packaging/versions.env
ARCH="${1:?usage: $0 x86_64|aarch64}"
VER=$(scripts/version.sh)
ROOT="$PWD"; W="$ROOT/build/appimage-$ARCH"; APPDIR="$W/AppDir"
WHEELS="$ROOT/build/wheels/$ARCH"; [ -d "$WHEELS" ] || { echo "run scripts/fetch-wheels.sh $ARCH first"; exit 1; }
export APPIMAGE_EXTRACT_AND_RUN=1        # works without FUSE (CI containers)
rm -rf "$W"; mkdir -p "$W" "$APPDIR/usr/share/mpc-linux" "$ROOT/dist"

echo "== 1/5 relocatable Python $PBS_PYTHON"
PBS="cpython-$PBS_PYTHON+$PBS_TAG-$ARCH-unknown-linux-gnu-install_only.tar.gz"
[ -f "$ROOT/build/$PBS" ] || curl -fL --retry 3 -o "$ROOT/build/$PBS" \
    "https://github.com/astral-sh/python-build-standalone/releases/download/$PBS_TAG/${PBS//+/%2B}"
mkdir -p "$APPDIR/usr" && tar xzf "$ROOT/build/$PBS" -C "$APPDIR/usr" && mv "$APPDIR/usr/python" "$APPDIR/usr/python.tmp" && mv "$APPDIR/usr/python.tmp" "$APPDIR/usr/python"

echo "== 2/5 Qt for Python + python-mpv from the bundled wheels (offline)"
"$APPDIR/usr/python/bin/python3" -m pip install -q --no-index --find-links "$WHEELS" PySide6-Essentials python-mpv
# trim: pieces of Qt this player never loads
SP="$("$APPDIR/usr/python/bin/python3" -c 'import site;print(site.getsitepackages()[0])')"
rm -rf "$SP"/PySide6/Qt/qml "$SP"/PySide6/Qt/translations "$SP"/PySide6/examples "$SP"/PySide6/typesystems \
       "$SP"/PySide6/include "$SP"/PySide6/glue "$SP"/PySide6/scripts 2>/dev/null || true
find "$APPDIR/usr/python" -name '__pycache__' -type d -prune -exec rm -rf {} + 2>/dev/null || true

echo "== 3/5 program files"
cp src/mpc_*.py src/mpc-linux.svg "$APPDIR/usr/share/mpc-linux/"
cp packaging/appimage/AppRun "$APPDIR/AppRun"; chmod +x "$APPDIR/AppRun"
cp src/mpc-linux.desktop "$W/mpc-linux.desktop"
cp assets/mpc-linux-256.png "$W/mpc-linux.png"
mkdir -p "$APPDIR/usr/share/metainfo"; cp packaging/io.github.mpclinux.MPCLinux.metainfo.xml "$APPDIR/usr/share/metainfo/"

echo "== 4/5 libmpv, MediaInfo and ffmpeg with their libraries (linuxdeploy)"
LD="$ROOT/build/linuxdeploy-$ARCH.AppImage"
[ -x "$LD" ] || { curl -fL --retry 3 -o "$LD" "https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-$ARCH.AppImage"; chmod +x "$LD"; }
LIBMPV="$(ldconfig -p | awk '/libmpv\.so\.[12] /{print $NF; exit}')"
[ -n "$LIBMPV" ] || { echo "libmpv not found on the build host (apt install libmpv2)"; exit 1; }
ARGS=(--appdir "$APPDIR" --library "$LIBMPV" --desktop-file "$W/mpc-linux.desktop" --icon-file "$W/mpc-linux.png" --icon-filename mpc-linux)
for exe in mediainfo ffmpeg; do command -v "$exe" >/dev/null && ARGS+=(--executable "$(command -v "$exe")"); done
"$LD" "${ARGS[@]}"
cp "$W/mpc-linux.desktop" "$APPDIR/mpc-linux.desktop" 2>/dev/null || true
cp packaging/appimage/AppRun "$APPDIR/AppRun"; chmod +x "$APPDIR/AppRun"   # linuxdeploy may replace AppRun

echo "== 5/5 packing the AppImage"
AT="$ROOT/build/appimagetool-$ARCH.AppImage"
[ -x "$AT" ] || { curl -fL --retry 3 -o "$AT" "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-$ARCH.AppImage"; chmod +x "$AT"; }
OUT="$ROOT/dist/MPC-Linux-$VER-$ARCH.AppImage"
ARCH="$ARCH" "$AT" --no-appstream "$APPDIR" "$OUT"
chmod +x "$OUT"; ls -la "$OUT"
