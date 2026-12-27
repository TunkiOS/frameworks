#!/bin/bash
# Conversions between user and device space, with macOS's Core Graphics and then
# with this repository's.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/coregraphics-device-space
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreGraphics.framework/CoreGraphics \
    Scripts/build-implemented-framework.sh CoreGraphics "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" \
    Frameworks/CoreGraphics/Tests/DeviceSpaceABI.c -framework CoreGraphics \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/DeviceSpaceABI"
"$out/DeviceSpaceABI"
"$out/DeviceSpaceABI" "$PWD/$out/CoreGraphics.framework/CoreGraphics"
