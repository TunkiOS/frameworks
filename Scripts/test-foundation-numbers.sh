#!/bin/bash
# Verify NSNumber constructors, accessors, and comparisons using SDK clients.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/foundation-number-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/Foundation.framework/Foundation \
    Scripts/build-implemented-framework.sh Foundation "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc \
    Frameworks/Foundation/Tests/NumberABI.m -framework Foundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/NumberABI"
"$out/NumberABI" "$PWD/$out/Foundation.framework/Foundation"
