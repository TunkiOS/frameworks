#!/bin/bash
# Verify the standalone Foundation range ABI using an SDK-compiled client.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
case $(uname -m) in arm64) arch=arm64 ;; *) arch=x86_64 ;; esac
target=$arch-apple-macos15.0
out=.build/foundation-range-tests
sdk=$(darwin_sdk macosx)

FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/Foundation.framework/Foundation \
    Scripts/build-implemented-framework.sh Foundation "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -fno-modules \
    -c Frameworks/Foundation/Tests/RangeABI.m -o "$out/RangeABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" \
    "$out/RangeABI.o" -framework Foundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/RangeABI"
"$out/RangeABI"

darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -fmodules \
    Frameworks/Foundation/Tests/RangeStringABI.m -framework Foundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/RangeStringABI"
"$out/RangeStringABI" "$PWD/$out/Foundation.framework/Foundation"
