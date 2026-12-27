#!/bin/bash
# Checks the two libraries Scripts/build-swiftui.sh builds, SwiftUICore and
# the SwiftUI over it, in the directory it wrote them to:
# - each has the install name the SDK's stub gives, and SwiftUI re-exports
#   SwiftUICore;
# - SwiftUICore links nothing that is over it (UIKit, AppKit, SwiftUI), and
#   leaves no symbol for the loader to find in whatever is loaded;
# - what SwiftUICore binds from the frameworks under it that this repository
#   has private names of (UIFoundation, QuartzCore and Core Text) is in
#   Frameworks/SwiftUICore/Tests/ABI: the tests of each check that it exports
#   what is there (Scripts/check-swiftuicore-symbols.sh), so that a program
#   starts with this repository's in place of the system's, as
#   Scripts/test-uikit-swiftuicore.sh runs one. A weak symbol may be missing;
# - no symbol or Objective-C class is defined in both;
# - on iOS and Mac Catalyst SwiftUI re-exports UIKit, as the SDK's does,
#   defines none of the symbols of UITraitBridgedEnvironmentKey, which UIKit
#   declares, and does not link itself; and SwiftUICore has the symbols this
#   repository's UIKit binds (Frameworks/UIKit/Tests/ABI/swiftuicore-symbols.txt);
# - a program compiled against SwiftUICore's interface and linked to it alone
#   (Frameworks/SwiftUICore/Tests/CoreClient.swift) names it and nothing over
#   it, for every target. On a Mac's targets the machine can run, it starts
#   with neither SwiftUI nor UIKit nor AppKit loaded, and has SwiftUI when it
#   needs it;
# - on those targets a program that hosts a view, built against the SDK as an
#   app is (Frameworks/SwiftUI/Tests/HostedView.swift), measures and lays it
#   out. It runs in the layout Scripts/stage-swiftui-for-mac.sh makes;
# - on Mac Catalyst a program with an environment key bridged to a trait
#   (Frameworks/SwiftUI/Tests/BridgedTrait.swift) finds the protocol and gets
#   its values both ways, built for a system before 26.0, which looks for the
#   protocol in SwiftUI, and for 26.0, which looks in UIKit. The UIKit is the
#   system's: the one built here is tested by Scripts/test-uikit-headers.sh.
# Each program runs with the system's libraries first, which checks the
# expectations.
#
# Usage: [OVERLAY_TARGET=<triple>] Scripts/test-swiftuicore.sh <directory of the built frameworks>
#   default target: arm64-apple-macos15.0
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -eq 1 ] || { echo "usage: $0 <directory of the built frameworks>" >&2; exit 1; }
built=$(cd "$1" && pwd)
target=${OVERLAY_TARGET:-arm64-apple-macos15.0}
case $target in *-macos* | *-macabi) platform=macosx ;; *-simulator) platform=iphonesimulator ;; *) platform=iphoneos ;; esac
sdk=$(darwin_sdk "$platform")
work=$PWD/.build/test-swiftuicore/$target
mkdir -p "$work"
core=$built/SwiftUICore.framework/SwiftUICore
ui=$built/SwiftUI.framework/SwiftUI
support=
case $target in *-macabi) support=$sdk/System/iOSSupport ;; esac
failures=0
fail() { echo "FAIL: $*"; failures=$((failures + 1)); }

stub_name() { awk '/^install-name:/ { gsub(/\047/, "", $2); print $2; exit }' "$1"; }
reexports() { otool -l "$1" | awk '/cmd LC_REEXPORT_DYLIB/ { getline; getline; print $2 }'; }
image_name() { otool -D "$1" | tail -1; }
core_name=$(stub_name "$sdk/System/Library/Frameworks/SwiftUICore.framework/SwiftUICore.tbd")
ui_name=$(stub_name "${support:-$sdk}/System/Library/Frameworks/SwiftUI.framework/SwiftUI.tbd")
[ "$(image_name "$core")" = "$core_name" ] || fail "SwiftUICore's install name is $(image_name "$core"), not $core_name"
[ "$(image_name "$ui")" = "$ui_name" ] || fail "SwiftUI's install name is $(image_name "$ui"), not $ui_name"
reexports "$ui" | grep -qxF "$core_name" || fail "SwiftUI does not re-export $core_name"

over=$(otool -L "$core" | tail -n +2 | grep -E '/(UIKit|UIKitCore|AppKit|SwiftUI)\.framework/' || true)
[ -z "$over" ] || fail "SwiftUICore links what is over it: $over"
found=$(nm -mu "$core" | grep 'dynamically looked up' || true)
[ -z "$found" ] || fail "SwiftUICore leaves symbols to the loader: $found"

for list in Frameworks/SwiftUICore/Tests/ABI/*-symbols.txt; do
    name=$(basename "$list" -symbols.txt)
    nm -mu "$core" | grep "(from $name)\$" | grep -v ' weak ' | sed -E 's/.* external ([^ ]*) \(from .*/\1/' | sort -u > "$work/bound-$name"
    [ -s "$work/bound-$name" ] || fail "SwiftUICore binds nothing from $name"
    unlisted=$(grep -v '^#' "$list" | sort -u | comm -13 - "$work/bound-$name")
    [ -z "$unlisted" ] || fail "SwiftUICore binds from $name what $list does not have: $unlisted"
