#!/bin/bash
# Builds a framework implemented in Swift behind headers of its own:
# Frameworks/<Name>/include/<Name> is the Objective-C interface, written for
# this project (with a module.modulemap in include, as a Swift package lays it out), and Frameworks/<Name>/Sources the Swift that implements it with
# @objc @implementation. The result is <Name>.framework in the output
# directory, with the Headers, the module map and the Swift module beside
# the binary. A framework with no include directory is Swift only (the
# Sources may be in Sources/<Name>, as a Swift package lays them out), and
# has a Swift module and no module map.
#
# Usage: [FRAMEWORK_TARGET=<triple>] [FRAMEWORK_INSTALL_NAME=<path>] Scripts/build-implemented-framework.sh <Name> [output directory]
#   default output: .build/frameworks
#   default target: arm64-apple-ios18.0-macabi, Mac Catalyst, which the
#   programs on the other targets bind to as well (x86_64-apple-ios18.0-macabi
#   for Intel). Also: arm64-apple-macos15.0 and x86_64-apple-macos15.0 for
#   a macOS framework.
#   default install name: where the system keeps the framework on that
#   target; FRAMEWORK_INSTALL_NAME names another, @rpath/<Name>.framework/<Name>
#   say, to run a program against a framework built here.
#   A framework that depends on another of this repository's (a
#   Dependencies file beside its Sources) builds that one first, into the
#   same output directory.
#   A framework over C libraries of the machine lists them in a
#   SystemLibraries file beside its Sources, a line for each: the directory
#   (relative to that file) holding the library's module map, then its
#   pkg-config name. The module map and the headers go on the compiler's
#   path and the library is linked; pkg-config must find every one.
#   A framework that reaches the platform layer has a UsesPlatform file beside
#   its Sources. The layer's C headers are found in $TKP_INCLUDE, by default the
#   include directory of a tunki-platform checkout beside this repository's.
#   A framework that exports none of its Swift symbols says so with a
#   HidesSwiftSymbols file beside its Sources.
#   A framework whose Swift doesn't use its own headers says so with a
#   SwiftWithoutHeaders file beside its Sources: they aren't imported, which
#   Swift can't do where an overlay of the SDK imports the framework again.
#   A framework whose Swift API, in Sources/Overlay, is over its own headers all the same says so with an
#   OverlayOverSysroot file beside its Sources. Over this repository's sysroot, which has no overlay that imports the
#   framework again, the two files above count for nothing: the Swift imports the headers and its symbols are
#   exported. Over a Mac's SDK they hold, and Sources/Overlay is left out.
#   A framework with an InterfaceOnly file beside its Sources is left without its binary Swift module, so that programs
#   import its textual interface, as they do the SDK's. The binary one also has the Swift that implements the headers'
#   classes, and with it Swift does not let a program's subclass inherit the headers' convenience initializers.
#   A framework whose module the SDK marks [system] has a SystemModule file
#   beside its Sources: the built framework's module map says [system] too, so
#   that Swift imports NSUInteger as Int from its headers, as it does from the
#   SDK's, and clients get no warnings from them. The framework's own Swift is
#   compiled before the attribute is written: there NSUInteger is UInt, which
#   is what gives its methods and properties the unsigned type encoding (Q)
#   that the Objective-C runtime reports for the system's.
#   C that a framework's Swift calls and no program sees is declared in an
#   InternalHeaders directory beside its Sources, with a module map: on the
#   compiler's path, and in no bundle. The Swift imports such a module for
#   its implementation only (@_implementationOnly), so that what imports
#   the framework needs none of it.
#   A framework whose declarations need newer releases than the target's
#   names them in a deployment file beside its Sources (26.0, say), for
#   macOS and iOS alike.
#   API notes for what imports a framework, but not for its own Swift, which
#   implements the declarations by the names the headers give, are in
#   ClientNotes.apinotes beside its Sources. The two steps below lay them
#   out; a build in one leaves the names to the SDK's overlay.
#   Compiler flags of a framework's own are in a swiftc-flags file beside its
#   Sources, one a line. $SDK_DIR in one is the SDK being built against, and
#   $PLATFORM_DIR that SDK's platform directory.
#   A framework whose declarations use a module of the SDK that the compiler
#   lets no source import, since it is part of another one to its users
#   (SwiftUICore, to SwiftUI's), names it in an SDKInterfaces file beside its
#   Sources, one a line. The module is read from a copy of the SDK's Swift
#   interface, kept in the output directory, that does not name the other
#   one. The library is linked to the SDK's stub, as to any framework that is
#   not built here.
#   A private framework of the system, which has no stub in the SDK, has a
#   PrivateFramework file beside its Sources: its default install name is in
#   PrivateFrameworks, versioned as the system's are on macOS and Mac Catalyst.
#   FRAMEWORK_STEP does half of the work, for Scripts/build-frameworks-linux.py,
#   which builds every framework over stubs of the others. Those named in
#   Dependencies are then in the sysroot already, and are not built here.
#   "headers" lays out the headers and the module map only.
#   "compile" makes the headers, the Swift module and the objects, and a
#   library whose missing symbols are looked for when it runs, to list its own.
#   "link" links the same objects again and allows no missing symbol.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -ge 1 ] || { echo "usage: $0 <Name> [output directory]" >&2; exit 1; }

