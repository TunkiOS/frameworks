#!/bin/bash
# Compiles Frameworks/CoreText/Tests/Integration against the SDK, and runs it with the
# system's Core Text and Core Graphics and with this repository's. Core Text is built over
# the SDK's Core Graphics, as every framework here is, and finds it by its install name;
# here that name is changed in it, to the one of the Core Graphics built here, which is in
# a folder of its own as Core Text isn't to be compiled against it.
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/coretext-coregraphics-tests
system=/System/Library/Frameworks/CoreGraphics.framework/Versions/A/CoreGraphics
ours=@rpath/CoreGraphics.framework/CoreGraphics
for name in CoreGraphics CoreText; do
    FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/$name.framework/$name \
        Scripts/build-implemented-framework.sh "$name" "$out/$name" >/dev/null
done
# Nothing in Core Text may need the Swift functions of the system's Core Graphics.
if nm -m -u "$out/CoreText/CoreText.framework/CoreText" | grep '_\$s.*(from CoreGraphics)'; then
    echo "Core Text needs Swift symbols of Core Graphics" >&2
    exit 1
fi
mkdir -p "$out"
rm -f "$out/GraphicsSDK" "$out/GraphicsABI"
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -c Frameworks/CoreText/Tests/Integration/GraphicsABI.m -o "$out/GraphicsABI.o"
link=(-target "$target" -isysroot "$sdk" "$out/GraphicsABI.o" -framework CoreText -framework CoreGraphics -framework Foundation)
darwin_clang macosx "${link[@]}" -o "$out/GraphicsSDK"
darwin_clang macosx -F "$out/CoreGraphics" -F "$out/CoreText" "${link[@]}" -Xlinker -rpath -Xlinker "$PWD/$out/CoreGraphics" \
    -Xlinker -rpath -Xlinker "$PWD/$out/CoreText" -o "$out/GraphicsABI"
install_name_tool -change "$system" "$ours" "$out/CoreText/CoreText.framework/CoreText"
codesign --force --sign - "$out/CoreText/CoreText.framework/CoreText"
for binary in CoreText/CoreText.framework/CoreText GraphicsABI; do
    otool -L "$out/$binary" | grep -q "$ours" || { echo "$binary isn't linked to this repository's Core Graphics" >&2; exit 1; }
done
"$out/GraphicsSDK" /System/Library/Frameworks/
"$out/GraphicsABI" "$PWD/$out/"
