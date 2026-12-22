#!/bin/bash
# Compares the symbols a built framework exports with those the SDK's stub of the system's
# framework lists, for a framework whose headers the SDK no longer has (QTKit):
# Scripts/check-framework-abi.sh needs those. Symbols of the framework's own Swift
# declarations are counted apart, since the stub cannot have them.
#
# Usage: Scripts/check-framework-exports.sh <Framework> <framework bundle> [arch]
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -ge 2 ] || { echo "usage: $0 <Framework> <framework bundle> [arch]" >&2; exit 1; }
name=$1
bundle=$2
arch=${3:-x86_64}
stub=$(darwin_sdk macosx)/System/Library/Frameworks/$name.framework/$name.tbd
[ -f "$stub" ] || { echo "No stub: $stub" >&2; exit 1; }
work=$(mktemp -d "${TMPDIR:-/tmp}/framework-exports.XXXXXX")
trap 'rm -rf "$work"' EXIT
python3 -I - "$stub" <<'PY' | sort -u > "$work/expected"
import re, sys
text = open(sys.argv[1]).read()
def names(key):
    for body in re.findall(r"\b" + key + r":\s*\[(.*?)\]", text, re.S):
        yield from filter(None, (item.strip(" '\"\n") for item in body.split(",")))
print(*names("symbols"), *names("weak-symbols"), sep="\n")
for name in names("objc-classes"):
    print("_OBJC_CLASS_$_" + name, "_OBJC_METACLASS_$_" + name, sep="\n")
for name in names("objc-ivars"):
    print("_OBJC_IVAR_$_" + name)
PY
darwin_nm "$arch" -gU "$bundle/$name" | awk '{ print $NF }' | sort -u > "$work/all"
grep -E '^_\$s|^___swift|_swift_FORCE_LOAD' "$work/all" > "$work/swift" || true
grep -vxFf "$work/swift" "$work/all" > "$work/actual"
comm -23 "$work/expected" "$work/actual" | sed 's/^/missing: /' | tee "$work/missing"
comm -13 "$work/expected" "$work/actual" | sed 's/^/extra: /' | tee "$work/extra"
count() { wc -l < "$1" | tr -d ' '; }
echo "$name $arch: $(count "$work/expected") expected, $(count "$work/missing") missing, $(count "$work/extra") extra ($(count "$work/swift") Swift symbols of its own)"
[ ! -s "$work/missing" ] && [ ! -s "$work/extra" ]
