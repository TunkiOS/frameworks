#!/bin/bash
# Exercise both SDK and standalone text and font APIs using the SDK's declarations.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
out=.build/coregraphics-text-tests
sdk=$(darwin_sdk macosx)
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreGraphics.framework/CoreGraphics \
    Scripts/build-implemented-framework.sh CoreGraphics "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" \
    -c Frameworks/CoreGraphics/Tests/TextABI.c -o "$out/TextABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/TextABI.o" \
    -framework CoreGraphics -framework CoreFoundation -o "$out/TextSDK"
"$out/TextSDK"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/TextABI.o" \
    -framework CoreGraphics -framework CoreFoundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/TextABI"
"$out/TextABI"
