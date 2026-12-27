#!/bin/bash
# Builds a framework (Mac Catalyst, or macOS for AppKit, on the Mac this runs on) and runs its
# tests: Frameworks/<Name>/Tests/*.swift is one program compiled against the
# built framework's headers and Swift module, and run with the framework
# loaded from the build directory. A Tests/main.m is a program of its own in
# their place, for the classes Swift would take from Foundation.
#
# Usage: [TEST_ON_MACOS=1] [FRAMEWORK_TEST_TARGET=<triple>] Scripts/test-implemented-framework.sh <Name>
#   Files in Tests/Swift6 are typechecked in the Swift 6 language mode first.
#   A framework with a Tests/MockPlatform.c is run over that platform library, which is built with the
#   platform layer's headers (see build-implemented-framework.sh).
#   A Tests/MockSystem.m beside a Tests/main.m is a library that replaces functions of the system while the program runs.
#   TEST_ON_MACOS builds and runs for macOS instead of Mac Catalyst, to reach what exists on macOS only.
#   FRAMEWORK_TEST_TARGET builds for another target, in a directory of its own (.build/framework-tests-<triple>):
#   the other architecture of this Mac (x86_64-apple-ios18.0-macabi runs under Rosetta), iOS
#   (arm64-apple-ios18.0) or its simulator (x86_64-apple-ios18.0-simulator). A program for iOS does not run on
#   a Mac, so there the tests are compiled against the framework and linked, and no more. One for the
#   simulator runs where FRAMEWORK_TEST_SIMULATOR names a booted device of `xcrun simctl` ("booted" for the
#   only one); without it, it is compiled and linked only. So is one for an architecture this Mac cannot run.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -eq 1 ] || { echo "usage: $0 <Name>" >&2; exit 1; }
name=$1
out=.build/framework-tests
case $(uname -m) in arm64) arch=arm64 ;; *) arch=x86_64 ;; esac
# AppKit exists on macOS only; the others are built for Mac Catalyst.
flags=()
platform=macosx
if [ -n "${FRAMEWORK_TEST_TARGET:-}" ]; then
    target=$FRAMEWORK_TEST_TARGET
    out=.build/framework-tests-$target
    case $target in
    *-simulator) platform=iphonesimulator ;;
    *-macos* | *-macabi) ;;
    *) platform=iphoneos ;;
    esac
elif [ "$name" = AppKit ] || [ -n "${TEST_ON_MACOS:-}" ]; then
    target=$arch-apple-macos15.0
else
    target=$arch-apple-ios18.0-macabi
fi
sdk=$(darwin_sdk "$platform")
# How the program is run: directly, in a simulator, or not at all.
run=("")
case $target in
*-simulator)
    run=()
    [ -z "${FRAMEWORK_TEST_SIMULATOR:-}" ] || run=(xcrun simctl spawn "$FRAMEWORK_TEST_SIMULATOR") ;;
*-macos* | *-macabi)
    # An x86_64 program needs Rosetta on an arm64 Mac; an arm64 one does not run on an Intel Mac.
    case ${target%%-*}:$arch in
    x86_64:arm64) arch -x86_64 /usr/bin/true 2>/dev/null || run=() ;;
    arm64:x86_64) run=() ;;
    esac ;;
*) run=() ;;
esac
# Runs the test program, or says why it was only built.
run_tests() {
    if [ ${#run[@]} -eq 0 ]; then
        echo "$name's tests are compiled and linked for $target, and not run here"
    elif [ -z "${run[0]}" ]; then
        case $target in
        # A Mac Catalyst program of these frameworks has this repository's AppKit, and with it the system's
        # copies of the frameworks under it, unless those are given this repository's (Scripts/darwin-toolchain.sh).
        *-macabi) DYLD_FRAMEWORK_PATH=$(darwin_shared_frameworks "$out") "$1" ;;
        *) "$1" ;;
        esac
    else
        # simctl passes the variables named SIMCTL_CHILD_* on to the program, without the prefix.
        SIMCTL_CHILD_DYLD_FRAMEWORK_PATH="$PWD/$out" SIMCTL_CHILD_DYLD_LIBRARY_PATH="$PWD/$out" "${run[@]}" "$PWD/$1"
    fi
}
case $target in
*-macabi)
    support=$sdk/System/iOSSupport
    flags+=(-I "$support/usr/lib/swift" -Xcc -isystem -Xcc "$support/usr/include")
    # As the build does: the framework's headers import the SDK's UIKit.
    [ ! -f "Frameworks/$name/UsesSDKFrameworks" ] || flags+=(-Xcc -F -Xcc "$support/System/Library/Frameworks" -Fsystem "$support/System/Library/Frameworks") ;;
