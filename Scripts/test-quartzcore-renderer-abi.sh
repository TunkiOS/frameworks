#!/bin/bash
# Compile against Apple's public SDK declarations and link to the native implementation.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/quartzcore-renderer-abi
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/QuartzCore.framework/QuartzCore \
    Scripts/build-implemented-framework.sh QuartzCore "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -Wno-deprecated-declarations -fobjc-arc \
    -c Frameworks/QuartzCore/Tests/RendererABI.m -o "$out/RendererABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/RendererABI.o" \
    -framework Foundation -framework QuartzCore -framework CoreGraphics \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/RendererABI"
"$out/RendererABI"
