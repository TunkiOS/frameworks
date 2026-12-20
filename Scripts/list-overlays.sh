#!/bin/sh
# Lists the overlays to build for one artifact, one per line: every folder
# of Overlays with a Sources folder, less the pairs in Scripts/overlay-skips.txt. With a
# base ref, only the modules that differ from it, so a pull request builds
# what it changes.
# Usage: Scripts/list-overlays.sh <artifact> [<base ref>]
set -eu
[ $# -ge 1 ] || { echo "usage: $0 <artifact> [<base ref>]" >&2; exit 1; }
artifact=$1
base=${2:-}
cd "$(dirname "$0")/.."

changed=
if [ -n "$base" ]; then
    changed=$(git diff --name-only "$base"...HEAD | awk -F/ '$1 == "Overlays" { print $2 }' | sort -u)
fi

for sources in Overlays/*/Sources; do
    module=${sources%/Sources}
    module=${module#Overlays/}
    if [ -n "$base" ] && ! printf '%s\n' "$changed" | grep -qx "$module"; then
        continue
    fi
    if grep -qxE "$module (\*|$artifact)" Scripts/overlay-skips.txt; then
        continue
    fi
    echo "$module"
done
