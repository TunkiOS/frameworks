#!/bin/bash
# Compare SDK color and pattern callers with the replacement framework.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/coregraphics-color-value-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreGraphics.framework/CoreGraphics \
    Scripts/build-implemented-framework.sh CoreGraphics "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" \
    -c Frameworks/CoreGraphics/Tests/ColorValueABI.c -o "$out/ColorValueABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/ColorValueABI.o" \
    -framework CoreGraphics -framework CoreFoundation -o "$out/ColorValueSDK"
"$out/ColorValueSDK"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/ColorValueABI.o" \
    -framework CoreGraphics -framework CoreFoundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/ColorValueABI"
"$out/ColorValueABI"
