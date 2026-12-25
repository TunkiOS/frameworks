#!/bin/bash
# Runs Overlays/Foundation/Tests/DataABI.swift against the
# libswiftFoundation.dylib that Scripts/build-foundation.sh wrote for macOS
# in the directory given, or against the system's Foundation with no
# directory. Unlike Scripts/test-foundation-measurement-format.sh, the
# program is compiled against the SDK's Foundation interface, not the
# build's module, as an app is: a layout or calling convention the build has
# differently from the SDK shows here, where a program compiled against the
# build's own module would agree with it. The program binds Foundation's
# Swift symbols by flat lookup, so the build's library, loaded first,
# answers for them; one it does not export would be answered by the
# system's, so the script first lists those and fails.
# Usage: Scripts/test-foundation-data-abi.sh [Foundation build directory]
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
sdk=$(darwin_sdk macosx)
out=.build/foundation-data-abi-tests
mkdir -p "$out"
test=Overlays/Foundation/Tests/DataABI.swift
arch=$(uname -m)
target=$arch-apple-macos26.0
if [ $# -eq 0 ]; then
    darwin_swiftc macosx -target "$target" -sdk "$sdk" "$test" -o "$out/system"
    "$out/system"
    exit
fi
library=$(cd "$1" && pwd)/libswiftFoundation.dylib
# Only the library: the build's module is left out, so the SDK's is the one
# imported.
build=$PWD/$out/foundation
rm -rf "$build"; mkdir -p "$build"
ln -s "$library" "$build/"
darwin_swiftc macosx -target "$target" -sdk "$sdk" -L "$build" -lswiftFoundation \
    -Xlinker -flat_namespace "$test" -o "$out/built"
missing=$(comm -23 \
    <(darwin_nm "$arch" -u "$out/built" | grep '^_\$s10Foundation' | sort -u) \
    <(darwin_nm "$arch" -gU "$library" | awk '$3 ~ /^_\$s10Foundation/ { print $3 }' | sort -u))
if [ -n "$missing" ]; then
    echo "$missing" | darwin_demangle --simplified
    echo "libswiftFoundation.dylib exports none of these, which a program compiled against the SDK binds" >&2
    exit 1
fi
DYLD_LIBRARY_PATH=$build "$out/built" 2>&1 | grep -v '^objc\['
exit "${PIPESTATUS[0]}"
