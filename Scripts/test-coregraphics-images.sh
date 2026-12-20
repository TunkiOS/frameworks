#!/bin/bash
# Compare SDK image clients with the standalone framework.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/coregraphics-images
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreGraphics.framework/CoreGraphics \
    Scripts/build-implemented-framework.sh CoreGraphics "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" \
    -c Frameworks/CoreGraphics/Tests/ImageABI.c -o "$out/ImageABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/ImageABI.o" \
    -framework CoreGraphics -framework CoreFoundation -o "$out/ImageSDK"
"$out/ImageSDK"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/ImageABI.o" \
    -framework CoreGraphics -framework CoreFoundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/ImageABI"
"$out/ImageABI"
