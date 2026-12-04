#!/usr/bin/env bash
# Static checks (no display needed): syntax, undefined names/unused imports, metadata validation.
# Exits non-zero on the first problem.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -m py_compile src/*.py tests/*.py
echo "syntax ok"
python3 -m pyflakes src/*.py tests/*.py
echo "pyflakes ok"
desktop-file-validate src/mpc-linux.desktop
echo "desktop file ok"
appstreamcli validate --no-net packaging/io.github.mpclinux.MPCLinux.metainfo.xml
echo "appstream ok"
bash -n packaging/deb/build-deb.sh packaging/appimage/build-appimage.sh scripts/*.sh
echo "shell syntax ok"
python3 -c "import yaml,sys; [yaml.safe_load(open(f)) for f in sys.argv[1:]]; print('yaml ok')" \
    packaging/flatpak/*.yml .github/workflows/*.yml
