#!/bin/sh
# Runs Frameworks/_MapKit_SwiftUI/Tests on a Mac: one program built against the
# macOS SDK, as apps are, run first with the system's _MapKit_SwiftUI and
# SwiftUI, which checks the expectations, then with this repository's, from
# the directory Scripts/build-swiftui.sh and Scripts/build-swiftui-overlay.sh
# wrote them to, laid out for a Mac by Scripts/stage-swiftui-for-mac.sh.
#
# Usage: [OVERLAY_TARGET=<macOS triple>] Scripts/test-mapkit-swiftui.sh <directory of the built frameworks>
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -eq 1 ] || { echo "usage: $0 <directory of the built frameworks>" >&2; exit 1; }
built=$(cd "$1" && pwd)
target=${OVERLAY_TARGET:-arm64-apple-macos15.0}
work=.build/test-mapkit-swiftui
mkdir -p "$work"
cp Frameworks/_MapKit_SwiftUI/Tests/ForEachContent.swift "$work/main.swift"
darwin_swiftc macosx -target "$target" -sdk "$(darwin_sdk macosx)" -swift-version 5 "$work/main.swift" -o "$work/ForEachContent"
echo "system:"
"$work/ForEachContent"
echo "this repository's:"
# The system's AttributeGraph and RenderBox load beside this SwiftUI, and
# the runtime warns of their classes twice; those lines are left out.
status=0
Scripts/stage-swiftui-for-mac.sh "$built" "$work/stage"
DYLD_FRAMEWORK_PATH=$PWD/$work/stage DYLD_LIBRARY_PATH=$built "$work/ForEachContent" > "$work/output" 2>&1 || status=$?
grep -v 'is implemented in both' "$work/output" || true
exit $status