name=$1
step=${FRAMEWORK_STEP:-}
case $step in '' | headers | compile | link) ;; *) echo "FRAMEWORK_STEP is headers, compile or link" >&2; exit 1 ;; esac
# <Name>Private is the private framework of <Name>: Frameworks/<Name>/Private.
src=Frameworks/$name
case $name in *Private) src=Frameworks/${name%Private}/Private ;; esac
[ -d "$src/Sources" ] || [ "$step" = headers ] || { echo "$src/Sources: no such framework" >&2; exit 1; }
out=${2:-.build/frameworks}
default_target=arm64-apple-ios18.0-macabi
# AppKit, Carbon's HIToolbox and QTKit exist on macOS only.
case $name in
    AppKit | Carbon | HIToolbox | QTKit) default_target=arm64-apple-macos15.0 ;;
esac
# So does a framework that has headers and placeholders only. For an older macOS, the linker takes some of
# the frameworks they need by the names they had then.
[ ! -d "$src/Sources" ] || [ -n "$(find "$src/Sources" -name '*.swift' | head -1)" ] || default_target=arm64-apple-macos26.0
target=${FRAMEWORK_TARGET:-$default_target}
if [ -f "$src/deployment" ]; then
    target=$(printf '%s' "$target" | sed -E "s/(macos|ios)[0-9.]+/\1$(tr -d '[:space:]' < "$src/deployment")/")
fi
# AppKit is a macOS framework that Mac Catalyst processes load as well: the
# SDK's is one zippered binary for both. Asked for a Catalyst target, it is
# built for macOS with that target as the variant, against the macOS
# availability of its headers, which mark what Catalyst cannot use.
case $name:$target in
AppKit:*-macabi)
    [ -n "${FRAMEWORK_TARGET_VARIANT:-}" ] || export FRAMEWORK_TARGET_VARIANT=$target
    target=${target%%-*}-apple-macos15.0 ;;
esac
platform=macosx
case $target in
*-simulator) platform=iphonesimulator ;;
*-macos* | *-macabi) platform=macosx ;;
*) platform=iphoneos ;;
esac
sdk=$(darwin_sdk "$platform")

