#!/bin/bash
# Checks UIKit's header-only C helpers the way client source sees them, on Mac Catalyst, against the SDK's UIKit and
# against this repository's: Frameworks/UIKit/Tests/Headers/*.m are Objective-C programs compiled against each and
# run, and Frameworks/UIKit/Tests/Headers/*.swift are type-checked against each with -verify, so the diagnostics
# Swift gives for the names it must not see are the same. Frameworks/UIKit/Tests/Headers/Diagnostics/*.m are
# Objective-C files type-checked against each with clang's -verify, for what Objective-C alone can tell apart:
# they mark a diagnostic of Mac Catalyst with catalyst-error and one of iOS with ios-error.
# Frameworks/UIKit/Tests/SwiftUICore/*.swift are Swift programs that use what UIKit has over SwiftUICore's types.
# They are linked to that library too, the SDK's, and are run over both UIKits as the Objective-C ones are.
#
# Usage: [FRAMEWORK_TEST_TARGET=<triple>] Scripts/test-uikit-headers.sh
#   FRAMEWORK_TEST_TARGET checks another target, in a directory of its own: Mac Catalyst for the other
#   architecture of this Mac (x86_64-apple-ios18.0-macabi runs under Rosetta), iOS (arm64-apple-ios18.0) or its
#   simulator (x86_64-apple-ios18.0-simulator). The Swift files are type-checked the same way for each. The
#   programs are compiled and linked against both, and run only where this Mac can run them, which
#   it cannot for iOS; those for the simulator run where FRAMEWORK_TEST_SIMULATOR names a booted device of
#   `xcrun simctl`. A Swift file marks a diagnostic that only one platform gives with a prefix: expected-catalyst-error
#   on Mac Catalyst, expected-ios-error on iOS and its simulator (and so for warnings and notes).
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
arch=$(uname -m)
target=${FRAMEWORK_TEST_TARGET:-$arch-apple-ios18.0-macabi}
out=.build/uikit-header-tests
[ -z "${FRAMEWORK_TEST_TARGET:-}" ] || out=.build/uikit-header-tests-$target
platform=macosx
# How a program is run: directly (an empty word), through a command, or not at all (no words).
run=("")
case $target in
*-simulator)
    platform=iphonesimulator
    run=()
    [ -z "${FRAMEWORK_TEST_SIMULATOR:-}" ] || run=(xcrun simctl spawn "$FRAMEWORK_TEST_SIMULATOR") ;;
*-macabi)
    # An x86_64 program needs Rosetta on an arm64 Mac; an arm64 one does not run on an Intel Mac.
    case ${target%%-*}:$arch in
    x86_64:arm64) arch -x86_64 /usr/bin/true 2>/dev/null || run=() ;;
    arm64:x86_64) run=() ;;
    esac ;;
*)
    platform=iphoneos
    run=() ;;
esac
sdk=$(darwin_sdk "$platform")
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/UIKit.framework/UIKit \
    Scripts/build-implemented-framework.sh UIKit "$out" >/dev/null
rm -rf "$out/programs"
mkdir -p "$out/programs"

# Where the SDK keeps its UIKit: for Mac Catalyst apart from the macOS frameworks, for iOS where every compiler looks.
swift_sdk=()
swift_ours=(-F "$out")
clang_common=(-target "$target" -isysroot "$sdk" -fobjc-arc -fmodules)
clang_sdk=()
case $target in
*-macabi)
    support=$sdk/System/iOSSupport
    swift_sdk=(-Fsystem "$support/System/Library/Frameworks" -I "$support/usr/lib/swift" -Xcc -isystem -Xcc "$support/usr/include")
    swift_ours+=(-I "$support/usr/lib/swift" -Xcc -isystem -Xcc "$support/usr/include")
    clang_common+=(-isystem "$support/usr/include")
    clang_sdk=(-iframework "$support/System/Library/Frameworks") ;;
