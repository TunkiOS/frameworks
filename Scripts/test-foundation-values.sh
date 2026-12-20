#!/bin/bash
# Verify the native NSValue and Objective-C type layout interfaces against SDK declarations.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
arch=$(uname -m)
target=$arch-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/foundation-value-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/Foundation.framework/Foundation \
    Scripts/build-implemented-framework.sh Foundation "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc \
    Frameworks/Foundation/Tests/ValueABI.m -framework Foundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/ValueABI"
"$out/ValueABI" "$PWD/$out/Foundation.framework/Foundation"
