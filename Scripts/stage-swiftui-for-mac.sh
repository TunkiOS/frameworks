#!/bin/bash
# Lays the frameworks Scripts/build-swiftui.sh built for macOS or Mac
# Catalyst out for a program run on a Mac that has the system's AppKit and
# UIKit, which are linked to SwiftUICore too. A directory given in
# DYLD_FRAMEWORK_PATH is every library's in the process, the system's own
# included, so a SwiftUICore.framework in it takes the place of the system's
# under AppKit, which binds thousands of names this repository's does not
# have and stops at the first one it calls.
#
# In the directory written here SwiftUICore is libSwiftUICore.dylib, a name
# nothing of the system's asks for, and SwiftUI and the frameworks over it
# are copies that load it by that name. The kits keep the system's. The
# frameworks built are not changed: they are what is installed where this
# repository's kits are used too.
#
# A program linked to SwiftUICore by name gets the system's from this layout;
# Scripts/test-swiftuicore.sh runs that one with the build's own directory.
#
# Usage: Scripts/stage-swiftui-for-mac.sh <directory of the built frameworks> <directory to write>
#   then DYLD_FRAMEWORK_PATH=<directory written> <program>
#   The directory to write is new or empty, or one this script wrote before,
#   whose frameworks are replaced.
set -eu
[ $# -eq 2 ] || { echo "usage: $0 <directory of the built frameworks> <directory to write>" >&2; exit 1; }
built=$(cd "$1" && pwd)
core=$built/SwiftUICore.framework/SwiftUICore
[ -e "$core" ] && [ -e "$built/SwiftUI.framework/SwiftUI" ] || { echo "$built: no SwiftUI and SwiftUICore" >&2; exit 1; }
mkdir -p "$2"
stage=$(cd "$2" && pwd)
if [ -e "$stage/libSwiftUICore.dylib" ]; then
    rm -rf "${stage:?}"/*.framework
elif [ -n "$(ls -A "$stage")" ]; then
    echo "$stage: neither empty nor written by this script" >&2
    exit 1
fi

core_name=$(otool -D "$core" | tail -1)
cp "$core" "$stage/libSwiftUICore.dylib"
xcrun install_name_tool -id @rpath/libSwiftUICore.dylib "$stage/libSwiftUICore.dylib"
for framework in "$built"/*.framework; do
    name=$(basename "$framework" .framework)
    case $name in SwiftUICore) continue ;; DeveloperToolsSupport) cp -R "$framework" "$stage/"; continue ;; esac
    otool -L "$framework/$name" | tail -n +2 | grep -qF "$core_name " || continue
    cp -R "$framework" "$stage/"
    # Shorter than the name it replaces, so there is always room for it.
    xcrun install_name_tool -change "$core_name" @loader_path/../libSwiftUICore.dylib "$stage/$name.framework/$name"
done
