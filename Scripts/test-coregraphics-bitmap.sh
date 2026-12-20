#!/bin/bash
# Verify standard CoreGraphics SDK callers exercise Onyx2D-backed bitmaps.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/coregraphics-bitmap-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreGraphics.framework/CoreGraphics \
    Scripts/build-implemented-framework.sh CoreGraphics "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" \
    Frameworks/CoreGraphics/Tests/BitmapABI.c -framework CoreGraphics \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/BitmapABI"
"$out/BitmapABI" "$PWD/$out/CoreGraphics.framework/CoreGraphics"
