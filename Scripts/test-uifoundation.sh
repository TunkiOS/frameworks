#!/bin/bash
# Tests UIFoundation, the framework that holds the classes AppKit and UIKit share, on the Mac this runs on:
# Frameworks/UIFoundation/Tests as a macOS program and as a Mac Catalyst one, each run twice, with this
# repository's UIFoundation and with the system's. The system's has no headers and takes no client but AppKit
# and UIKit, so there the program is compiled against this repository's headers and linked to the system's
# AppKit (macOS) or UIKit (Mac Catalyst), which re-export it.
# Frameworks/UIFoundation/Tests/Integration/SystemSharedClassImages.m, the record of which image each shared
# class comes from on the system and which library the SDK's stubs list it under, is run for both too.
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
arch=$(uname -m)
sdk=$(darwin_sdk macosx)
support=$sdk/System/iOSSupport
tests=Frameworks/UIFoundation/Tests
for platform in macos catalyst; do
    out=.build/uifoundation-tests/$platform
    rm -rf "$out"
    mkdir -p "$out"
    case $platform in
    macos)
        target=$arch-apple-macos15.0
        system=(-framework AppKit)
        kit=AppKit
        clang=() ;;
    catalyst)
        target=$arch-apple-ios18.0-macabi
        system=(-Fsystem "$support/System/Library/Frameworks" -framework UIKit)
        kit=UIKit
        clang=(-isystem "$support/usr/include" -iframework "$support/System/Library/Frameworks") ;;
    esac
    FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/UIFoundation.framework/UIFoundation \
        Scripts/build-implemented-framework.sh UIFoundation "$out" >/dev/null
    Scripts/check-swiftuicore-symbols.sh UIFoundation "$out/UIFoundation.framework/UIFoundation"
    flags=(-target "$target" -sdk "$sdk" -swift-version 5 -F "$out")
    case $platform in catalyst) flags+=(-I "$support/usr/lib/swift" -Xcc -isystem -Xcc "$support/usr/include") ;; esac
    darwin_swiftc macosx "${flags[@]}" "$tests"/*.swift -framework UIFoundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/UIFoundationTests"
    darwin_swiftc macosx "${flags[@]}" -D SYSTEM_FRAMEWORKS "$tests"/*.swift -Xfrontend -disable-autolink-framework -Xfrontend UIFoundation \
        "${system[@]}" -o "$out/UIFoundationSystemTests"
    ! otool -L "$out/UIFoundationSystemTests" | grep -q '@rpath/UIFoundation' || { echo "the system's tests are linked to this repository's UIFoundation" >&2; exit 1; }
    echo "UIFoundation's tests for $platform, with this repository's UIFoundation:"
    "$out/UIFoundationTests"
    echo "UIFoundation's tests for $platform, with the system's:"
    # The runtime names the classes of the test program that the system has too; that is not what is tested.
    "$out/UIFoundationSystemTests" 2> >(grep -v '^objc\[' >&2)
    # The text context provider is chosen once in a process, so each case is a run.
    darwin_clang macosx -target "$target" -isysroot "$sdk" ${clang[@]+"${clang[@]}"} -fobjc-arc -F "$out" \
        "$tests/Integration/TextGraphicsContextProvider.m" -framework Foundation -framework UIFoundation -rpath "$PWD/$out" -o "$out/TextGraphicsContextProvider"
    darwin_clang macosx -target "$target" -isysroot "$sdk" ${clang[@]+"${clang[@]}"} -fobjc-arc -F "$out" \
        "$tests/Integration/TextGraphicsContextProvider.m" -framework Foundation -framework "$kit" -o "$out/SystemTextGraphicsContextProvider"
    ! otool -L "$out/SystemTextGraphicsContextProvider" | grep -q '@rpath/UIFoundation' || { echo "the system's text context test is linked to this repository's UIFoundation" >&2; exit 1; }
    for program in TextGraphicsContextProvider SystemTextGraphicsContextProvider; do
        echo "The text context provider for $platform ($program):"
        for case in 0 1 2 3 4; do "$out/$program" "$case"; done
    done
    darwin_clang macosx -target "$target" -isysroot "$sdk" ${clang[@]+"${clang[@]}"} -fobjc-arc \
        "$tests/Integration/SystemSharedClassImages.m" -framework Foundation -o "$out/SystemSharedClassImages"
    echo "The shared classes' images for $platform, on the system and in the SDK's stubs:"
    "$out/SystemSharedClassImages" "$sdk"
done
