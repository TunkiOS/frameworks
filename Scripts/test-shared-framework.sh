#!/bin/bash
# Tests one of the frameworks that hold classes AppKit and UIKit share (CollectionViewCore, CoreAutoLayout),
# as Scripts/test-uifoundation.sh tests UIFoundation, on the Mac this runs on: Frameworks/<Name>/Tests as a macOS program and as a Mac Catalyst
# one, each run twice, with this repository's framework and with the system's. The system's has no headers and
# takes no client but AppKit and UIKit, so there the program is compiled against this repository's headers and
# linked to the system's AppKit (macOS) or UIKit (Mac Catalyst), through which programs reach it.
# Objective-C in the tests (Tests/*.m, with a Tests/<Name>Tests.h that Swift imports) is compiled into both.
#
# Usage: Scripts/test-shared-framework.sh <Name>
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -eq 1 ] || { echo "usage: $0 <Name>" >&2; exit 1; }
name=$1
arch=$(uname -m)
sdk=$(darwin_sdk macosx)
support=$sdk/System/iOSSupport
tests=Frameworks/$name/Tests
for platform in macos catalyst; do
    out=.build/shared-framework-tests/$name/$platform
    rm -rf "$out"
    mkdir -p "$out"
    case $platform in
    macos)
        target=$arch-apple-macos15.0
        system=(-framework AppKit)
        clang=() ;;
    catalyst)
        target=$arch-apple-ios18.0-macabi
        system=(-Fsystem "$support/System/Library/Frameworks" -framework UIKit)
        clang=(-isystem "$support/usr/include" -iframework "$support/System/Library/Frameworks") ;;
    esac
    FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/$name.framework/$name \
        Scripts/build-implemented-framework.sh "$name" "$out" >/dev/null
    flags=(-target "$target" -sdk "$sdk" -swift-version 5 -F "$out")
    case $platform in catalyst) flags+=(-I "$support/usr/lib/swift" -Xcc -isystem -Xcc "$support/usr/include") ;; esac
    objects=()
    for file in "$tests"/*.m; do
        [ -f "$file" ] || continue
        object=$out/$(basename "$file").o
        darwin_clang macosx -target "$target" -isysroot "$sdk" ${clang[@]+"${clang[@]}"} -F "$out" -fobjc-arc -c "$file" -o "$object"
        objects+=("$object")
    done
    [ ! -f "$tests/${name}Tests.h" ] || flags+=(-import-objc-header "$tests/${name}Tests.h")
    darwin_swiftc macosx "${flags[@]}" "$tests"/*.swift ${objects[@]+"${objects[@]}"} -framework "$name" -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/${name}Tests"
    darwin_swiftc macosx "${flags[@]}" -D SYSTEM_FRAMEWORKS "$tests"/*.swift ${objects[@]+"${objects[@]}"} -Xfrontend -disable-autolink-framework -Xfrontend "$name" \
        "${system[@]}" -o "$out/${name}SystemTests"
    ! otool -L "$out/${name}SystemTests" | grep -q "@rpath/$name" || { echo "the system's tests are linked to this repository's $name" >&2; exit 1; }
    echo "$name's tests for $platform, with this repository's $name:"
    "$out/${name}Tests"
    echo "$name's tests for $platform, with the system's:"
    # The runtime names the classes of the test program that the system has too; that is not what is tested.
    "$out/${name}SystemTests" 2> >(grep -v '^objc\[' >&2)
done
