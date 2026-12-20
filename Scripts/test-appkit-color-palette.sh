#!/bin/bash
# Compare the same public catalog queries against system and replacement AppKit.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/appkit-color-palette-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/AppKit.framework/AppKit \
    Scripts/build-implemented-framework.sh AppKit "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -Wno-deprecated-declarations \
    -c Frameworks/AppKit/Tests/ColorPaletteABI.m -o "$out/ColorPaletteABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/ColorPaletteABI.o" \
    -framework AppKit -framework Foundation -o "$out/ColorPaletteSDK"
"$out/ColorPaletteSDK" > "$out/ColorPalette.expected"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/ColorPaletteABI.o" \
    -framework AppKit -framework Foundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/ColorPaletteABI"
"$out/ColorPaletteABI" > "$out/ColorPalette.actual"
diff -u "$out/ColorPalette.expected" "$out/ColorPalette.actual"
