#!/bin/bash
# Packs the built libraries into the layout a Darwin root expects:
#
#   usr/lib/swift/   the Swift standard library and runtime dylibs, then every
#                    overlay, System and Foundation dylib, with each module's
#                    .swiftmodule, .swiftdoc and .abi.json beside it
#
# Usage: Scripts/package-release.sh <stdlib-dir> <overlays-dir> <out.tar.gz>
#
# <stdlib-dir> is what Scripts/build-swift-runtime.sh installs for one target;
# <overlays-dir> is the output directory the overlay, System and Foundation
# builds share. The archive is reproducible: entries are sorted and carry no
# owner or timestamp, so the same inputs give the same checksum.
set -euo pipefail

[ $# -eq 3 ] || { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
stdlib=$1
overlays=$2
out=$3

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
lib=$stage/usr/lib/swift
mkdir -p "$lib"

cp -R "$stdlib"/. "$lib"/
# Overlays go in second, so a module present in both keeps the standard
# library's copy.
cp -Rn "$overlays"/. "$lib"/

# Every dylib must name itself as it will be installed.
bad=0
for dylib in "$lib"/*.dylib; do
    name=$(otool -D "$dylib" 2>/dev/null | tail -n 1 || true)
    if [ -n "$name" ] && [ "$name" != "/usr/lib/swift/$(basename "$dylib")" ]; then
        echo "install name of $(basename "$dylib") is $name" >&2
        bad=1
    fi
done
[ "$bad" = 0 ] || exit 1

mkdir -p "$(dirname "$out")"
out=$(cd "$(dirname "$out")" && pwd)/$(basename "$out")
find "$stage" -exec touch -h -t 202601010000 {} +
(
    cd "$stage"
    find usr | LC_ALL=C sort > "$stage/.list"
    # GNU tar and bsdtar both take these owner options.
    tar --no-recursion --uid 0 --gid 0 --uname root --gname root -T "$stage/.list" -cf -
) | gzip -n > "$out"
echo "$out"
