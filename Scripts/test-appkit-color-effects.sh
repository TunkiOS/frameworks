#!/bin/bash
# Compare the same public color operations against system and replacement AppKit.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/appkit-color-effects-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/AppKit.framework/AppKit \
    Scripts/build-implemented-framework.sh AppKit "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -Wno-deprecated-declarations \
    -c Frameworks/AppKit/Tests/ColorEffectsABI.m -o "$out/ColorEffectsABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/ColorEffectsABI.o" \
    -framework AppKit -framework Foundation -framework CoreGraphics -o "$out/ColorEffectsSDK"
"$out/ColorEffectsSDK" > "$out/ColorEffects.expected"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/ColorEffectsABI.o" \
    -framework AppKit -framework Foundation -framework CoreGraphics -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/ColorEffectsABI"
"$out/ColorEffectsABI" > "$out/ColorEffects.actual"
diff -u "$out/ColorEffects.expected" "$out/ColorEffects.actual"
