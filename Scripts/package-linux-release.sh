#!/bin/bash
# Packs a release for macOS from what the Linux jobs build, with no Mac:
# the Swift standard library, the overlays with their modules, System,
# Foundation, and the frameworks of Scripts/list-release-frameworks.py,
# in the layout of Scripts/package-release.sh.
#
# Usage: Scripts/package-linux-release.sh <stdlib-dir> <sysroot> <built-dir> <out.tar.gz> [<missing.txt>]
#
# <stdlib-dir> is the standard library's dylibs for the target
# (Scripts/build-swift-runtime.sh and build-swift-runtime-late.sh);
# <sysroot> is the Darwin sysroot the base overlays, System and Foundation
# were built into (its usr/lib/swift has them); <built-dir> is the output of
# Scripts/build-frameworks-linux.py, with its Frameworks and swift folders.
# A framework of the list that was not built is left out, and named on
# standard error and in <missing.txt>, one per line.
set -euo pipefail

[ $# -eq 4 ] || [ $# -eq 5 ] || { sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
stdlib=$1
sysroot=$2
built=$3
out=$4
missing=${5:-}
cd "$(dirname "$0")/.."

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# The overlays the sysroot was finished with, which the frameworks' build
# takes as given.
swift=$sysroot/usr/lib/swift
for module in Darwin ObjectiveC CoreFoundation Dispatch os System Foundation; do
    cp "$swift/libswift$module.dylib" "$work/"
    cp -R "$swift/$module.swiftmodule" "$work/"
done
cp -R "$built/swift/." "$work/"

absent=()
while IFS= read -r name; do
    if [ -d "$built/Frameworks/$name.framework" ]; then
        cp -R "$built/Frameworks/$name.framework" "$work/"
    else
        absent+=("$name")
    fi
done < <(Scripts/list-release-frameworks.py)
[ -z "$missing" ] || printf '%s\n' ${absent[@]+"${absent[@]}"} | sed '/^$/d' > "$missing"
[ ${#absent[@]} -eq 0 ] || echo "not built, and left out: ${absent[*]}" >&2

Scripts/package-release.sh "$stdlib" "$work" "$out"
