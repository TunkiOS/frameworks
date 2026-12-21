#!/bin/bash
# Builds a framework that this project implements itself, rather than an
# overlay over the SDK's: Frameworks/<Module>/include holds its Objective-C headers
# (include/<Module>/*.h and a module.modulemap) and Frameworks/<Module>/Sources
# its implementation, in Swift (classes implemented with
# `@objc @implementation` over the headers) and any Objective-C that Swift
# cannot express. The result is <Module>.framework in the output directory,
# with the headers and module map inside, and the binary installed as
# /System/Library/Frameworks/<Module>.framework/Versions/A/<Module>.
#
# The platform layer's C headers (TKP*.h and their module map) are found in
# $TKP_INCLUDE, by default the include directory of a checkout of the
# platform layer beside this checkout (or beside the directory of worktrees).
#
# INSTALL_NAME overrides the install name, for a copy that runs beside the
# system's own.
#
# A framework over a C library of the machine lists it in
# Frameworks/<Module>/SystemLibraries, a line for each: the directory (in
# Frameworks/<Module>) holding the library's module map, then its pkg-config
# name. When pkg-config finds every one and the target is macOS, the module
# maps and the headers are put on the Swift compiler's path (so that the
# Swift code sees the module, as `canImport` tells it) and the library is
# linked. Otherwise the framework is built without them, and the Swift code
# falls back to opening the library at run time. SYSTEM_LIBRARIES=0 forces
# the fallback.
#
# A framework built over another one of this repository's lists it in
# Frameworks/<Module>/Dependencies, one name a line (a Swift framework in
# Frameworks/<Name>, or <Name>Private in Frameworks/<Name>/Private, built by
# build-implemented-framework.sh). Each is built
# first, into the same output directory, and found through -F.
#
# Usage: [OVERLAY_TARGET=<triple>] [INSTALL_NAME=<path>] [TKP_INCLUDE=<dir>] Scripts/build-framework.sh <Module> [output directory]
#   default output: .build/frameworks
#   default target: arm64-apple-macos15.0 (OVERLAY_TARGET names another)
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -ge 1 ] || { echo "usage: $0 <Module> [output directory]" >&2; exit 1; }

module=$1
dir=Frameworks/$module
[ -d "$dir/Sources" ] && [ -d "$dir/include" ] || { echo "$dir: needs include and Sources" >&2; exit 1; }
out=${2:-.build/frameworks}
work=.build/frameworks-work/$module
tkp=${TKP_INCLUDE:-}
for candidate in ../tunki-platform/include ../../tunki-platform/include; do
    [ -n "$tkp" ] || { [ -f "$candidate/TKP.h" ] && tkp=$candidate; }
done
[ -f "${tkp:-.}/TKP.h" ] || { echo "TKP_INCLUDE: no platform headers in $tkp" >&2; exit 1; }
platform=macosx
target=${OVERLAY_TARGET:-arm64-apple-macos15.0}
case $target in
    *-simulator) platform=iphonesimulator ;;
    *-macabi) platform=macosx ;;
    *-ios*) platform=iphoneos ;;
