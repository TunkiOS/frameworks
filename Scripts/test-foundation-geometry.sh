#!/bin/bash
# Compare SDK-compiled geometry callers with the standalone Foundation exports.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/foundation-geometry-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/Foundation.framework/Foundation \
    Scripts/build-implemented-framework.sh Foundation "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc \
    Frameworks/Foundation/Tests/GeometryABI.m -framework Foundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/GeometryABI"
"$out/GeometryABI" "$PWD/$out/Foundation.framework/Foundation"
