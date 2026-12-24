#!/bin/bash
# Checks UIKit's header-only C helpers the way client source sees them, on Mac Catalyst, against the SDK's UIKit and
# against this repository's: Frameworks/UIKit/Tests/Headers/*.m are Objective-C programs compiled against each and
# run, and Frameworks/UIKit/Tests/Headers/*.swift are type-checked against each with -verify, so the diagnostics
# Swift gives for the names it must not see are the same.
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
arch=$(uname -m)
target=$arch-apple-ios18.0-macabi
sdk=$(darwin_sdk macosx)
support=$sdk/System/iOSSupport
out=.build/uikit-header-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/UIKit.framework/UIKit \
    Scripts/build-implemented-framework.sh UIKit "$out" >/dev/null
rm -rf "$out/programs"
mkdir -p "$out/programs"

swift_sdk=(-Fsystem "$support/System/Library/Frameworks" -I "$support/usr/lib/swift" -Xcc -isystem -Xcc "$support/usr/include")
swift_ours=(-F "$out" -I "$support/usr/lib/swift" -Xcc -isystem -Xcc "$support/usr/include")
[ ! -d "$out/.package-modules" ] || swift_ours+=(-I "$out/.package-modules")
verify=(-typecheck -Xfrontend -verify -Xfrontend -verify-ignore-unrelated)
for source in Frameworks/UIKit/Tests/Headers/*.swift; do
    echo "$(basename "$source"), against the SDK's UIKit:"
    darwin_swiftc macosx -target "$target" -sdk "$sdk" -swift-version 5 "${swift_sdk[@]}" "${verify[@]}" "$source"
    echo "ok"
    echo "$(basename "$source"), against this repository's UIKit:"
    darwin_swiftc macosx -target "$target" -sdk "$sdk" -swift-version 5 "${swift_ours[@]}" "${verify[@]}" "$source"
    echo "ok"
done

for source in Frameworks/UIKit/Tests/Headers/*.m; do
    name=$(basename "$source" .m)
    common=(-target "$target" -isysroot "$sdk" -isystem "$support/usr/include" -fobjc-arc -fmodules)
    darwin_clang macosx "${common[@]}" -iframework "$support/System/Library/Frameworks" "$source" \
        -framework UIKit -framework Foundation -o "$out/programs/${name}SDK"
    darwin_clang macosx "${common[@]}" -F "$out" "$source" \
        -framework UIKit -framework Foundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/programs/$name"
    echo "$name, over the system's UIKit:"
    "$out/programs/${name}SDK"
    echo "$name, over this repository's UIKit:"
    "$out/programs/$name"
done