esac
[ ! -d "$out/.package-modules" ] || swift_ours+=(-I "$out/.package-modules")
prefix=ios-
case $target in *-macabi) prefix=catalyst- ;; esac
verify=(-typecheck -Xfrontend -verify -Xfrontend -verify-ignore-unrelated -Xfrontend -verify-additional-prefix -Xfrontend "$prefix")
for source in Frameworks/UIKit/Tests/Headers/*.swift; do
    echo "$(basename "$source"), against the SDK's UIKit:"
    darwin_swiftc "$platform" -target "$target" -sdk "$sdk" -swift-version 5 ${swift_sdk[@]+"${swift_sdk[@]}"} "${verify[@]}" "$source"
    echo "ok"
    echo "$(basename "$source"), against this repository's UIKit:"
    darwin_swiftc "$platform" -target "$target" -sdk "$sdk" -swift-version 5 "${swift_ours[@]}" "${verify[@]}" "$source"
    echo "ok"
done

# The notes that point into the headers are left out of the comparison: only the diagnostics at the uses count.
clang_verify=(-fsyntax-only -ferror-limit=0 -Xclang "-verify=${prefix%-}" -Xclang -verify-ignore-unexpected=note)
for source in Frameworks/UIKit/Tests/Headers/Diagnostics/*.m; do
    echo "Diagnostics/$(basename "$source"), against the SDK's UIKit:"
    darwin_clang "$platform" "${clang_common[@]}" ${clang_sdk[@]+"${clang_sdk[@]}"} "${clang_verify[@]}" "$source"
    echo "ok"
    echo "Diagnostics/$(basename "$source"), against this repository's UIKit:"
    darwin_clang "$platform" "${clang_common[@]}" -F "$out" "${clang_verify[@]}" "$source"
    echo "ok"
done

# Runs a program with the libraries beside this repository's UIKit, or says that it was only built.
run_program() {
    if [ ${#run[@]} -eq 0 ]; then
        echo "compiled and linked for $target, and not run here"
    elif [ -z "${run[0]}" ]; then
        "$1"
    else
        # simctl passes the variables named SIMCTL_CHILD_* on to the program, without the prefix.
        SIMCTL_CHILD_DYLD_FRAMEWORK_PATH="$2" "${run[@]}" "$PWD/$1"
    fi
}
for source in Frameworks/UIKit/Tests/Headers/*.m; do
    name=$(basename "$source" .m)
    darwin_clang "$platform" "${clang_common[@]}" ${clang_sdk[@]+"${clang_sdk[@]}"} "$source" \
        -framework UIKit -framework Foundation -o "$out/programs/${name}SDK"
    darwin_clang "$platform" "${clang_common[@]}" -F "$out" "$source" \
        -framework UIKit -framework Foundation -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/programs/$name"
    echo "$name, over the system's UIKit:"
    run_program "$out/programs/${name}SDK" ""
    echo "$name, over this repository's UIKit:"
    run_program "$out/programs/$name" "$PWD/$out"
done

# The SDK's SwiftUICore lets only the frameworks its stub names be linked to it, so the linker is given UIKit's name.
# The programs are for 26.0, since one for a system before it looks for UITraitBridgedEnvironmentKey in SwiftUI, by
# the SDK's UIKit and this one alike, and that one's SwiftUI is over the system's UIKit.
bridging_target=$(printf '%s' "$target" | sed -E 's/ios[0-9.]+/ios26.0/')
for source in Frameworks/UIKit/Tests/SwiftUICore/*.swift; do
    name=$(basename "$source" .swift)
    mkdir -p "$out/programs/$name.source"
    cp "$source" "$out/programs/$name.source/main.swift"
    core=("$out/programs/$name.source/main.swift" -framework UIKit -framework SwiftUICore -Xlinker -client_name -Xlinker UIKit)
    darwin_swiftc "$platform" -target "$bridging_target" -sdk "$sdk" -swift-version 5 ${swift_sdk[@]+"${swift_sdk[@]}"} \
        "${core[@]}" -o "$out/programs/${name}SDK"
    darwin_swiftc "$platform" -target "$bridging_target" -sdk "$sdk" -swift-version 5 "${swift_ours[@]}" \
        "${core[@]}" -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/programs/$name"
    echo "$name, over the system's UIKit:"
    run_program "$out/programs/${name}SDK" ""
    echo "$name, over this repository's UIKit:"
    run_program "$out/programs/$name" "$PWD/$out"
done
