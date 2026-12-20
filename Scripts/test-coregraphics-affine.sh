#!/bin/bash
# Compare standalone affine exports with the SDK runtime using a compiled client.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
case $(uname -m) in arm64) arch=arm64 ;; *) arch=x86_64 ;; esac
target=$arch-apple-macos15.0
out=.build/coregraphics-affine-tests
sdk=$(darwin_sdk macosx)
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreGraphics.framework/CoreGraphics \
    Scripts/build-implemented-framework.sh CoreGraphics "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" \
    Frameworks/CoreGraphics/Tests/AffineABI.m -framework CoreGraphics \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/AffineABI"
"$out/AffineABI" "$PWD/$out/CoreGraphics.framework/CoreGraphics"
