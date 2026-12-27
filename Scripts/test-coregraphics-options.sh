#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/coregraphics-options
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreGraphics.framework/CoreGraphics \
    Scripts/build-implemented-framework.sh CoreGraphics "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" \
    -c Frameworks/CoreGraphics/Tests/OptionConstantsABI.m -o "$out/OptionConstantsABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/OptionConstantsABI.o" \
    -framework CoreGraphics -framework CoreFoundation -o "$out/OptionConstantsSDK"
"$out/OptionConstantsSDK"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/OptionConstantsABI.o" \
    -framework CoreGraphics -framework CoreFoundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/OptionConstantsABI"
"$out/OptionConstantsABI"
