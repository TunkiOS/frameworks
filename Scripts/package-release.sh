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
python3 - "$stage" "$out" <<'PY'
import gzip, io, os, sys, tarfile

stage, out = sys.argv[1:3]
names = []
for root, dirs, files in os.walk(os.path.join(stage, "usr")):
    for entry in dirs + files:
        names.append(os.path.relpath(os.path.join(root, entry), stage))
names.append("usr")
raw = io.BytesIO()
with tarfile.open(fileobj=raw, mode="w", format=tarfile.PAX_FORMAT) as archive:
    for name in sorted(names):
        info = archive.gettarinfo(os.path.join(stage, name), name)
        info.uid = info.gid = 0
        info.uname = info.gname = "root"
        info.mtime = 1767225600  # 2026-01-01T00:00:00Z
        info.pax_headers = {}
        info.mode = 0o755 if info.isdir() or info.mode & 0o111 else 0o644
        if info.isreg():
            with open(os.path.join(stage, name), "rb") as handle:
                archive.addfile(info, handle)
        else:
            archive.addfile(info)
with open(out, "wb") as handle:
    with gzip.GzipFile(filename="", fileobj=handle, mode="wb", mtime=0) as zipped:
        zipped.write(raw.getvalue())
print(out)
PY
