#!/bin/bash
# Exercise public color-space and data-provider C declarations on the SDK
# and against the replacement framework.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/coregraphics-color-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreGraphics.framework/CoreGraphics \
    Scripts/build-implemented-framework.sh CoreGraphics "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" \
    -c Frameworks/CoreGraphics/Tests/ColorSpaceABI.c -o "$out/ColorSpaceABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/ColorSpaceABI.o" \
    -framework CoreGraphics -framework CoreFoundation -framework ColorSync -o "$out/ColorSpaceSDK"
"$out/ColorSpaceSDK"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/ColorSpaceABI.o" \
    -framework CoreGraphics -framework CoreFoundation -framework ColorSync \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/ColorSpaceABI"
"$out/ColorSpaceABI"
