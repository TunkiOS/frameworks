#!/bin/bash
# Compiles Frameworks/CoreText/Tests/Integration/FontBridgingABI.m against the SDK, and runs it with the
# system's AppKit and Core Text and with this repository's two: a font of either framework is one of the other's.
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/font-bridging-tests
system=/System/Library/Frameworks/CoreText.framework/Versions/A/CoreText
ours=@rpath/CoreText.framework/CoreText
# AppKit is built over the SDK's Core Text, whose functions ours has too, and then given ours.
for name in CoreText AppKit; do
    FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/$name.framework/$name \
        Scripts/build-implemented-framework.sh "$name" "$out/$name" >/dev/null
done
rm -f "$out/BridgingSDK" "$out/BridgingABI"
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -Wno-deprecated-declarations \
    -c Frameworks/CoreText/Tests/Integration/FontBridgingABI.m -o "$out/FontBridgingABI.o"
link=(-target "$target" -isysroot "$sdk" "$out/FontBridgingABI.o" -framework AppKit -framework CoreText -framework CoreGraphics -framework Foundation)
darwin_clang macosx "${link[@]}" -o "$out/BridgingSDK"
darwin_clang macosx -F "$out/AppKit" -F "$out/CoreText" "${link[@]}" -Xlinker -rpath -Xlinker "$PWD/$out/AppKit" \
    -Xlinker -rpath -Xlinker "$PWD/$out/CoreText" -o "$out/BridgingABI"
install_name_tool -change "$system" "$ours" "$out/AppKit/AppKit.framework/AppKit"
codesign --force --sign - "$out/AppKit/AppKit.framework/AppKit"
for binary in AppKit/AppKit.framework/AppKit BridgingABI; do
    otool -L "$out/$binary" | grep -q "$ours" || { echo "$binary isn't linked to this repository's Core Text" >&2; exit 1; }
done
"$out/BridgingSDK"
"$out/BridgingABI"
