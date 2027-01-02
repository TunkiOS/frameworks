#!/bin/sh
# Builds HIToolbox with its Swift targets as a 32-bit Linux library, for i386
# or ppc, with a prebuilt Swift SDK for the target: SwiftPM builds
# Graphite's Toolbox as libGraphiteToolbox.so, HIToolboxPrivate over it as
# libHIToolboxPrivate.so, and the HIToolbox targets (the C sources and the
# Swift sources that export the C functions), whose objects are then linked
# into .build/hitoolbox-32-swift/<arch>/libHIToolbox.so, which needs the
# libCarbonCore.so, libCoreGraphics.so and libHIServices.so that the scripts
# of theirs build beside it first. Scripts/build-qd-32.sh
# builds the 32-bit QD over the same libGraphiteToolbox.so.
#
# Usage: Scripts/build-hitoolbox-32-swift.sh i386|ppc [output directory]
#
# The Swift SDK is an artifact bundle with the triple i686-unknown-linux-gnu
# or powerpc-unknown-linux-gnu, in SWIFT_SDKS_PATH (a directory of bundles,
# passed to SwiftPM as --swift-sdks-path) or installed with `swift sdk
# install`. Its sysroot is SWIFT_SDK_SYSROOT, by default the bundle's
# sysroot-<arch> directory. The host's Swift must be the version the SDK was
# built with. SWIFT_TOOLCHAIN, a toolchain's usr directory, replaces the
# host's compilers and linker with its own (ppc needs one whose Clang and lld
# know 32-bit PowerPC's Swift calling convention and relocations).
#
# The C flags are those of Scripts/build-hitoolbox-32.sh, given to the C
# targets and to the Swift compiler's Clang alike, so that Swift's C
# functions use the same convention as the C ones: on i386 structures of up
# to 8 bytes come back in registers, on ppc char is signed.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: build-hitoolbox-32-swift.sh i386|ppc [output directory]}
case $arch in
    i386) triple=i686-unknown-linux-gnu flags="-march=i686 -msse2 -mfpmath=sse -freg-struct-return" ;;
    ppc) triple=powerpc-unknown-linux-gnu flags="-fsigned-char" ;;
    *) echo "unknown architecture $arch: i386 or ppc" >&2; exit 1 ;;
esac
out=${2:-$root/.build/hitoolbox-32-swift/$arch}
sdks=${SWIFT_SDKS_PATH:-$HOME/.swiftpm/swift-sdks}
sysroot=${SWIFT_SDK_SYSROOT:-$(find "$sdks" -maxdepth 3 -type d -name "sysroot-$arch" | head -1)}
if [ ! -d "$sysroot/usr/lib/swift/linux" ]; then
    echo "no Swift SDK sysroot for $arch: set SWIFT_SDKS_PATH or SWIFT_SDK_SYSROOT" >&2
    exit 1
fi

# Swift packages the 32-bit HIToolbox does not use, and that would need the
# target's media, text or device libraries, are left out of the package.
export FRAMEWORKS_WITHOUT_CORETEXT=1 FRAMEWORKS_WITHOUT_QTKIT=1 FRAMEWORKS_WITHOUT_MOBILEDEVICE=1
# Graphite as one shared library, which the 32-bit QD shares.
export FRAMEWORKS_SHARED_GRAPHITE=1
mkdir -p "$out"
# SwiftPM's own build system, whose layout of objects the link below reads.
set -- --package-path "$root" --scratch-path "$out/package" --build-system native --swift-sdk "$triple"
# The flags go in a toolset, which applies to the target only: tools the
# package builds for the host (plugins) keep the host's flags.
swiftc=swiftc
root_path=
if [ -n "${SWIFT_TOOLCHAIN:-}" ]; then
    swiftc=$SWIFT_TOOLCHAIN/bin/swiftc
    root_path="\"rootPath\": \"$SWIFT_TOOLCHAIN/bin\","
fi
c_options= swift_options=
for flag in $flags; do
    c_options="$c_options${c_options:+, }\"$flag\""
    swift_options="$swift_options${swift_options:+, }\"-Xcc\", \"$flag\""
