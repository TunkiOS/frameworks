#!/bin/bash
# Validate the Objective-C AppKit appearance interface against SDK clients.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/appkit-appearance-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/AppKit.framework/AppKit \
    Scripts/build-implemented-framework.sh AppKit "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc \
    -c Frameworks/AppKit/Tests/AppearanceABI.m -o "$out/AppearanceABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/AppearanceABI.o" \
    -framework AppKit -framework Foundation -o "$out/AppearanceSDK"
"$out/AppearanceSDK"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/AppearanceABI.o" \
    -framework AppKit -framework Foundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/AppearanceABI"
"$out/AppearanceABI"
