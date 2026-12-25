#!/bin/bash
# Runs Overlays/Foundation/Tests/DataBase64.swift against the
# libswiftFoundation.dylib that Scripts/build-foundation.sh wrote for macOS
# in the directory given, or against the system's Foundation with no
# directory. As an app is, the program is compiled against the SDK's
# Foundation interface. It binds Foundation's Swift symbols by flat lookup, so
# the build's library, loaded first, answers for them; the system's would
# answer for one it does not export, so the script first checks that it
# exports every Base64 symbol the SDK's Foundation does.
# Usage: Scripts/test-foundation-data-base64.sh [Foundation build directory]
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
sdk=$(darwin_sdk macosx)
out=.build/foundation-data-base64-tests
mkdir -p "$out"
test=Overlays/Foundation/Tests/DataBase64.swift
arch=$(uname -m)
target=$arch-apple-macos26.0
if [ $# -eq 0 ]; then
    darwin_swiftc macosx -target "$target" -sdk "$sdk" "$test" -o "$out/system"
    "$out/system"
    exit
fi
library=$(cd "$1" && pwd)/libswiftFoundation.dylib
wanted=$(grep -oE "'_\\\$s[^']*[Bb]ase64[^']*'" "$sdk/System/Library/Frameworks/Foundation.framework/Foundation.tbd" | tr -d "'" | sort -u)
[ -n "$wanted" ] || { echo "the SDK's Foundation.tbd names no Base64 symbols" >&2; exit 1; }
missing=$(comm -23 <(echo "$wanted") \
    <(darwin_nm "$arch" -gU "$library" | awk '{ print $3 }' | sort -u))
if [ -n "$missing" ]; then
    echo "$missing" | darwin_demangle --simplified
    echo "libswiftFoundation.dylib does not export these, which the SDK's Foundation does" >&2
    exit 1
fi
# Only the library: the build's module is left out, so the SDK's is the one
# imported.
build=$PWD/$out/foundation
rm -rf "$build"; mkdir -p "$build"
ln -s "$library" "$build/"
darwin_swiftc macosx -target "$target" -sdk "$sdk" -L "$build" -lswiftFoundation \
    -Xlinker -flat_namespace "$test" -o "$out/built"
# dyld takes the system's library, without a word, if it can't load this one.
loaded=$(DYLD_PRINT_LIBRARIES=1 DYLD_LIBRARY_PATH=$build "$out/built" 2>&1 || true)
grep -qF -e "$library" -e "$build/libswiftFoundation.dylib" <<<"$loaded" || {
    echo "the program did not load $library" >&2
    exit 1
}
DYLD_LIBRARY_PATH=$build "$out/built" 2>&1 | grep -v '^objc\['
exit "${PIPESTATUS[0]}"
