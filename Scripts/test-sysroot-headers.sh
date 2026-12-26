#!/bin/bash
# Runs the programs in Sysroot/Tests built against the macOS SDK and against
# the sysroot, and compares what each prints with what is recorded beside it:
# the behaviour of the inline functions and macros written by hand
# (Sysroot/README.md). Needs a Mac; both builds use its system libraries.
#
# usage: Scripts/test-sysroot-headers.sh SYSROOT
#   SYSROOT  what Scripts/darwin-sysroot.sh assembled (.../MacOSX.sdk)
set -eu
cd "$(dirname "$0")/.."
sysroot=${1:?usage: test-sysroot-headers.sh SYSROOT}
target=$(uname -m)-apple-macos15.0
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
status=0
for source in Sysroot/Tests/foundation.m Sysroot/Tests/libc.c Sysroot/Tests/select.c Sysroot/Tests/com.c Sysroot/Tests/simd.c; do
    name=$(basename "${source%.*}")
    for from in sdk sysroot; do
        root=$sysroot
        [ $from = sysroot ] || root=$(xcrun --sdk macosx --show-sdk-path)
        # No warnings: they would print lines of the SDK's headers.
        xcrun clang -w -fno-caret-diagnostics -target "$target" -isysroot "$root" -c "$source" -o "$out/$name.o"
        xcrun --sdk macosx clang -target "$target" "$out/$name.o" -framework Foundation -o "$out/$name"
        "$out/$name" > "$out/$name.$from"
        if diff "Sysroot/Tests/$name.txt" "$out/$name.$from"; then
            echo "$name, $from: as recorded"
        else
            echo "$name, $from: differs from Sysroot/Tests/$name.txt" >&2
            status=1
        fi
    done
done
exit $status
