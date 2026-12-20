#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/coregraphics-gradients
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreGraphics.framework/CoreGraphics \
    Scripts/build-implemented-framework.sh CoreGraphics "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" \
    -c Frameworks/CoreGraphics/Tests/GradientABI.c -o "$out/GradientABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/GradientABI.o" \
    -framework CoreGraphics -framework CoreFoundation -o "$out/GradientSDK"
"$out/GradientSDK"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/GradientABI.o" \
    -framework CoreGraphics -framework CoreFoundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/GradientABI"
"$out/GradientABI"