esac
sdk=$(darwin_sdk "$platform")
install=${INSTALL_NAME:-/System/Library/Frameworks/$module.framework/Versions/A/$module}
variant=${FRAMEWORK_TARGET_VARIANT:-}
case $target:$install in
    *-macabi:/System/Library/Frameworks/*) variant=${variant:-${target%%-*}-apple-macos15.0} ;;
esac
swift_platform_flags=()
clang_platform_flags=()
case $target in
    *-macabi)
        swift_platform_flags+=(-I "$sdk/System/iOSSupport/usr/lib/swift" -Xcc -isystem -Xcc "$sdk/System/iOSSupport/usr/include")
        clang_platform_flags+=(-isystem "$sdk/System/iOSSupport/usr/include" -iframework "$sdk/System/iOSSupport/System/Library/Frameworks") ;;
esac
if [ -n "$variant" ]; then
    swift_platform_flags+=(-target-variant "$variant")
    clang_platform_flags+=(-darwin-target-variant "$variant")
fi
rm -rf "$work"
mkdir -p "$work" "$out"

# System libraries, when they can be linked (see above).
system_flags=()
if [ -f "$dir/SystemLibraries" ] && [ "${SYSTEM_LIBRARIES:-1}" != 0 ] && [ "$platform" = macosx ] && case $target in *-macabi) false ;; *) true ;; esac && command -v pkg-config >/dev/null; then
    found=1
    candidate_flags=()
    while read -r library_dir package; do
        [ -n "$library_dir" ] || continue
        if pkg-config --exists "$package"; then
            candidate_flags+=(-I "$dir/$library_dir")
            for flag in $(pkg-config --cflags "$package"); do candidate_flags+=(-Xcc "$flag"); done
            for flag in $(pkg-config --libs "$package"); do candidate_flags+=("$flag"); done
        else
            found=0
        fi
    done < "$dir/SystemLibraries"
    [ "$found" = 1 ] && system_flags=(${candidate_flags[@]+"${candidate_flags[@]}"} -Xlinker -not_for_dyld_shared_cache)
fi

if [ -f "$dir/Dependencies" ]; then
    while IFS= read -r dependency; do
        [ -n "$dependency" ] || continue
        dependency_install=
        case ${INSTALL_NAME:-} in @rpath/*) dependency_install=@rpath/$dependency.framework/$dependency ;; esac
        FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=$dependency_install FRAMEWORK_TARGET_VARIANT=$variant \
            Scripts/build-implemented-framework.sh "$dependency" "$out" >/dev/null
    done < "$dir/Dependencies"
fi

# Swift package dependencies can contribute modules to the private framework.
module_flags=()
if [ -d "$out/.package-modules" ]; then
    module_flags+=(-I "$out/.package-modules")
fi

# Objective-C sources.
objects=()
while IFS= read -r file; do
    object=$work/$(basename "${file%.m}").o
    darwin_clang "$platform" -target "$target" -isysroot "$sdk" -fobjc-arc -fmodules -O2 -fPIC \
        -I "$dir/include" ${clang_platform_flags[@]+"${clang_platform_flags[@]}"} -c "$file" -o "$object"
    objects+=("$object")
done < <(find "$dir/Sources" -name '*.m' | sort)

sources=()
while IFS= read -r file; do sources+=("$file"); done < <(find "$dir/Sources" -name '*.swift' | sort)

bundle=$out/$module.framework
rm -rf "$bundle"
mkdir -p "$bundle/Versions/A/Headers" "$bundle/Versions/A/Modules"

darwin_swiftc "$platform" -target "$target" -sdk "$sdk" \
    -module-name "$module" -parse-as-library -import-underlying-module \
    -enable-library-evolution -swift-version 5 -O -wmo \
    -emit-library -emit-module -emit-module-path "$work/$module.swiftmodule" \
    -emit-module-interface-path "$work/$module.swiftinterface" \
    -F "$out" -I "$dir/include" -I "$tkp" ${module_flags[@]+"${module_flags[@]}"} ${swift_platform_flags[@]+"${swift_platform_flags[@]}"} ${system_flags[@]+"${system_flags[@]}"} "${sources[@]}" ${objects[@]+"${objects[@]}"} \
    -Xlinker -install_name -Xlinker "$install" \
    -o "$bundle/Versions/A/$module"

cp -R "$dir/include/$module/." "$bundle/Versions/A/Headers/"
# The Swift module beside the Objective-C one, named by architecture and system.
arch=${target%%-*}
system=${target#*-apple-}
system=$(echo "$system" | sed 's/[0-9.]*\(-.*\)\{0,1\}$/\1/')
case $system in macos*) system=macos ;; esac
mkdir -p "$bundle/Versions/A/Modules/$module.swiftmodule"
for extension in swiftmodule swiftinterface swiftdoc abi.json; do
    [ -f "$work/$module.$extension" ] && cp "$work/$module.$extension" "$bundle/Versions/A/Modules/$module.swiftmodule/$arch-apple-$system.$extension"
done
true
cat > "$bundle/Versions/A/Modules/module.modulemap" <<MAP
framework module $module {
    umbrella header "$module.h"
    export *
}
MAP
ln -s A "$bundle/Versions/Current"
ln -s "Versions/Current/$module" "$bundle/$module"
ln -s Versions/Current/Headers "$bundle/Headers"
ln -s Versions/Current/Modules "$bundle/Modules"
echo "$bundle"
