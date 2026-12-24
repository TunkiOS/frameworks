#!/bin/bash
# AppKit as a Mac Catalyst program sees it. The framework is built for Mac Catalyst (one binary for macOS and
# Catalyst, as the SDK's is), its umbrella header is compiled for Catalyst as text and as a module, and
# Frameworks/AppKit/Tests/CatalystABI.m is compiled for Catalyst against the SDK's AppKit and against this
# repository's, and run with each. Frameworks/AppKit/Tests/CatalystAdoptions.m, the protocols the classes adopt
# there, is compiled against both sets of headers too. Frameworks/UIKit/Tests/CatalystToolbarAdditions.m, what
# UIKit adds to AppKit's toolbar classes, is run here with the system's frameworks; Scripts/test-uikit-coretext.sh,
# which builds this repository's UIKit for Catalyst, runs it with this repository's two.
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-ios18.0-macabi
sdk=$(darwin_sdk macosx)
support=$sdk/System/iOSSupport
out=.build/appkit-catalyst-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/AppKit.framework/AppKit \
    Scripts/build-implemented-framework.sh AppKit "$out" >/dev/null
catalyst=(-target "$target" -isysroot "$sdk" -isystem "$support/usr/include" -iframework "$support/System/Library/Frameworks" -fobjc-arc)

# The headers alone: what a Catalyst program cannot use is marked unavailable, not left to stop the compiler.
rm -rf "$out/modules"
printf '#import <AppKit/AppKit.h>\n' > "$out/Umbrella.m"
darwin_clang macosx "${catalyst[@]}" -F "$out" -w -fsyntax-only "$out/Umbrella.m"
darwin_clang macosx "${catalyst[@]}" -F "$out" -w -fmodules -fmodules-cache-path="$out/modules" -fsyntax-only "$out/Umbrella.m"
echo "AppKit.h compiles for Mac Catalyst, as text and as a module"

# The types the two frameworks share (the text system, Auto Layout, the collection layouts, the diffable
# snapshot and the rest) have one declaration on Catalyst, UIKit's, as in the SDK: this repository's AppKit
# headers declare them for macOS only. The two umbrella headers compile together in either order, as text
# and as modules, which they do not when both declare a type.
ours=(-isystem Frameworks/UIKit/include -iframework "$out")
printf '#import <UIKit/UIKit.h>\n#import <AppKit/AppKit.h>\n' > "$out/UIKitFirst.m"
printf '#import <AppKit/AppKit.h>\n#import <UIKit/UIKit.h>\n' > "$out/AppKitFirst.m"
for both in UIKitFirst AppKitFirst; do
    darwin_clang macosx "${ours[@]}" "${catalyst[@]}" -fsyntax-only "$out/$both.m"
    rm -rf "$out/modules"
    darwin_clang macosx "${ours[@]}" "${catalyst[@]}" -fmodules -fmodules-cache-path="$out/modules" -fsyntax-only "$out/$both.m"
done
echo "UIKit.h and AppKit.h compile together for Mac Catalyst, in either order, as text and as modules"

# The adoptions a Catalyst program sees: a missing one is a warning in the test's own file, made an error here.
# On Catalyst the text system is declared in UIKit, by the SDK and by this repository, so each compile has
# its UIKit's header first; this repository's headers are found as a system framework's, so that only the
# test's own diagnostics count.
darwin_clang macosx "${catalyst[@]}" -Werror -include UIKit/UIKit.h -fsyntax-only Frameworks/AppKit/Tests/CatalystAdoptions.m
darwin_clang macosx "${ours[@]}" "${catalyst[@]}" -Werror -include UIKit/UIKit.h -fsyntax-only Frameworks/AppKit/Tests/CatalystAdoptions.m
echo "CatalystAdoptions compiles against the system's headers and this repository's"

darwin_clang macosx "${catalyst[@]}" Frameworks/AppKit/Tests/CatalystABI.m \
    -framework AppKit -framework Foundation -o "$out/CatalystSDK"
echo "CatalystABI, with the system's AppKit:"
"$out/CatalystSDK"
darwin_clang macosx "${catalyst[@]}" -F "$out" -w Frameworks/AppKit/Tests/CatalystABI.m \
    -framework AppKit -framework Foundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/CatalystABI"
otool -L "$out/CatalystABI" | grep -q "@rpath/AppKit.framework/AppKit" || { echo "CatalystABI isn't linked to this repository's AppKit" >&2; exit 1; }
echo "CatalystABI, with this repository's AppKit:"
# The system's text and layout classes, which other system frameworks bring in, are named again by AppKit:
# the runtime says so for each, which is not what is tested here.
"$out/CatalystABI" 2> >(grep -v '^objc\[' >&2)

# What the system's UIKit adds to these classes, which this repository's UIKit is written from.
darwin_clang macosx "${catalyst[@]}" Frameworks/UIKit/Tests/CatalystToolbarAdditions.m \
    -framework UIKit -framework AppKit -framework Foundation -o "$out/CatalystToolbarAdditionsSDK"
echo "CatalystToolbarAdditions, with the system's UIKit and AppKit:"
"$out/CatalystToolbarAdditionsSDK"
