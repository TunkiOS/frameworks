#!/bin/bash
# Compare the standalone rectangle exports to public SDK behavior.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
out=.build/coregraphics-geometry-tests
sdk=$(darwin_sdk macosx)
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreGraphics.framework/CoreGraphics \
    Scripts/build-implemented-framework.sh CoreGraphics "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" \
    Frameworks/CoreGraphics/Tests/GeometryABI.c -framework CoreGraphics -framework CoreFoundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/GeometryABI"
"$out/GeometryABI" "$PWD/$out/CoreGraphics.framework/CoreGraphics"