install_name=${FRAMEWORK_INSTALL_NAME:-}
flags=()
if [ -f "$src/swiftc-flags" ]; then
    platform_dir=$(darwin_platform_path "$platform")
    while IFS= read -r flag; do
        [ -n "$flag" ] || continue
        flag=${flag//\$PLATFORM_DIR/$platform_dir}
        flags+=("${flag//\$SDK_DIR/$sdk}")
    done < "$src/swiftc-flags"
fi
stub=$sdk/System/Library/Frameworks/$name.framework/$name.tbd
fallback=/System/Library/Frameworks/$name.framework/$name
# Carbon's public subframework has a nested SDK install name.
if [ "$name" = HIToolbox ]; then
    stub=$sdk/System/Library/Frameworks/Carbon.framework/Frameworks/HIToolbox.framework/HIToolbox.tbd
    fallback=/System/Library/Frameworks/Carbon.framework/Versions/A/Frameworks/HIToolbox.framework/Versions/A/HIToolbox
fi
# So do the public subframeworks of the other umbrella frameworks.
if [ "$platform" = macosx ] && [ ! -f "$stub" ]; then
    for nested_stub in "$sdk"/System/Library/Frameworks/*.framework/Frameworks/"$name.framework/$name.tbd"; do
        [ ! -f "$nested_stub" ] || { stub=$nested_stub; break; }
    done
    private_stub=$sdk/System/Library/PrivateFrameworks/$name.framework/$name.tbd
    [ -f "$stub" ] || [ ! -f "$private_stub" ] || stub=$private_stub
fi
case $target in
*-macabi)
    support=$sdk/System/iOSSupport
    catalyst_stub=$support/System/Library/Frameworks/$name.framework/$name.tbd
    if [ -f "$catalyst_stub" ]; then stub=$catalyst_stub; fi
    # One that needs Catalyst's UIKit can't be the macOS framework that the SDK has by this name.
    [ ! -f "$src/UsesSDKFrameworks" ] || [ ! -f "$stub" ] || grep -q maccatalyst "$stub" || stub=
    fallback=/System/iOSSupport/System/Library/Frameworks/$name.framework/$name
    # Catalyst's own frameworks directory is left off the search path: the
    # SDK's UIKit is in it, and a module of that name must be ours. A
    # framework that needs another one from there gets it by name.
    flags+=(-I "$support/usr/lib/swift" -Xcc -isystem -Xcc "$support/usr/include")
    # A framework with a UsesSDKFrameworks file imports the SDK's own UIKit (and the rest of
    # Catalyst's frameworks), searched after this build's directory.
    [ ! -f "$src/UsesSDKFrameworks" ] || flags+=(-F "$support/System/Library/Frameworks") ;;
esac
if [ -f "$src/PrivateFramework" ]; then
    case $target in
    *-macabi) fallback=/System/iOSSupport/System/Library/PrivateFrameworks/$name.framework/Versions/A/$name ;;
    *-macos*) fallback=/System/Library/PrivateFrameworks/$name.framework/Versions/A/$name ;;
    *) fallback=/System/Library/PrivateFrameworks/$name.framework/$name ;;
    esac
fi
# A framework's install name can be versioned on macOS and can differ from
# the directory used to find it in the Catalyst SDK. Use the SDK's declared
# name for an existing system framework; project-only modules use the fallback.
if [ -z "$install_name" ]; then
    if [ -f "$stub" ]; then
        install_name=$(awk '/^[[:space:]]*install-name:[[:space:]]*/ { print $2; exit }' "$stub" | tr -d "'\"")
        [ -n "$install_name" ] || { echo "No install name in $stub" >&2; exit 1; }
    else
        install_name=$fallback
        # A Linux sysroot has no stubs for most system frameworks. A macOS
        # system framework is versioned, so that is the name programs bind to;
        # a private module of this repository keeps the plain fallback, as on a Mac.
        case $(uname):$target:$name in
            Darwin:*) ;;
            *:*-macos*:*Private) ;;
            *:*-macos*:*) [ "$name" = HIToolbox ] || install_name=/System/Library/Frameworks/$name.framework/Versions/A/$name ;;
        esac
        if [ -n "${FRAMEWORK_TARGET_VARIANT:-}" ]; then
            install_name=/System/Library/Frameworks/$name.framework/$name
        fi
    fi
fi

