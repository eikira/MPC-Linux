#!/usr/bin/env bash
# Replaces the placeholder GitHub user "mpclinux" everywhere (URLs, Flatpak/AppStream app-id, file names).
# usage: scripts/set-github-user.sh <your-github-username> [repository-name]     (run once, before the first commit)
set -euo pipefail
cd "$(dirname "$0")/.."
USER_GH="${1:?usage: $0 <github-username> [repo-name]}"; REPO="${2:-mpc-linux}"
IDUSER=$(printf '%s' "$USER_GH" | tr 'A-Z-' 'a-z_')        # app-ids may not contain '-'
grep -rIl --exclude-dir=build --exclude-dir=dist --exclude-dir=.git -e 'mpclinux' . | while read -r f; do
    case "$f" in ./scripts/set-github-user.sh|./docs/PUBLISHING.md) continue ;; esac
    sed -i -e "s#github.com/mpclinux/mpc-linux#github.com/$USER_GH/$REPO#g" \
           -e "s#github.com/mpclinux/#github.com/$USER_GH/#g" \
           -e "s#io\.github\.mpclinux#io.github.$IDUSER#g" "$f"
done
for f in $(find . -path ./build -prune -o -path ./dist -prune -o -name '*io.github.mpclinux*' -print); do
    mv "$f" "$(dirname "$f")/$(basename "$f" | sed "s#io\.github\.mpclinux#io.github.$IDUSER#")"
done
echo "done: user=$USER_GH app-id=io.github.$IDUSER.MPCLinux"; grep -rIn --exclude-dir=build --exclude-dir=dist -e 'mpclinux' . | grep -v "set-github-user\|PUBLISHING" || echo "no placeholders left"
