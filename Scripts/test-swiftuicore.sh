#!/bin/bash
# Checks the two libraries Scripts/build-swiftui.sh builds, SwiftUICore and
# the SwiftUI over it, in the directory it wrote them to:
# - each has the install name the SDK's stub gives, and SwiftUI re-exports
#   SwiftUICore;
# - SwiftUICore links nothing that is over it (UIKit, AppKit, SwiftUI), and
#   leaves no symbol for the loader to find in whatever is loaded;
# - no symbol or Objective-C class is defined in both;
# - on a Mac's targets the machine can run, a program compiled against SwiftUICore's interface
#   and linked to it alone starts with neither SwiftUI nor UIKit nor AppKit
#   loaded, and has SwiftUI when it needs it
#   (Frameworks/SwiftUICore/Tests/CoreClient.swift). It runs with the system's
#   SwiftUICore first, which checks the expectations.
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
image_name() { otool -D "$1" | tail -1; }
core_name=$(stub_name "$sdk/System/Library/Frameworks/SwiftUICore.framework/SwiftUICore.tbd")
ui_name=$(stub_name "${support:-$sdk}/System/Library/Frameworks/SwiftUI.framework/SwiftUI.tbd")
[ "$(image_name "$core")" = "$core_name" ] || fail "SwiftUICore's install name is $(image_name "$core"), not $core_name"
[ "$(image_name "$ui")" = "$ui_name" ] || fail "SwiftUI's install name is $(image_name "$ui"), not $ui_name"
otool -l "$ui" | awk '/cmd LC_REEXPORT_DYLIB/ { getline; getline; print $2 }' | grep -qxF "$core_name" || fail "SwiftUI does not re-export $core_name"

over=$(otool -L "$core" | tail -n +2 | grep -E '/(UIKit|UIKitCore|AppKit|SwiftUI)\.framework/' || true)
[ -z "$over" ] || fail "SwiftUICore links what is over it: $over"
found=$(nm -mu "$core" | grep 'dynamically looked up' || true)
[ -z "$found" ] || fail "SwiftUICore leaves symbols to the loader: $found"

# Exported symbols, and the classes the Objective-C runtime registers, exported or not.
defined() { nm -m "$1" | awk '!/\(undefined\)/ && (/ external / && !/private external/ || /_OBJC_CLASS_\$_/) { print $NF }' | sort -u; }
defined "$core" > "$work/core"
defined "$ui" > "$work/ui"
comm -12 "$work/core" "$work/ui" > "$work/both"
[ ! -s "$work/both" ] || fail "$(wc -l < "$work/both" | tr -d ' ') symbols are defined in both, $(head -5 "$work/both" | tr '\n' ' ')among them"
echo "SwiftUICore defines $(wc -l < "$work/core" | tr -d ' ') symbols and SwiftUI $(wc -l < "$work/ui" | tr -d ' ')"

if [ "$platform" = macosx ] && ! arch "-${target%%-*}" /usr/bin/true 2>/dev/null; then
    echo "this machine runs no ${target%%-*} program: the program linked to SwiftUICore alone is not run"
elif [ "$platform" = macosx ]; then
    flags=(-target "$target" -sdk "$sdk" -swift-version 5 -F "$built")
    [ -z "$support" ] || flags+=(-Fsystem "$support/System/Library/Frameworks" -I "$support/usr/lib/swift")
    cp Frameworks/SwiftUICore/Tests/CoreClient.swift "$work/main.swift"
    darwin_swiftc macosx "${flags[@]}" "$work/main.swift" -framework SwiftUICore -o "$work/CoreClient"
    echo "system:"
    "$work/CoreClient" || fail "the program linked to SwiftUICore alone, with the system's"
    echo "this repository's:"
    # The runtime names the classes that the system's AttributeGraph and RenderBox, which its frameworks load, have too.
    DYLD_FRAMEWORK_PATH=$built "$work/CoreClient" "$built" 2> >(grep -v 'is implemented in both' >&2) || fail "the program linked to SwiftUICore alone"
fi
[ "$failures" -eq 0 ] || exit 1
echo ok