esac
# Also as the build does: these come before what the SDK's modules link.
case $target in
*-ios*)
    if [ -f "Frameworks/$name/Dependencies.ios" ]; then
        while IFS= read -r dependency; do
            [ -z "$dependency" ] || flags+=(-framework "$dependency")
        done < "Frameworks/$name/Dependencies.ios"
    fi ;;
esac
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/$name.framework/$name Scripts/build-implemented-framework.sh "$name" "$out" >/dev/null
[ ! -f "Frameworks/SwiftUICore/Tests/ABI/$name-symbols.txt" ] || Scripts/check-swiftuicore-symbols.sh "$name" "$out/$name.framework/$name" "${target%%-*}"
[ ! -d "$out/.package-modules" ] || flags+=(-I "$out/.package-modules")
if [ -f "Frameworks/$name/Tests/MockPlatform.c" ]; then
    tkp=${TKP_INCLUDE:-}
    [ -n "$tkp" ] || tkp=$(ls -d ../tunki-platform/include ../../tunki-platform/include 2>/dev/null | head -1)
    export TKP_PLATFORM_LIBRARY="$PWD/$out/lib${name}MockPlatform.dylib"
    darwin_clang "$platform" -target "$target" -isysroot "$sdk" -dynamiclib -I "$tkp" "Frameworks/$name/Tests/MockPlatform.c" -o "$TKP_PLATFORM_LIBRARY"
fi
# An umbrella framework's headers include those of the frameworks inside it.
nested=$sdk/System/Library/Frameworks/$name.framework/Frameworks
[ ! -d "$nested" ] || flags+=(-F "$nested")
# A framework inside an umbrella framework includes the headers of the others there.
for inside in "$sdk"/System/Library/Frameworks/*.framework/Frameworks/"$name.framework"; do
    [ ! -d "$inside" ] || flags+=(-F "${inside%/*}")
done
if [ -f "Frameworks/$name/Tests/main.m" ]; then
    mock=()
    if [ -f "Frameworks/$name/Tests/MockSystem.m" ]; then
        darwin_clang "$platform" -target "$target" -isysroot "$sdk" -fobjc-arc -dynamiclib "Frameworks/$name/Tests/MockSystem.m" \
            -framework Foundation -install_name "@rpath/lib${name}MockSystem.dylib" -o "$out/lib${name}MockSystem.dylib"
        mock=("$out/lib${name}MockSystem.dylib")
    fi
    # The framework comes first, so that a class both it and Foundation offer is its own.
    darwin_clang "$platform" -target "$target" -isysroot "$sdk" -fobjc-arc -F "$out" "Frameworks/$name/Tests/main.m" \
        -framework "$name" -framework Foundation ${mock[@]+"${mock[@]}"} -Wl,-rpath,"$PWD/$out" -o "$out/${name}Tests"
    run_tests "$out/${name}Tests"
    exit
fi
# Tests/Swift6/*.swift must also compile in the Swift 6 language mode, where isolation and
# Sendable errors are errors; they are then built into the program with the rest.
swift6=()
for file in Frameworks/"$name"/Tests/Swift6/*.swift; do [ ! -f "$file" ] || swift6+=("$file"); done
if [ ${#swift6[@]} -gt 0 ]; then
    darwin_swiftc "$platform" -typecheck -target "$target" -sdk "$sdk" -swift-version 6 -F "$out" \
        ${flags[@]+"${flags[@]}"} "${swift6[@]}"
fi
darwin_swiftc "$platform" -target "$target" -sdk "$sdk" -swift-version 5 -F "$out" \
    ${flags[@]+"${flags[@]}"} \
    Frameworks/"$name"/Tests/*.swift ${swift6[@]+"${swift6[@]}"} -framework "$name" -Xlinker -rpath -Xlinker "$PWD/$out" \
    -o "$out/${name}Tests"
run_tests "$out/${name}Tests"