# SDK frameworks shared by macOS and Catalyst are zippered libraries. The
# linker requires both platform variants for an install name in the macOS
# system framework directory, and in its private one, where UIFoundation is.
variant=${FRAMEWORK_TARGET_VARIANT:-}
case $target:$install_name in
    *-macabi:/System/Library/Frameworks/* | *-macabi:/System/Library/PrivateFrameworks/*)
        variant=${variant:-${target%%-*}-apple-macos15.0} ;;
esac
[ -z "$variant" ] || flags+=(-target-variant "$variant")

# A framework built over another one of this repository's lists it in
# Frameworks/<Name>/Dependencies, one name a line (<Name>Private is found in
# Frameworks/<Name>/Private). Each is built first,
# into the same directory, which -F searches before the SDK's own: the
# dependency the framework sees is ours, not the SDK's. Those in Dependencies.ios
# are for iOS, its simulator and Mac Catalyst only, and those in
# Dependencies.macabi for Mac Catalyst only: AppKit, which a Catalyst process
# has beside UIKit. They are built first: AppKit is built for macOS with
# Catalyst as its variant, and so is what it depends on, and a framework both
# depend on must be left as the one built for Catalyst, whose Swift module the
# framework's own Swift can read.
dependencies=()
case $target in *-macabi) [ ! -f "$src/Dependencies.macabi" ] || dependencies+=("$src/Dependencies.macabi") ;; esac
[ ! -f "$src/Dependencies" ] || dependencies+=("$src/Dependencies")
case $target in *-ios*) [ ! -f "$src/Dependencies.ios" ] || dependencies+=("$src/Dependencies.ios") ;; esac
[ -z "$step" ] || dependencies=()
for list in ${dependencies[@]+"${dependencies[@]}"}; do
    while IFS= read -r dependency; do
        [ -n "$dependency" ] || continue
        dependency_install=
        case $install_name in @rpath/*) dependency_install=@rpath/$dependency.framework/$dependency ;; esac
        FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=$dependency_install FRAMEWORK_TARGET_VARIANT=$variant \
            Scripts/build-implemented-framework.sh "$dependency" "$out" >/dev/null
        # Named here, it comes before what the SDK's modules link: OpenGL has functions of the same names as OpenGLES.
        case $list in *.ios | *.macabi) flags+=(-framework "$dependency") ;; esac
    done < "$list"
done

# Core Text's engine is over font libraries, which on macOS are the machine's. It has none for Mac Catalyst: those are built.
case $name:$target in
CoreText:*-macabi | CoreTextPrivate:*-macabi)
    font_libraries=$(Scripts/build-font-libraries.sh "$target")
    export PKG_CONFIG_PATH="$font_libraries${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}" ;;
esac

triple=$(echo "$target" | perl -pe 's/(ios|macos)[0-9.]+/$1/')
bundle=$out/$name.framework
if [ "$step" != link ]; then
    rm -rf "$bundle"
    mkdir -p "$bundle/Modules/$name.swiftmodule"
fi
# What the first of two steps leaves for the second. Apple's linker lets no
# library with a name of the system's leave symbols for later.
undefined=()
[ "$step" != compile ] || { undefined=(-Xlinker -undefined -Xlinker dynamic_lookup); install_name=@rpath/$name.framework/$name; }
# Private modules that depend on externally packaged Swift libraries use
# SwiftPM to build their dependency graph, including host plugins.
if [ -f "$src/PackageBuild" ]; then
    scratch=.build/native-private/$target
    # Its packages are not the others': see below.
    [ "$name" != SecurityPrivate ] || scratch=.build/native-private/$name-$target
    # The manifest lists each framework's C and Objective-C files from disk, and
    # a cached manifest would keep an old list, so it is evaluated every time.
    # The install name written below is longer than the package's, and needs room in the image.
    package_flags=(--build-system native --scratch-path "$scratch" --triple "$target" --sdk "$sdk" -c release --product "$name" --manifest-cache none -Xlinker -headerpad_max_install_names)
    # An arm64 target's code is for apple-a7, plain Armv8.0, as Scripts/darwin-toolchain.sh builds the rest. A package
    # with an older deployment target would also link the toolchain's Swift 5.6 compatibility archive, which has
    # Armv8.1 atomics, and is not needed: the Swift runtime of every target here is newer.
    case $target in arm64-*)
        package_flags+=(-Xswiftc -target-cpu -Xswiftc apple-a7 -Xswiftc -disable-autolinking-runtime-compatibility
                        -Xcc -mcpu=apple-a7 -Xcxx -mcpu=apple-a7) ;;
    esac
    # Pass the variant only to Catalyst compiler invocations. SwiftPM also
    # uses this compiler to build plugins and macros for the macOS host.
    if [ -n "$variant" ]; then
        export FRAMEWORK_SWIFTC=$(darwin_find swiftc)
        export FRAMEWORK_SWIFT_TARGET_VARIANT=$variant
        export SWIFT_EXEC="$PWD/Scripts/zippered-swiftc.sh"
    fi
    # HIToolbox's dependency only resolves for macOS, MobileDevice's
    # libraries are the machine's, and QTKit is for macOS (see Package.swift).
    case $target in
        *-macos*) ;;
        *) export FRAMEWORKS_WITHOUT_HITOOLBOX=1 FRAMEWORKS_WITHOUT_MOBILEDEVICE=1 FRAMEWORKS_WITHOUT_QTKIT=1 ;;
    esac
    # Only Core Text needs its engine, whose libraries are the machine's too.
    [ "$name" = CoreTextPrivate ] || export FRAMEWORKS_WITHOUT_CORETEXT=1
    # Security is below CryptoKit, which swift-crypto would otherwise use.
    if [ "$name" = SecurityPrivate ] && [ "$(uname)" = Darwin ]; then
        export FRAMEWORKS_SWIFT_CRYPTO=$(Scripts/fetch-swift-crypto.sh)
    fi
    if [ "$(uname)" = Darwin ]; then
        swift build "${package_flags[@]}" >&2
        product_dir=$(swift build "${package_flags[@]}" --show-bin-path)
    else
        # SwiftPM can't build for a Darwin target against the sysroot.
        scratch=.build/native-private/packages
        product_dir=.build/native-private/$target
        python3 Scripts/package-linux.py "$name" --target "$target" --sdk "$sdk" --scratch "$scratch" --output "$product_dir" --step "$step" >&2
        product_dir=$product_dir/$name
    fi
    cp "$product_dir/lib$name.dylib" "$bundle/$name"
    "$(darwin_find install_name_tool)" -id "$install_name" "$bundle/$name"
    # On Linux, ld64 has already signed the image ad hoc.
    [ "$(uname)" != Darwin ] || codesign --force --sign - "$bundle/$name" >&2
    cp "$product_dir/Modules/$name.swiftmodule" "$bundle/Modules/$name.swiftmodule/$triple.swiftmodule"
    mkdir -p "$out/.package-modules"
    for module in "$product_dir/Modules/"*.swiftmodule; do
        [ "$(basename "$module")" = "$name.swiftmodule" ] || cp "$module" "$out/.package-modules/"
    done
    rm -f "$out/.package-modules/$name.swiftmodule"
    # Swift modules that import a C module need its module map to be found too.
    for cmodule in CSystemZlib CZlib CFFmpeg CFFmpegFilter CFFmpegFormat CFFmpegResample CFFmpegScale CFontConfig CFreeType CHarfBuzz; do
        for map in "$scratch"/checkouts/*/Sources/"$cmodule"/module.modulemap "$scratch"/checkouts/*/Sources/"$cmodule"/include/module.modulemap; do
            [ -f "$map" ] || continue
            rm -rf "$out/.package-modules/$cmodule"
            cp -R "$(dirname "$map")" "$out/.package-modules/$cmodule"
            chmod -R u+w "$out/.package-modules/$cmodule"
            break
        done
    done
    # Those that import a system library's C module need its headers too: links to them
    # beside the module maps are found the same way. The module map comes with the packages
    # whatever is built, so a machine without FFmpeg has it too: only what imports it fails there.
    if [ -d "$out/.package-modules/CFFmpeg" ]; then
        for library in libavcodec libavfilter libavformat libavutil libswresample libswscale; do
            pkg-config --exists "$library" || continue
            include=$(pkg-config --variable=includedir "$library")
            ln -sfn "$include/$library" "$out/.package-modules/$library"
        done
    fi
    [ -z "$step" ] || [ ! -d "$out/.package-modules/CFontConfig" ] ||
        ln -sfn "$(pkg-config --variable=includedir fontconfig)/fontconfig" "$out/.package-modules/fontconfig"
    echo "$bundle"
    exit 0
fi

if [ -d "$out/.package-modules" ]; then
    flags+=(-I "$out/.package-modules")
    # The engine of Core Text is over the machine's font libraries. In the two
    # steps every framework finds the modules of all packages, and it among them.
    if [ "$name" = CoreText ] || [ -n "$step" ]; then
        for flag in $(pkg-config --cflags fontconfig freetype2 harfbuzz); do flags+=(-Xcc "$flag"); done
    fi
fi
# Umbrella frameworks preserve the SDK dylib reexport relationships.
if [ -f "$src/Reexports" ]; then
    nested="$sdk/System/Library/Frameworks/$name.framework/Frameworks"
    [ ! -d "$nested" ] || flags+=(-F "$nested")
    while IFS= read -r dependency; do
        [ -n "$dependency" ] || continue
        flags+=(-Xlinker -reexport_framework -Xlinker "$dependency")
    done < "$src/Reexports"
fi
# C libraries of the machine (see above). They are not in the dyld shared
# cache, so neither is the framework.
if [ -f "$src/SystemLibraries" ] && [ "$step" != headers ]; then
    while read -r library_dir package; do
        [ -n "$library_dir" ] || continue
        pkg-config --exists "$package" || { echo "$name: pkg-config does not find $package" >&2; exit 1; }
        flags+=(-I "$src/$library_dir")
        for flag in $(pkg-config --cflags "$package"); do flags+=(-Xcc "$flag"); done
        for flag in $(pkg-config --libs "$package"); do flags+=("$flag"); done
    done < "$src/SystemLibraries"
    flags+=(-Xlinker -not_for_dyld_shared_cache)
fi
platform_include=
if [ -f "$src/UsesPlatform" ] && [ "$step" != headers ]; then
    tkp=${TKP_INCLUDE:-}
    for candidate in ../tunki-platform/include ../../tunki-platform/include .build/platform/include; do
        [ -n "$tkp" ] || { [ ! -f "$candidate/TKP.h" ] || tkp=$candidate; }
    done
    [ -f "${tkp:-.}/TKP.h" ] || { echo "TKP_INCLUDE: no platform headers in $tkp" >&2; exit 1; }
    flags+=(-I "$tkp")
    platform_include=$tkp
fi
# The Swift API of a framework with an OverlayOverSysroot file is built over the sysroot alone (see above).
hides=$src/HidesSwiftSymbols without_headers=$src/SwiftWithoutHeaders overlay=yes
if [ -f "$src/OverlayOverSysroot" ]; then
    if [ "$(uname)" = Darwin ]; then overlay=; else hides= without_headers=; fi
fi
# Only the Objective-C and C interface is exported.
[ ! -f "$hides" ] || flags+=(-Xlinker -unexported_symbol -Xlinker '_$s*' -Xlinker -unexported_symbol -Xlinker '_symbolic _$s*')
# The SDK's modules that it can import only from a changed copy of their interface (see above). The SDK's
# interfaces are arm64e's for arm64, but for the simulator's. The steps build over this repository's
# modules alone.
if [ -f "$src/SDKInterfaces" ] && [ -z "$step" ]; then
    while IFS= read -r module; do
        [ -n "$module" ] || continue
        interfaces=$sdk/System/Library/Frameworks/$module.framework/Modules/$module.swiftmodule
        interface=$interfaces/$triple.swiftinterface
        [ -f "$interface" ] || interface=$interfaces/$(printf '%s' "$triple" | sed 's/^arm64-/arm64e-/').swiftinterface
        [ -f "$interface" ] || { echo "$interface: no such interface in the SDK" >&2; exit 1; }
        mkdir -p "$out/.sdk-interfaces/$module.swiftmodule"
        sed 's/ -public-module-name [^ ]*//; s/-target arm64e-/-target arm64-/' "$interface" > "$out/.sdk-interfaces/$module.swiftmodule/$triple.swiftinterface"
    done < "$src/SDKInterfaces"
    flags+=(-I "$out/.sdk-interfaces")
