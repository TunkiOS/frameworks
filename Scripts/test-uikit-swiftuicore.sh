#!/bin/bash
# Runs a plain UIKit program on Mac Catalyst (Frameworks/UIKit/Tests/SwiftUICore/PlainProgram.swift) over this
# repository's UIKit, SwiftUICore, QuartzCore, Core Text and UIFoundation together, after running it over the system's,
# which checks the expectations. UIKit loads SwiftUICore, and the loader stops a program when SwiftUICore binds, from a
# framework under it, a name that isn't there: each of the frameworks over only the system's others would not show it.
# Every symbol, not weak, that SwiftUICore and UIKit bind from one of the others is also looked for in what that one
# exports.
#
# Usage: Scripts/test-uikit-swiftuicore.sh <directory of the frameworks Scripts/build-swiftui.sh built for Mac Catalyst>
#   UIKit, with the frameworks under it, and Core Text are built where Scripts/test-uikit-coretext.sh builds them.
#   Core Text's font libraries are built too, with meson and ninja (Scripts/build-font-libraries.sh).
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -eq 1 ] || { echo "usage: $0 <directory of the built frameworks>" >&2; exit 1; }
swiftui=$(cd "$1" && pwd)
arch=$(uname -m)
target=$arch-apple-ios18.0-macabi
sdk=$(darwin_sdk macosx)
support=$sdk/System/iOSSupport
built=.build/uikit-coretext-tests
out=$PWD/.build/uikit-swiftuicore-tests
for name in CoreText UIKit; do
    FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/$name.framework/$name \
        Scripts/build-implemented-framework.sh "$name" "$built/$name" >/dev/null
done
rm -rf "$out"
mkdir -p "$out/ours"
for framework in "$built"/UIKit/*.framework "$built"/CoreText/*.framework; do cp -R "$framework" "$out/ours/"; done
mkdir "$out/ours/SwiftUICore.framework"
cp "$swiftui/SwiftUICore.framework/SwiftUICore" "$out/ours/SwiftUICore.framework/"

# Each is given the others by the names they have here. The system's frameworks in the process keep the system's, which
# they bind private names of that this repository's don't have.
together="UIKit SwiftUICore QuartzCore CoreText UIFoundation"
libraries=()
for framework in "$out"/ours/*.framework; do libraries+=("$framework/$(basename "$framework" .framework)"); done
xcrun install_name_tool -id @rpath/SwiftUICore.framework/SwiftUICore "$out/ours/SwiftUICore.framework/SwiftUICore" 2>/dev/null
for library in "${libraries[@]}"; do
    changes=()
    for name in $together; do
        for system in $(otool -L "$library" | awk '{ print $1 }' | grep -E "^/System/.*/$name\.framework/(Versions/A/)?$name\$" || true); do
            changes+=(-change "$system" "@rpath/$name.framework/$name")
        done
    done
    [ ${#changes[@]} -gt 0 ] || continue
    xcrun install_name_tool "${changes[@]}" "$library" 2>/dev/null
    codesign --force --sign - "$library" 2>/dev/null
done

missing=0
for user in SwiftUICore UIKit; do
    for name in $together; do
        [ "$name" != "$user" ] || continue
        darwin_nm "$arch" -mu "$out/ours/$user.framework/$user" | grep "(from $name)\$" | grep -v ' weak ' \
            | sed -E 's/.* external ([^ ]*) \(from .*/\1/' | sort -u > "$out/bound" || true
        darwin_nm "$arch" -gU "$out/ours/$name.framework/$name" | awk '{ print $NF }' | sort -u > "$out/exported"
        lacking=$(comm -23 "$out/bound" "$out/exported")
        [ -z "$lacking" ] || { echo "$user binds from $name what it does not export: $lacking" >&2; missing=1; }
    done
done
[ "$missing" -eq 0 ] || exit 1

flags=(-target "$target" -sdk "$sdk" -swift-version 5 -I "$support/usr/lib/swift" -L "$support/usr/lib/swift")
program=Frameworks/UIKit/Tests/SwiftUICore/PlainProgram.swift
darwin_swiftc macosx "${flags[@]}" -Fsystem "$support/System/Library/Frameworks" "$program" -o "$out/PlainProgram"
echo "a plain UIKit program, with the system's frameworks:"
"$out/PlainProgram"
darwin_swiftc macosx "${flags[@]}" -F "$built/UIKit" -I "$built/UIKit/.package-modules" -Xcc -isystem -Xcc "$support/usr/include" "$program" \
    -framework UIKit -Xlinker -rpath -Xlinker @executable_path -o "$out/ours/PlainProgram"
otool -L "$out/ours/PlainProgram" | grep -q '@rpath/UIKit.framework/UIKit' || { echo "the program isn't linked to this repository's UIKit" >&2; exit 1; }
echo "with this repository's UIKit, SwiftUICore, QuartzCore, Core Text and UIFoundation:"
# The frameworks under UIKit take the place of the system's for the system's frameworks too (Scripts/darwin-toolchain.sh).
# The runtime names the classes that the system's, which its other frameworks load, have as well; those lines are left out.
DYLD_FRAMEWORK_PATH=$(darwin_shared_frameworks "$out/ours") "$out/ours/PlainProgram" "$out/ours" 2> >(grep -v 'is implemented in both' >&2)
