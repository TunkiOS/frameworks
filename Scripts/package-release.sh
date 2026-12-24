#!/bin/bash
# Packs the built libraries into the layout a Darwin root expects:
#
#   usr/lib/swift/   the Swift standard library and runtime dylibs, then every
#                    overlay, System and Foundation dylib, with each module's
#                    .swiftmodule, .swiftdoc and .abi.json beside it
#   <install name>   each framework bundle (Combine.framework) where its
#                    binary's install name says, with the Versions folder
#                    and links a versioned name asks for
#
# Usage: Scripts/package-release.sh <stdlib-dir> <overlays-dir> <out.tar.gz>
#
# <stdlib-dir> is what Scripts/build-swift-runtime.sh installs for one target;
# <overlays-dir> is the output directory the overlay, System and Foundation
# builds share. The archive is reproducible: entries are sorted and carry no
# owner or timestamp, so the same inputs give the same checksum.
set -euo pipefail

[ $# -eq 3 ] || { sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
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

# A framework is not an overlay: its bundle leaves usr/lib/swift for the
# place its binary names itself by, which is where programs look for it.
# One built as a plain folder whose name is versioned
# (<Name>.framework/Versions/A/<Name>, as on macOS) gets that layout. A
# bundle with no such name stays where it is.
python3 - "$lib" "$stage" <<'PY'
import os, shutil, struct, sys

lib, stage = sys.argv[1:3]

def install_name(path):
    """The name a Mach-O library is installed by (its LC_ID_DYLIB), if any."""
    with open(path, "rb") as handle:
        data = handle.read()
    if data[:4] in (b"\xca\xfe\xba\xbe", b"\xca\xfe\xba\xbf"):
        # Universal: the first slice, at an offset of 4 or 8 bytes.
        offset = struct.unpack_from(">Q" if data[3] == 0xBF else ">I", data, 16)[0]
        data = data[offset:]
    if data[:4] != b"\xcf\xfa\xed\xfe":
        return None
    at = 32
    for _ in range(struct.unpack_from("<I", data, 16)[0]):
        command, size = struct.unpack_from("<II", data, at)
        if command == 0xD:
            start = at + struct.unpack_from("<I", data, at + 8)[0]
            return data[start:data.index(b"\0", start)].decode()
        at += size
    return None

for entry in sorted(os.listdir(lib)):
    if not entry.endswith(".framework"):
        continue
    bundle = os.path.join(lib, entry)
    binary = os.path.join(bundle, entry[: -len(".framework")])
    name = install_name(binary) if os.path.isfile(binary) else None
    marker = "/" + entry + "/"
    if not name or not name.startswith("/") or marker not in name:
        print(f"{entry} stays in usr/lib/swift: its install name is {name}", file=sys.stderr)
        continue
    root, inside = name.split(marker, 1)
    target = stage + root + "/" + entry
    os.makedirs(os.path.dirname(target), exist_ok=True)
    parts = inside.split("/")
    if len(parts) == 3 and parts[0] == "Versions" and not os.path.isdir(os.path.join(bundle, "Versions")):
        version = os.path.join(target, "Versions", parts[1])
        os.makedirs(os.path.dirname(version))
        shutil.move(bundle, version)
        os.symlink(parts[1], os.path.join(target, "Versions", "Current"))
        for item in sorted(os.listdir(version)):
            os.symlink(os.path.join("Versions", "Current", item), os.path.join(target, item))
    else:
        shutil.move(bundle, target)
PY

mkdir -p "$(dirname "$out")"
out=$(cd "$(dirname "$out")" && pwd)/$(basename "$out")
python3 - "$stage" "$out" <<'PY'
import gzip, io, os, sys, tarfile

stage, out = sys.argv[1:3]
names = []
for top in os.listdir(stage):
    names.append(top)
    for root, dirs, files in os.walk(os.path.join(stage, top)):
        for entry in dirs + files:
            names.append(os.path.relpath(os.path.join(root, entry), stage))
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
