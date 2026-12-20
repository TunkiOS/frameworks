#!/bin/bash
# Exercise both SDK and standalone path APIs using the SDK's declarations.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
out=.build/coregraphics-path-tests
sdk=$(darwin_sdk macosx)
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreGraphics.framework/CoreGraphics \
    Scripts/build-implemented-framework.sh CoreGraphics "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc \
    -c Frameworks/CoreGraphics/Tests/PathABI.m -o "$out/PathABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/PathABI.o" \
    -framework CoreGraphics -framework CoreFoundation -o "$out/PathSDK"
"$out/PathSDK"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/PathABI.o" \
    -framework CoreGraphics -framework CoreFoundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/PathABI"
"$out/PathABI"
