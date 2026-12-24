#!/bin/sh
# Lists the frameworks to build for one artifact, one per line: every
# folder of Frameworks with a BuildsForEachTarget file, less the pairs in
# Scripts/overlay-skips.txt. These are the frameworks whose Swift API
# programs bind to in the framework itself: those written in Swift alone,
# which the SDK has no headers for (CryptoKit, TabularData), and those with
# Swift API beside their Objective-C interface, in Sources/Overlay (WebKit,
# StoreKit). Each is built over the SDK's other frameworks, for every
# target, as the overlays are. With a base ref, only those that differ from
# it, so a pull request builds what it changes.
# Usage: Scripts/list-target-frameworks.sh <artifact> [<base ref>]
set -eu
[ $# -ge 1 ] || { echo "usage: $0 <artifact> [<base ref>]" >&2; exit 1; }
artifact=$1
base=${2:-}
cd "$(dirname "$0")/.."

changed=
if [ -n "$base" ]; then
    changed=$(git diff --name-only "$base"...HEAD | awk -F/ '$1 == "Frameworks" { print $2 }' | sort -u)
fi

for marker in Frameworks/*/BuildsForEachTarget; do
    [ -f "$marker" ] || continue
    name=${marker%/BuildsForEachTarget}
    name=${name#Frameworks/}
    if [ -n "$base" ] && ! printf '%s\n' "$changed" | grep -qx "$name"; then
        continue
    fi
    if grep -qxE "$name (\*|$artifact)" Scripts/overlay-skips.txt; then
        continue
    fi
    echo "$name"
done
