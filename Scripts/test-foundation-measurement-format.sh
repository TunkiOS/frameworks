#!/bin/bash
# Runs Overlays/Foundation/Tests/MeasurementFormatStyle.swift, whose
# expectations were observed with Apple's Foundation, against the
# libswiftFoundation.dylib that Scripts/build-foundation.sh wrote for
# macOS in the directory given, or against the system's Foundation with no
# directory. The program binds Foundation's Swift symbols by flat lookup,
# so the build's library, loaded first, answers for them.
# Usage: Scripts/test-foundation-measurement-format.sh [Foundation build directory]
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
sdk=$(darwin_sdk macosx)
out=.build/foundation-measurement-tests
mkdir -p "$out"
test=Overlays/Foundation/Tests/MeasurementFormatStyle.swift
if [ $# -eq 0 ]; then
    darwin_swiftc macosx -sdk "$sdk" "$test" -o "$out/system"
    "$out/system"
    exit
fi
# Only Foundation's module and library, not the other libraries a build
# directory may hold beside them.
build=$PWD/$out/foundation
rm -rf "$build"; mkdir -p "$build"
ln -s "$(cd "$1" && pwd)/Foundation.swiftmodule" "$(cd "$1" && pwd)/libswiftFoundation.dylib" "$build/"
target=$(uname -m)-apple-macos26.0
darwin_swiftc macosx -target "$target" -sdk "$sdk" -I "$build" -L "$build" -lswiftFoundation \
    -Xlinker -flat_namespace "$test" -o "$out/built"
DYLD_LIBRARY_PATH=$build "$out/built" 2>&1 | grep -v '^objc\['
exit "${PIPESTATUS[0]}"
