#!/bin/bash
# Builds a Swift overlay on a Mac with Xcode: Overlays/<Module>/Sources compiled as
# the Swift module <Module> over the SDK's Objective-C or C headers of the
# same name, as Apple builds its overlays, with library evolution, and
# linked as libswift<Module>.dylib in the directory given, with the install
# name Apple's has, so programs built against the SDK bind to it.
#
# An overlay of additions (Overlays/<Name>/module-name names the module it adds to)
# is Swift API newer than that module's overlay: it is compiled as that
# module, for its symbols, and linked as libswift<Name>.dylib.
#
# Usage: [OVERLAY_PLATFORM=macosx] [OVERLAY_TARGET=<triple>] Scripts/build-overlay.sh <Module> [output directory]
#   default output: .build/swift-runtime
#   default target: arm64-apple-ios18.0, or arm64-apple-macos15.0 for the
#   macOS SDK. OVERLAY_TARGET names another, and its SDK with it:
#   x86_64-apple-macos15.0 for macOS on x86_64,
#   x86_64-apple-ios18.0-simulator for iOS on x86_64 (the simulator),
#   x86_64-apple-ios18.0-macabi for Mac Catalyst.
# OVERLAY_STEP does half of the work, for Scripts/build-frameworks-linux.py, as
# FRAMEWORK_STEP does (Scripts/build-implemented-framework.sh): "compile" makes
# the module, the objects and a library whose missing symbols are looked for
# when it runs; "link" links the objects again and allows no missing symbol.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -ge 1 ] || { echo "usage: $0 <Module> [output directory]" >&2; exit 1; }

module=$1
step=${OVERLAY_STEP:-}
case $step in '' | compile | link) ;; *) echo "OVERLAY_STEP is compile or link" >&2; exit 1 ;; esac
src=Overlays/$module
[ -d "$src/Sources" ] || { echo "$src/Sources: no such module" >&2; exit 1; }
out=${2:-.build/swift-runtime}
work=.build/overlays/$module
swift_module=$module
[ -f "$src/module-name" ] && swift_module=$(tr -d '[:space:]' < "$src/module-name")
# A macOS overlay (<Module>/platform says macosx) is built over the macOS
# SDK; OVERLAY_PLATFORM=macosx builds any other for macOS too.
platform=iphoneos
[ -f "$src/platform" ] && platform=$(tr -d '[:space:]' < "$src/platform")
# Without OVERLAY_PLATFORM, a target names its SDK: the simulator's for
# -simulator, macOS's for macos and -macabi.
case ${OVERLAY_TARGET:-} in
*-simulator) platform=iphonesimulator ;;
*-macos* | *-macabi) platform=macosx ;;
esac
platform=${OVERLAY_PLATFORM:-$platform}
sdk=$(darwin_sdk "$platform")
target=arm64-apple-ios18.0
[ "$platform" = macosx ] && target=arm64-apple-macos15.0
target=${OVERLAY_TARGET:-$target}
# A module whose declarations need newer releases than the target's names
# them in <Module>/deployment (26.0, say), for macOS and iOS alike.
if [ -f "$src/deployment" ]; then
    target=$(printf '%s' "$target" | sed -E "s/(macos|ios)[0-9.]+/\1$(tr -d '[:space:]' < "$src/deployment")/")
fi
mkdir -p "$work" "$out"

# Declarations the SDK's public headers lack, in <Module>/include.
includes=()
[ -d "$src/include" ] && includes=(-I "$src/include")

# Compiler flags of the module's own, one per line, in Overlays/<Module>/swiftc-flags.
# $SDK_DIR in one is the SDK being built against, and $PLATFORM_DIR in one is the SDK's platform directory, the selected
# Xcode's (XCTest's frameworks are there, not in the SDK).
platform_dir=$(darwin_platform_path "$platform")
flags=()
if [ -f "$src/swiftc-flags" ]; then
    while IFS= read -r flag; do [ -n "$flag" ] && flag=${flag//\$PLATFORM_DIR/$platform_dir}; flags+=("${flag//\$SDK_DIR/$sdk}"); done < "$src/swiftc-flags"
fi

# Mac Catalyst's frameworks and Swift modules are under the macOS SDK's
# System/iOSSupport, where its libraries are installed too.
install=/usr/lib/swift
c_flags=()
case $target in *-macabi)
    install=/System/iOSSupport/usr/lib/swift
    support=$sdk/System/iOSSupport
    c_flags=(-isystem "$support/usr/include" -iframework "$support/System/Library/Frameworks")
    flags+=(-Fsystem "$support/System/Library/Frameworks" -I "$support/usr/lib/swift" -L "$support/usr/lib/swift"
            -Xcc -isystem -Xcc "$support/usr/include" -Xcc -iframework -Xcc "$support/System/Library/Frameworks") ;;
