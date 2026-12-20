#!/bin/bash
# Verify decimal number classes and behavior handlers using SDK declarations.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/foundation-decimal-number-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/Foundation.framework/Foundation \
    Scripts/build-implemented-framework.sh Foundation "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc \
    Frameworks/Foundation/Tests/DecimalNumberABI.m -framework Foundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/DecimalNumberABI"
"$out/DecimalNumberABI" "$PWD/$out/Foundation.framework/Foundation"
