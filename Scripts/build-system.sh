#!/bin/bash
# Builds the System module with Xcode's SDKs on a Mac: apple/swift-system at a
# pinned release, compiled as the module System, as Apple builds
# libswiftSystem from the same sources, rather than as the package's
# SystemPackage. It is built with library evolution, the availability each
# release gives it (the package's own table, as SYSTEM_ABI_STABLE has it),
# and the Swift 6 language mode, with Overlays/System/Sources added: the entry points
# the SDK's library exports that the package declares differently. CSystem's
# C shims are linked in. IORing, which is for Linux, is left out.
#
# swift-system is Apache-2.0 licensed, so it is fetched, not copied here.
#
# Usage: [OVERLAY_PLATFORM=macosx] [OVERLAY_TARGET=<triple>] Scripts/build-system.sh [output directory]
#   default target: arm64-apple-ios18.0; default output: .build/swift-runtime
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh

out=${1:-.build/swift-runtime}
work=.build/system
platform=iphoneos
case ${OVERLAY_TARGET:-} in
*-simulator) platform=iphonesimulator ;;
*-macos* | *-macabi) platform=macosx ;;
esac
platform=${OVERLAY_PLATFORM:-$platform}
sdk=$(darwin_sdk "$platform")
target=${OVERLAY_TARGET:-arm64-apple-ios18.0}
mkdir -p "$work" "$out"

# swift-system 1.9.1.
commit=97add3185a407c9c2a8b5a09578c49bda2706dba
source=$work/swift-system
if [ ! -e "$source/.commit" ] || [ "$(cat "$source/.commit")" != "$commit" ]; then
    rm -rf "$source"; mkdir -p "$source"
    git -C "$source" init -q
    git -C "$source" fetch -q --depth 1 https://github.com/apple/swift-system.git "$commit"
    git -C "$source" checkout -q FETCH_HEAD
    echo "$commit" > "$source/.commit"
fi

# Each release's availability, from the manifest's table.
availability=()
while IFS='"' read -r _ version _ platforms _; do
    availability+=(-enable-experimental-feature "AvailabilityMacro=System $version:$platforms")
done < <(grep -E '^\s*Available\("' "$source/Package.swift")

install=/usr/lib/swift
catalyst=()
case $target in *-macabi)
    install=/System/iOSSupport/usr/lib/swift
    catalyst=(-Fsystem "$sdk/System/iOSSupport/System/Library/Frameworks") ;;
esac

sources=()
while IFS= read -r file; do sources+=("$file"); done < <(
    { find "$source/Sources/System" -name '*.swift' -not -path '*/IORing/*'; find Overlays/System/Sources -name '*.swift'; } | sort)
darwin_clang "$platform" -target "$target" -isysroot "$sdk" -O2 -fPIC -I "$source/Sources/CSystem/include" \
    -c "$source/Sources/CSystem/shims.c" -o "$work/shims.o"
darwin_swiftc "$platform" -target "$target" -sdk "$sdk" ${catalyst[@]+"${catalyst[@]}"} \
    -module-name System -module-link-name swiftSystem -parse-as-library \
    -enable-library-evolution -swift-version 6 -O -wmo -D SYSTEM_PACKAGE_DARWIN \
    -enable-experimental-feature Lifetimes -enable-upcoming-feature MemberImportVisibility ${availability[@]+"${availability[@]}"} \
    -I "$source/Sources/CSystem/include" \
    -emit-library -emit-module -emit-module-path "$work/System.swiftmodule" \
    "${sources[@]}" "$work/shims.o" \
    -Xlinker -alias -Xlinker '_$s6System13MachPortRightMp' -Xlinker '_$s6System13MachPortRightTL' \
    -Xlinker -install_name -Xlinker "$install/libswiftSystem.dylib" \
    -o "$out/libswiftSystem.dylib"
echo "$out/libswiftSystem.dylib"
