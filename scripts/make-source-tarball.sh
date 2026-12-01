#!/usr/bin/env bash
# Complete source archive of everything the packages are built from  ->  dist/mpc-linux-<ver>-source.tar.gz
set -euo pipefail
cd "$(dirname "$0")/.."
VER=$(scripts/version.sh); mkdir -p dist
tar czf "dist/mpc-linux-$VER-source.tar.gz" --transform "s,^,mpc-linux-$VER/," \
    --exclude=build --exclude=dist --exclude=.git --exclude=__pycache__ --exclude='*.pyc' \
    README.md AGENTS.md CHANGELOG.md LICENSE THIRD_PARTY_NOTICES.md .gitignore \
    src assets packaging scripts tests docs .github
ls -la "dist/mpc-linux-$VER-source.tar.gz"
