#!/usr/bin/env bash
# Builds the .deb  ->  dist/mpc-linux_<ver>_<arch>.deb
# usage: packaging/deb/build-deb.sh amd64|arm64      (run scripts/fetch-wheels.sh <x86_64|aarch64> first)
# The package bundles the Python wheels; the postinst creates a private virtualenv from them (works offline).
set -euo pipefail
cd "$(dirname "$0")/../.."
DEB_ARCH="${1:?usage: $0 amd64|arm64}"
case "$DEB_ARCH" in amd64) WARCH=x86_64;; arm64) WARCH=aarch64;; *) echo "unknown arch"; exit 2;; esac
VER=$(scripts/version.sh)
WHEELS="build/wheels/$WARCH"; [ -d "$WHEELS" ] || { echo "run scripts/fetch-wheels.sh $WARCH first"; exit 1; }
P="build/deb-$DEB_ARCH"; rm -rf "$P"; mkdir -p dist
mkdir -p "$P"/DEBIAN "$P"/usr/bin "$P"/usr/lib/mpc-linux "$P"/usr/share/mpc-linux/wheels \
  "$P"/usr/share/applications "$P"/usr/share/metainfo "$P"/usr/share/doc/mpc-linux \
  "$P"/usr/share/icons/hicolor/scalable/apps

cp src/mpc_*.py src/mpc-linux.svg "$P/usr/lib/mpc-linux/"
cp "$WHEELS"/*.whl "$P/usr/share/mpc-linux/wheels/"
cp src/mpc-linux.desktop "$P/usr/share/applications/mpc-linux.desktop"
cp packaging/io.github.mpclinux.MPCLinux.metainfo.xml "$P/usr/share/metainfo/"
cp assets/mpc-linux.svg "$P/usr/share/icons/hicolor/scalable/apps/mpc-linux.svg"
for s in 16 24 32 48 64 128 256 512; do
  mkdir -p "$P/usr/share/icons/hicolor/${s}x${s}/apps"
  cp "assets/mpc-linux-$s.png" "$P/usr/share/icons/hicolor/${s}x${s}/apps/mpc-linux.png"
done
cp README.md THIRD_PARTY_NOTICES.md CHANGELOG.md "$P/usr/share/doc/mpc-linux/"
cat > "$P/usr/share/doc/mpc-linux/copyright" <<C
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: MPC-Linux

Files: *
Copyright: 2026 MPC-Linux contributors
License: GPL-3+
 On Debian systems the full text is in /usr/share/common-licenses/GPL-3.
 Bundled third-party wheels (PySide6/Qt under LGPL-3, python-mpv): see THIRD_PARTY_NOTICES.md
C

cat > "$P/usr/bin/mpc-linux" <<'L'
#!/bin/sh
# MPC-Linux launcher: self-heals a missing Python environment and shows start-up errors in a window.
SYS=/usr/lib/mpc-linux/venv/bin/python
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/mpc-linux"; USRENV="$CACHE/venv"; LOG="$CACHE/last-run.log"
mkdir -p "$CACHE"
if [ -x "$SYS" ] && "$SYS" -c "import PySide6.QtWidgets" 2>/dev/null; then PY="$SYS"
else
  PY="$USRENV/bin/python"
  if ! "$PY" -c "import PySide6.QtWidgets" 2>/dev/null; then
    notify-send "MPC-Linux" "First start: preparing the player (about a minute)..." 2>/dev/null
    rm -rf "$USRENV"; : > "$LOG"
    python3 -m venv "$USRENV" >>"$LOG" 2>&1 &&
      "$USRENV/bin/pip" install --quiet --no-index --find-links /usr/share/mpc-linux/wheels PySide6-Essentials python-mpv >>"$LOG" 2>&1
  fi
fi
: > "$LOG"
"$PY" /usr/lib/mpc-linux/mpc_linux.py "$@" 2>>"$LOG"
rc=$?
if [ $rc -ne 0 ]; then
  msg="MPC-Linux could not start (code $rc).

$(tail -n 8 "$LOG")

Full log: $LOG"
  zenity --error --width=520 --text="$msg" 2>/dev/null || notify-send "MPC-Linux" "$msg" 2>/dev/null || echo "$msg" >&2
fi
exit $rc
L

cat > "$P/DEBIAN/control" <<C
Package: mpc-linux
Version: $VER
Section: video
Priority: optional
Architecture: $DEB_ARCH
Maintainer: MPC-Linux contributors <noreply@example.com>
Depends: python3 (>= 3.10), python3-venv, libmpv2 | libmpv1, libxcb-cursor0, mediainfo
Recommends: ffmpeg, zenity, libnotify-bin, libxkbcommon-x11-0, libxcb-icccm4, libxcb-keysyms1, libxcb-shape0, libxcb-xkb1, libxcb-image0, libxcb-render-util0, libxcb-xinerama0, libgl1, libegl1, libfontconfig1
Homepage: https://github.com/mpclinux/mpc-linux
Description: Media Player Classic - Home Cinema style video player
 A Linux video player that looks and behaves like MPC-HC, built on Qt and mpv.
 Includes a MediaInfo report, favorites, after-playback actions, Pan and Scan,
 shaders and an MPC-HC style options dialog.
C
cat > "$P/DEBIAN/postinst" <<'S'
#!/bin/sh
set -e
if [ "$1" = configure ]; then
  V=/usr/lib/mpc-linux/venv
  rm -rf "$V"
  python3 -m venv "$V" || true
  "$V/bin/pip" install --quiet --no-index --find-links /usr/share/mpc-linux/wheels PySide6-Essentials python-mpv \
    || echo "mpc-linux: the Python environment will be prepared on first start" >&2
  "$V/bin/python" -m compileall -q /usr/lib/mpc-linux/mpc_*.py >/dev/null 2>&1 || true
  update-desktop-database -q /usr/share/applications 2>/dev/null || true
  gtk-update-icon-cache -q /usr/share/icons/hicolor 2>/dev/null || true
fi
exit 0
S
cat > "$P/DEBIAN/postrm" <<'S'
#!/bin/sh
case "$1" in remove|purge) rm -rf /usr/lib/mpc-linux/venv /usr/lib/mpc-linux/__pycache__;; esac
update-desktop-database -q /usr/share/applications 2>/dev/null || true
exit 0
S
chmod 755 "$P"/DEBIAN/postinst "$P"/DEBIAN/postrm "$P"/usr/bin/mpc-linux
find "$P" -type d -exec chmod 755 {} +
dpkg-deb --root-owner-group -Zgzip -b "$P" "dist/mpc-linux_${VER}_${DEB_ARCH}.deb" >/dev/null
ls -la "dist/mpc-linux_${VER}_${DEB_ARCH}.deb"