fi
underlying=(-import-underlying-module)
[ -d "$src/include" ] || underlying=()
# The attribute a module of the system has, with the space that goes before it. A framework with
# Swift gets it after the Swift is compiled, so that its own sources see NSUInteger as UInt.
system_module=
[ ! -f "$src/SystemModule" ] || system_module=' [system]'
if [ -d "$src/include" ] && [ "$step" != link ]; then
    mkdir -p "$bundle/Headers"
    # Headers may be in folders, which the names they are included by have.
    cp -R "$src/include/$name"/. "$bundle/Headers/"
    # API notes beside the headers tell Swift what a header cannot.
    for notes in "$src/include/$name"/*.apinotes; do [ ! -f "$notes" ] || cp "$notes" "$bundle/Headers/"; done
    [ "$step" != headers ] || [ ! -f "$src/ClientNotes.apinotes" ] || cp "$src/ClientNotes.apinotes" "$bundle/Headers/$name.apinotes"
    # The module of some is the whole folder: _LocationEssentials' umbrella header has another name, and
    # IOSurface's leaves the class out.
    umbrella="umbrella header \"$name.h\""
    ! grep -q "umbrella \"$name\"" "$src/include/module.modulemap" 2>/dev/null || umbrella='umbrella "Headers"'
    cat > "$bundle/Modules/module.modulemap" <<MAP
framework module $name {
    $umbrella
    export *
    module * { export * }
$(sed -n -e "/^    explicit module /,/^    }/{" -e "s|\"$name/|\"|" -e p -e "}" "$src/include/module.modulemap" 2>/dev/null || true)
}
MAP
fi
[ ! -f "$without_headers" ] || underlying=()
[ ! -d "$src/InternalHeaders" ] || flags+=(-I "$src/InternalHeaders")

sources=()
while IFS= read -r file; do
    case $overlay:$file in :"$src/Sources/Overlay/"*) ;; *) sources+=("$file") ;; esac
done < <(find "$src/Sources" -name '*.swift' 2>/dev/null | sort)

if [ "$step" = headers ]; then
    map=$bundle/Modules/module.modulemap
    if [ ${#sources[@]} -eq 0 ]; then
        sed "s/^module /framework module /; s/^framework module $name {/framework module $name$system_module {/; s|\"$name/|\"|; s|umbrella \"$name\"|umbrella \"Headers\"|" \
            "$src/include/module.modulemap" > "$map"
    elif [ -n "$system_module" ]; then
        sed "s/^framework module $name {/framework module $name$system_module {/" "$map" > "$map.system"
        mv "$map.system" "$map"
    fi
    echo "$bundle"
    exit 0
fi

# Sources in C or Objective-C (the exported constants, data symbols Swift
# cannot write) are compiled to objects and linked in with the Swift.
objects=()
clang_flags=()
[ -z "$platform_include" ] || clang_flags+=(-I "$platform_include")
[ ! -d "$src/InternalHeaders" ] || clang_flags+=(-I "$src/InternalHeaders")
# An umbrella framework's headers include those of the frameworks inside it.
[ ! -d "$sdk/System/Library/Frameworks/$name.framework/Frameworks" ] || clang_flags+=(-F "$sdk/System/Library/Frameworks/$name.framework/Frameworks")
# A framework inside an umbrella includes its neighbours.
case $stub in */Frameworks/*.framework/Frameworks/*) clang_flags+=(-F "$(dirname "$(dirname "$stub")")") ;; esac
case $target in
*-macabi) clang_flags+=(-isystem "$sdk/System/iOSSupport/usr/include" -iframework "$sdk/System/iOSSupport/System/Library/Frameworks") ;;
esac
[ -z "$variant" ] || clang_flags+=(-darwin-target-variant "$variant")
if [ "$name" = Carbon ]; then
    clang_flags+=(-F "$sdk/System/Library/Frameworks/Carbon.framework/Frameworks")
fi
# Those of sources that are gone must not be linked by what takes all of them.
[ "$step" = link ] || rm -rf "$out/.objects/$name"
mkdir -p "$out/.objects/$name"
while IFS= read -r file; do
    object=$out/.objects/$name/$(basename "$file").o
    [ "$step" = link ] || darwin_clang "$platform" -target "$target" -isysroot "$sdk" -F "$out" ${clang_flags[@]+"${clang_flags[@]}"} \
        -fobjc-arc -fno-modules -O2 -c "$file" -o "$object"
    objects+=("$object")
done < <(find "$src/Sources" \( -name '*.m' -o -name '*.c' \) | sort)

# A framework with no Swift yet (Scripts/scaffold-framework.py lays them out) is linked by
# Clang, with the module map of its include directory.
if [ ${#sources[@]} -eq 0 ]; then
    [ "$step" = link ] || sed "s/^module /framework module /; s/^framework module $name {/framework module $name$system_module {/; s|\"$name/|\"|; s|umbrella \"$name\"|umbrella \"Headers\"|" \
        "$src/include/module.modulemap" > "$bundle/Modules/module.modulemap"
    [ "$step" = link ] || rmdir "$bundle/Modules/$name.swiftmodule"
    link=(${undefined[@]+"${undefined[@]}"})
    if [ -f "$src/Reexports" ]; then
        for nested in "$sdk"/System/Library/Frameworks/"$name".framework/Frameworks; do
            [ ! -d "$nested" ] || link+=(-F "$nested")
        done
        while IFS= read -r dependency; do
            [ -z "$dependency" ] || link+=("-Wl,-reexport_framework,$dependency")
        done < "$src/Reexports"
    fi
    darwin_clang "$platform" -target "$target" -isysroot "$sdk" -dynamiclib -F "$out" ${clang_flags[@]+"${clang_flags[@]}"} \
        ${link[@]+"${link[@]}"} "${objects[@]}" -fobjc-link-runtime -install_name "$install_name" -o "$bundle/$name"
    echo "$bundle"
    exit 0
fi

# In two steps, the Swift is one object, compiled once.
if [ -n "$step" ]; then
    object=$out/.objects/$name/$name.swift.o
    [ "$step" = link ] || darwin_swiftc "$platform" -target "$target" -sdk "$sdk" -F "$out" \
        -module-name "$name" -parse-as-library ${underlying[@]+"${underlying[@]}"} \
        -enable-library-evolution -swift-version 5 -O -wmo -emit-module \
        -emit-module-path "$bundle/Modules/$name.swiftmodule/$triple.swiftmodule" \
        -emit-module-interface-path "$bundle/Modules/$name.swiftmodule/$triple.swiftinterface" \
        ${flags[@]+"${flags[@]}"} "${sources[@]}" -c -o "$object"
    darwin_swiftc "$platform" -target "$target" -sdk "$sdk" -F "$out" -emit-library -module-name "$name" \
        ${flags[@]+"${flags[@]}"} ${undefined[@]+"${undefined[@]}"} "$object" ${objects[@]+"${objects[@]}"} \
        -Xlinker -install_name -Xlinker "$install_name" -o "$bundle/$name"
else
# The framework's own directory comes first, so that <Name>/<Name>.h is
# ours and not the SDK's.
darwin_swiftc "$platform" -target "$target" -sdk "$sdk" -F "$out" \
    -module-name "$name" -parse-as-library ${underlying[@]+"${underlying[@]}"} \
    -enable-library-evolution -swift-version 5 -O -wmo \
    -emit-library -emit-module \
    -emit-module-path "$bundle/Modules/$name.swiftmodule/$triple.swiftmodule" \
    -emit-module-interface-path "$bundle/Modules/$name.swiftmodule/$triple.swiftinterface" \
    ${flags[@]+"${flags[@]}"} "${sources[@]}" ${objects[@]+"${objects[@]}"} \
    -Xlinker -install_name -Xlinker "$install_name" \
    -o "$bundle/$name"
fi
# Clients import the headers as a module of the system.
if [ -n "$system_module" ] && [ "$step" != link ] && [ -f "$bundle/Modules/module.modulemap" ]; then
    sed "s/^framework module $name {/framework module $name$system_module {/" "$bundle/Modules/module.modulemap" > "$bundle/Modules/module.modulemap.system"
    mv "$bundle/Modules/module.modulemap.system" "$bundle/Modules/module.modulemap"
fi
# The linker leaves a library of two platforms unsigned, and an arm64 process loads none that is.
[ -z "$variant" ] || [ "$(uname)" != Darwin ] || codesign --force --sign - "$bundle/$name" >&2
[ "$step" != link ] || [ ! -f "$src/ClientNotes.apinotes" ] || cp "$src/ClientNotes.apinotes" "$bundle/Headers/$name.apinotes"
# Swift programs use its headers, as they use the original's.
[ ! -f "$hides" ] || rm -rf "$bundle/Modules/$name.swiftmodule"
# Those of a framework with an InterfaceOnly file import its Swift from the interface, as the SDK's.
[ ! -f "$src/InterfaceOnly" ] || rm -f "$bundle/Modules/$name.swiftmodule/$triple.swiftmodule"
echo "$bundle"
