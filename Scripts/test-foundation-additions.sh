#!/bin/bash
# Runs the tests of the Swift API on Foundation's Objective-C classes
# (Overlays/Foundation/Tests: ObjectiveCMembers, Scanner, FileHandle,
# StringBridging, AsyncLines, ResourceValues, ObjectiveCClasses, KeyedCoding,
# Differences, AttributeCoding, MeasurementCoding, DecimalNumbers,
# AffineTransforms, BookmarkFiles, AsyncLoading and LocalizedInterpolations), whose expectations were observed with
# Apple's Foundation, against the build that Scripts/build-foundation.sh wrote
# for macOS in the directory given, or against the system's Foundation with no
# directory. The programs are compiled with the build's module, and bind its
# Swift symbols by flat lookup, so the build's library, loaded first, answers
# for them.
# Usage: Scripts/test-foundation-additions.sh [Foundation build directory]
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
sdk=$(darwin_sdk macosx)
out=.build/foundation-additions-tests
mkdir -p "$out"
target=$(uname -m)-apple-macos26.0
options=() build=
if [ $# -gt 0 ]; then
    # Only Foundation's module and library, not the other libraries a build
    # directory may hold beside them.
    build=$PWD/$out/foundation
    rm -rf "$build"; mkdir -p "$build"
    ln -s "$(cd "$1" && pwd)/Foundation.swiftmodule" "$(cd "$1" && pwd)/libswiftFoundation.dylib" "$build/"
    # By its path: the compiler looks for a name in the SDK first.
    options=(-I "$build" "$build/libswiftFoundation.dylib" -Xlinker -flat_namespace)
fi
failed=0
for test in ObjectiveCMembers Scanner FileHandle StringBridging AsyncLines ResourceValues ObjectiveCClasses KeyedCoding Differences AttributeCoding MeasurementCoding DecimalNumbers AffineTransforms BookmarkFiles AsyncLoading LocalizedInterpolations; do
    echo "== $test"
    if [ "$test" = DecimalNumbers ] && [ -n "$build" ] && [ -z "${DARWIN_SYSROOT:-}" ]; then
        echo "not run: Xcode's headers give NSDecimalNumber a Decimal of their own, not the build's"
        continue
    fi
    darwin_swiftc macosx -target "$target" -sdk "$sdk" ${options[@]+"${options[@]}"} \
        "Overlays/Foundation/Tests/$test.swift" -o "$out/$test"
    status=0
    DYLD_LIBRARY_PATH=$build "$out/$test" 2>"$out/$test.log" || status=$?
    # Both libraries are in the program, and share the names of some classes.
    grep -v '^objc\[' "$out/$test.log" >&2 || true
    [ "$status" = 0 ] || failed=1
done
exit "$failed"
