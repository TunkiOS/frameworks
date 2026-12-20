#!/bin/bash
# Test the new Foundation classes through Objective-C declarations from the SDK.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
arch=$(uname -m)
target=$arch-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/foundation-core-object-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/Foundation.framework/Foundation \
    Scripts/build-implemented-framework.sh Foundation "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -Wno-deprecated-declarations \
    Frameworks/Foundation/Tests/IndexPathABI.m -framework Foundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/IndexPathABI"
"$out/IndexPathABI" "$PWD/$out/Foundation.framework/Foundation"