esac

# A module of libSystem's headers (os) has no framework to link, and neither has one whose framework is
# headers alone, with no library or stub (Spatial, in a sysroot that has this repository's headers).
framework=()
for dir in "$sdk/System/Library/Frameworks" "$sdk/System/iOSSupport/System/Library/Frameworks"; do
    [ -d "$dir/$swift_module.framework" ] &&
        { [ -e "$dir/$swift_module.framework/$swift_module.tbd" ] || [ -e "$dir/$swift_module.framework/$swift_module" ]; } &&
        framework=(-framework "$swift_module")
done

# A framework with no headers is written in Swift alone: there is no C
# module of its own to import underneath it.
underlying=(-import-underlying-module)
for dir in "$sdk/System/Library/Frameworks" "$sdk/System/iOSSupport/System/Library/Frameworks"; do
    [ -d "$dir/$swift_module.framework" ] && [ ! -d "$dir/$swift_module.framework/Headers" ] && [ ! -d "$src/include" ] && underlying=()
done

sources=()
while IFS= read -r file; do sources+=("$file"); done < <(find "$src/Sources" -name '*.swift' | sort)

# C in <Module>/Sources, for what Swift cannot call itself (a C function's
# variadic arguments), linked into the same library.
objects=()
while IFS= read -r file; do
    object=$work/$(basename "${file%.c}").o
    [ "$step" = link ] || darwin_clang "$platform" -target "$target" -isysroot "$sdk" -O2 -fPIC ${c_flags[@]+"${c_flags[@]}"} -c "$file" -o "$object"
    objects+=("$object")
done < <(find "$src/Sources" -name '*.c' | sort)

# In two steps, the Swift is one object, compiled once. What imports the
# module links the library, which a module of the SDK says for itself.
if [ -n "$step" ]; then
    case " ${flags[*]-} " in *" -module-link-name "*) ;; *) [ "$module" != "$swift_module" ] || flags+=(-module-link-name "swift$module") ;; esac
    undefined=()
    # Modules of packages, which a framework's own can be over.
    [ ! -d "$out/.package-modules" ] || flags+=(-I "$out/.package-modules")
    [ "$step" = link ] || { undefined=(-Xlinker -undefined -Xlinker dynamic_lookup); install=@rpath; }
    [ "$step" = link ] || darwin_swiftc "$platform" -target "$target" -sdk "$sdk" \
        -module-name "$swift_module" -parse-as-library ${underlying[@]+"${underlying[@]}"} \
        -enable-library-evolution -swift-version 5 -O -wmo \
        -emit-module -emit-module-path "$work/$swift_module.swiftmodule" \
        ${includes[@]+"${includes[@]}"} ${flags[@]+"${flags[@]}"} "${sources[@]}" -c -o "$work/$swift_module.swift.o"
    darwin_swiftc "$platform" -target "$target" -sdk "$sdk" -emit-library -module-name "$swift_module" \
        ${flags[@]+"${flags[@]}"} ${undefined[@]+"${undefined[@]}"} "$work/$swift_module.swift.o" \
        ${objects[@]+"${objects[@]}"} ${framework[@]+"${framework[@]}"} \
        -Xlinker -install_name -Xlinker "$install/libswift$module.dylib" \
        -o "$out/libswift$module.dylib"
    echo "$out/libswift$module.dylib"
    exit 0
fi
darwin_swiftc "$platform" -target "$target" -sdk "$sdk" \
    -module-name "$swift_module" -parse-as-library ${underlying[@]+"${underlying[@]}"} \
    -enable-library-evolution -swift-version 5 -O -wmo \
    -emit-library -emit-module -emit-module-path "$work/$swift_module.swiftmodule" \
    ${includes[@]+"${includes[@]}"} ${flags[@]+"${flags[@]}"} "${sources[@]}" ${objects[@]+"${objects[@]}"} ${framework[@]+"${framework[@]}"} \
    -Xlinker -install_name -Xlinker "$install/libswift$module.dylib" \
    -o "$out/libswift$module.dylib"
echo "$out/libswift$module.dylib"