done

# Exported symbols, and the classes the Objective-C runtime registers, exported or not.
defined() { nm -m "$1" | awk '!/\(undefined\)/ && (/ external / && !/private external/ || /_OBJC_CLASS_\$_/) { print $NF }' | sort -u; }
defined "$core" > "$work/core"
defined "$ui" > "$work/ui"
comm -12 "$work/core" "$work/ui" > "$work/both"
[ ! -s "$work/both" ] || fail "$(wc -l < "$work/both" | tr -d ' ') symbols are defined in both, $(head -5 "$work/both" | tr '\n' ' ')among them"
case $target in
*-macos*) ;;
*)
    kit_name=$(stub_name "${support:-$sdk}/System/Library/Frameworks/UIKit.framework/UIKit.tbd")
    reexports "$ui" | grep -qxF "$kit_name" || fail "SwiftUI does not re-export $kit_name"
    ! otool -L "$ui" | tail -n +3 | awk '{ print $1 }' | grep -qxF "$ui_name" || fail "SwiftUI links itself"
    bridged=$(grep -E '^_[$]s7SwiftUI28UITraitBridgedEnvironmentKey(Mp|TL|P.*T[bjq])$' "$work/ui" "$work/core" || true)
    [ -z "$bridged" ] || fail "UITraitBridgedEnvironmentKey, which is UIKit's, is defined here: $bridged"
    missing=$(grep -v '^#' Frameworks/UIKit/Tests/ABI/swiftuicore-symbols.txt | sort -u | comm -23 - "$work/core")
    [ -z "$missing" ] || fail "SwiftUICore does not have what UIKit binds from it: $missing" ;;
esac
echo "SwiftUICore defines $(wc -l < "$work/core" | tr -d ' ') symbols and SwiftUI $(wc -l < "$work/ui" | tr -d ' ')"

flags=(-target "$target" -sdk "$sdk" -swift-version 5)
[ -z "$support" ] || flags+=(-Fsystem "$support/System/Library/Frameworks" -I "$support/usr/lib/swift" -L "$support/usr/lib/swift")
cp Frameworks/SwiftUICore/Tests/CoreClient.swift "$work/main.swift"
darwin_swiftc "$platform" "${flags[@]}" -F "$built" "$work/main.swift" -framework SwiftUICore -o "$work/CoreClient"
linked=$(otool -L "$work/CoreClient" | tail -n +2 | awk '{ print $1 }')
echo "$linked" | grep -qxF "$core_name" || fail "the program linked to SwiftUICore alone does not name $core_name"
over=$(echo "$linked" | grep -E '/(UIKit|UIKitCore|AppKit|SwiftUI)\.framework/' || true)
[ -z "$over" ] || fail "the program linked to SwiftUICore alone names what is over it: $over"

# The runtime names the classes that the system's SwiftUICore, AttributeGraph
# and RenderBox, which its frameworks load, have too; those lines are left out.
run() { # directory program: with this repository's frameworks from the directory
    DYLD_FRAMEWORK_PATH=$1 "$work/$2" "$1" 2> >(grep -v 'is implemented in both' >&2)
}
if [ "$platform" != macosx ]; then
    echo "a Mac runs no program for $target: the program linked to SwiftUICore alone is built and not run"
elif ! arch "-${target%%-*}" /usr/bin/true 2>/dev/null; then
    echo "this machine runs no ${target%%-*} program: the program linked to SwiftUICore alone is built and not run"
else
    echo "the program linked to SwiftUICore alone, with the system's:"
    "$work/CoreClient" || fail "the program linked to SwiftUICore alone, with the system's"
    echo "with this repository's:"
    run "$built" CoreClient || fail "the program linked to SwiftUICore alone"

    cp Frameworks/SwiftUI/Tests/HostedView.swift "$work/main.swift"
    darwin_swiftc macosx "${flags[@]}" "$work/main.swift" -o "$work/HostedView"
    Scripts/stage-swiftui-for-mac.sh "$built" "$work/stage"
    echo "the program that hosts a view, with the system's:"
    "$work/HostedView" || fail "the program that hosts a view, with the system's"
    echo "with this repository's:"
    run "$work/stage" HostedView || fail "the program that hosts a view"

    if [ -n "$support" ]; then
        cp Frameworks/SwiftUI/Tests/BridgedTrait.swift "$work/main.swift"
        for version in 18.0 26.0; do
            darwin_swiftc macosx -target "${target%%-*}-apple-ios$version-macabi" "${flags[@]:2}" "$work/main.swift" -o "$work/BridgedTrait-$version"
            echo "the program with a bridged key, built for $version, with the system's:"
            "$work/BridgedTrait-$version" || fail "the program with a bridged key, built for $version, with the system's"
            echo "with this repository's:"
            run "$work/stage" "BridgedTrait-$version" || fail "the program with a bridged key, built for $version"
        done
    fi
fi
[ "$failures" -eq 0 ] || exit 1
echo ok
