#!/bin/bash
# Runs this repository's UIKit over its Core Text, on Mac Catalyst: UIKit's own tests, over the system's Core Text and
# over this one, and Frameworks/CoreText/Tests/Integration/UIKitFontBridgingABI.m, over the system's two frameworks and
# this repository's two.
# The UIKit built here is over this repository's AppKit on Catalyst, so this is also where
# Frameworks/UIKit/Tests/CatalystToolbarAdditions.m, what UIKit adds to AppKit's toolbar and Touch Bar classes, is run
# with this repository's two frameworks (Scripts/test-appkit-catalyst.sh runs the same file with the system's two).
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
arch=$(uname -m)
target=$arch-apple-ios18.0-macabi
sdk=$(darwin_sdk macosx)
support=$sdk/System/iOSSupport
out=.build/uikit-coretext-tests
system=/System/Library/Frameworks/CoreText.framework/Versions/A/CoreText
ours=@rpath/CoreText.framework/CoreText
# UIKit is built over the SDK's Core Text, whose functions ours has too, and a copy of it is then given ours.
for name in CoreText UIKit; do
    FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/$name.framework/$name \
        Scripts/build-implemented-framework.sh "$name" "$out/$name" >/dev/null
done
# Programs of before must not be run in place of ones that don't compile.
rm -rf "$out/UIKit/UIKitTests" "$out/UIKit/CatalystToolbarAdditions" "$out/BridgingSDK" "$out/BridgingABI" "$out/ours"
mkdir -p "$out/ours"
darwin_swiftc macosx -target "$target" -sdk "$sdk" -swift-version 5 -F "$out/UIKit" -I "$out/UIKit/.package-modules" \
    -I "$support/usr/lib/swift" -Xcc -isystem -Xcc "$support/usr/include" \
    Frameworks/UIKit/Tests/*.swift Frameworks/UIKit/Tests/Swift6/*.swift -framework UIKit \
    -Xlinker -rpath -Xlinker @executable_path -o "$out/UIKit/UIKitTests" &
tests=$!
darwin_clang macosx -target "$target" -isysroot "$sdk" -isystem "$support/usr/include" -iframework "$support/System/Library/Frameworks" \
    -fobjc-arc -Wno-deprecated-declarations -c Frameworks/CoreText/Tests/Integration/UIKitFontBridgingABI.m -o "$out/UIKitFontBridgingABI.o"
link=(-target "$target" -isysroot "$sdk" "$out/UIKitFontBridgingABI.o" -framework UIKit -framework CoreText -framework CoreGraphics -framework Foundation)
darwin_clang macosx -iframework "$support/System/Library/Frameworks" "${link[@]}" -o "$out/BridgingSDK"
darwin_clang macosx -F "$out/UIKit" -F "$out/CoreText" "${link[@]}" -Xlinker -rpath -Xlinker @executable_path -o "$out/ours/BridgingABI"
darwin_clang macosx -target "$target" -isysroot "$sdk" -isystem "$support/usr/include" -F "$out/UIKit" -iframework "$support/System/Library/Frameworks" \
    -fobjc-arc -w Frameworks/UIKit/Tests/CatalystToolbarAdditions.m -framework UIKit -framework AppKit -framework Foundation \
    -Xlinker -rpath -Xlinker @executable_path -o "$out/UIKit/CatalystToolbarAdditions"
for ours_framework in UIKit AppKit; do
    otool -L "$out/UIKit/CatalystToolbarAdditions" | grep -q "@rpath/$ours_framework.framework/$ours_framework" ||
        { echo "CatalystToolbarAdditions isn't linked to this repository's $ours_framework" >&2; exit 1; }
done
wait "$tests"

# A program finds the frameworks beside it.
cp "$out/UIKit/UIKitTests" "$out/ours/UIKitTests"
cp -R "$out/UIKit"/*.framework "$out/CoreText"/*.framework "$out/ours/"
# Everything that is over the system's Core Text is given this one.
for binary in "$out"/ours/*Tests "$out"/ours/BridgingABI "$out"/ours/*.framework/*; do
    [ -f "$binary" ] && otool -L "$binary" | grep -q "$system" || continue
    install_name_tool -change "$system" "$ours" "$binary" 2>/dev/null
    codesign --force --sign - "$binary" 2>/dev/null
done
for binary in BridgingABI UIKit.framework/UIKit QuartzCorePrivate.framework/QuartzCorePrivate; do
    otool -L "$out/ours/$binary" | grep -q "$ours" || { echo "$binary isn't linked to this repository's Core Text" >&2; exit 1; }
done
# The system's frameworks in these programs are given this repository's copies of the frameworks under AppKit
# and UIKit (Scripts/darwin-toolchain.sh).
shared=$(darwin_shared_frameworks "$out/UIKit")
shared_ours=$(darwin_shared_frameworks "$out/ours")
echo "CatalystToolbarAdditions, with this repository's UIKit and AppKit:"
# The runtime names each class that two loaded images implement. Those a system framework has brought in as well
# are not what is tested here. Those this repository's AppKit and UIKit both implement are the shared classes that
# still have two implementations (see UIKit's README): they are counted, not hidden.
warnings=$out/CatalystToolbarAdditions.stderr
status=0
DYLD_FRAMEWORK_PATH=$shared "$out/UIKit/CatalystToolbarAdditions" 2> "$warnings" || status=$?
grep -v '^objc\[' "$warnings" >&2 || true
twice=$(grep '^objc\[' "$warnings" | grep -c "is implemented in both .*$out/UIKit/.* and .*$out/UIKit/" || true)
echo "The runtime names $twice classes that this repository's AppKit and its UIKit both implement in that process"
[ "$status" -eq 0 ] || exit "$status"
echo "UIKit's tests, over the system's Core Text:"
DYLD_FRAMEWORK_PATH=$shared "$out/UIKit/UIKitTests"
echo "UIKit's tests, over this repository's Core Text:"
DYLD_FRAMEWORK_PATH=$shared_ours "$out/ours/UIKitTests"
"$out/BridgingSDK"
DYLD_FRAMEWORK_PATH=$shared_ours "$out/ours/BridgingABI"