done
cat > "$out/toolset.json" <<TOOLSET
{
  "schemaVersion": "1.0", $root_path
  "cCompiler": { "extraCLIOptions": [$c_options] },
  "swiftCompiler": { "extraCLIOptions": [$swift_options] }
}
TOOLSET
set -- "$@" --toolset "$out/toolset.json"
[ -n "${SWIFT_SDKS_PATH:-}" ] && set -- "$@" --swift-sdks-path "$SWIFT_SDKS_PATH"
swift build "$@" --product HIToolboxPrivate
swift build "$@" --target HIToolbox
products=$(swift build "$@" --show-bin-path)

# The HIToolbox targets' objects, C and Swift, make the library; Graphite
# comes from libGraphiteToolbox.so and HIToolboxPrivate from
# libHIToolboxPrivate.so.
objects=$(find "$products/HIToolboxHeaders.build" "$products/HIToolbox.build" -name '*.o' | sort)
cp "$products/libGraphiteToolbox.so" "$products/libHIToolboxPrivate.so" "$out/"
# CarbonCore, whose Resource Manager the Window Manager reads windows'
# resources through, over the same Graphite library.
"$root/Scripts/build-carboncore-32.sh" "$arch" "$out"
# HIServices, whose shapes views and windows give and take, over Core Graphics.
"$root/Scripts/build-coregraphics-32.sh" "$arch" "$out"
"$root/Scripts/build-hiservices-32.sh" "$arch" "$out"
# The Apple Event Manager, whose descriptors a drag keeps for where it landed.
"$root/Scripts/build-ae-32.sh" "$arch" "$out"
# OSServices' Power Manager, which HIToolbox doesn't link: a program's own calls find it.
"$root/Scripts/build-osservices-32.sh" "$arch" "$out"
# CarbonSound's Sound Manager, over the same Graphite library and CarbonCore's handles.
"$root/Scripts/build-carbonsound-32.sh" "$arch" "$out"
# CommonPanels' color picker and Fonts panel calls, which link nothing of ours.
"$root/Scripts/build-commonpanels-32.sh" "$arch" "$out"
# SpeechRecognition's calls, which all fail and link nothing of ours.
"$root/Scripts/build-speechrecognition-32.sh" "$arch" "$out"
# OpenScripting's calls, which all fail and link nothing of ours.
"$root/Scripts/build-openscripting-32.sh" "$arch" "$out"
# Apple Help's calls, with no Help Viewer, which link nothing of ours.
"$root/Scripts/build-help-32.sh" "$arch" "$out"
# Ink Services' calls, with no recognizer, which link nothing of ours.
"$root/Scripts/build-ink-32.sh" "$arch" "$out"
# The HTML Rendering Library's calls, with no renderer, which link nothing of ours.
"$root/Scripts/build-htmlrendering-32.sh" "$arch" "$out"
# Image Capture's calls, with no service, which link nothing of ours.
"$root/Scripts/build-imagecapture-32.sh" "$arch" "$out"
# SecurityHI's URL Access and keychain calls, with neither manager, which link nothing of ours.
"$root/Scripts/build-securityhi-32.sh" "$arch" "$out"
# LaunchServices' file name extensions and searches for an application, with no database of them.
"$root/Scripts/build-launchservices-32.sh" "$arch" "$out"
# PrintCore's sessions, page formats and print settings, over PrintCorePrivate.
"$root/Scripts/build-printcore-32.sh" "$arch" "$out"
# Print's dialogs and print loop, over PrintCore's sessions.
"$root/Scripts/build-print-32.sh" "$arch" "$out"
# shellcheck disable=SC2086
"$swiftc" -target "$triple" -sdk "$sysroot" -resource-dir "$sysroot/usr/lib/swift" -use-ld=lld \
    -emit-library -module-name HIToolbox -o "$out/libHIToolbox.so" $objects \
    -L "$out" -lHIToolboxPrivate -lCarbonCore -lAE -lHIServices -lCoreGraphics -lGraphiteToolbox -lFoundation -latomic \
    -Xlinker -soname -Xlinker libHIToolbox.so -Xlinker -rpath -Xlinker '$ORIGIN'
# Navigation Services, whose alerts and file dialogs are HIToolbox's, so it is built after it.
"$root/Scripts/build-navigationservices-32.sh" "$arch" "$out"
echo "$out/libHIToolbox.so"
