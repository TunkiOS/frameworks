#!/bin/sh
# Builds Core Graphics as a Linux library, for 32-bit i386 or ppc, or for the
# machine's own x86_64 or aarch64: SwiftPM
# builds Silica's C library of Core Graphics' functions, which draws in Swift,
# as libSilicaCoreGraphicsABI.so, and Frameworks/CoreGraphics/Sources32, which
# puts Core Foundation's objects behind its references and has Core Graphics'
# strings, is linked into libCoreGraphics.so beside it.
#
# Usage: Scripts/build-coregraphics-32.sh i386|ppc|x86_64|aarch64 [build directory]
#
# For i386 and ppc the build directory is build-hitoolbox-32-swift.sh's
# (.build/hitoolbox-32-swift/<arch>), whose package build and toolset this
# reuses; the Swift SDK is found as it finds it, and SWIFT_TOOLCHAIN names the
# same toolchain. For x86_64 and aarch64 the machine's own Swift builds it, in
# .build/linux-64/<arch>. The library needs libSilicaCoreGraphicsABI.so, so a program
# that loads it finds Core Graphics' functions there, under the same names.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: build-coregraphics-32.sh i386|ppc|x86_64|aarch64 [build directory]}
case $arch in
    i386) triple=i686-unknown-linux-gnu flags="-march=i686 -msse2 -mfpmath=sse -freg-struct-return" ;;
    ppc) triple=powerpc-unknown-linux-gnu flags="-fsigned-char" ;;
    x86_64|aarch64) triple= flags= ;;
    *) echo "unknown architecture $arch: i386, ppc, x86_64 or aarch64" >&2; exit 1 ;;
esac
export FRAMEWORKS_WITHOUT_CORETEXT=1 FRAMEWORKS_WITHOUT_QTKIT=1 FRAMEWORKS_WITHOUT_MOBILEDEVICE=1
export FRAMEWORKS_SHARED_GRAPHITE=1
if [ -z "$triple" ]; then
    # The machine's own processor, of 64 bits: no Swift SDK, and a build
    # directory of its own.
    out=${2:-$root/.build/linux-64/$arch}
    mkdir -p "$out"
    set -- --package-path "$root" --scratch-path "$out/package" --build-system native
    c_target= swift_target= atomic=
else
    out=${2:-$root/.build/hitoolbox-32-swift/$arch}
    sdks=${SWIFT_SDKS_PATH:-$HOME/.swiftpm/swift-sdks}
    sysroot=${SWIFT_SDK_SYSROOT:-$(find "$sdks" -maxdepth 3 -type d -name "sysroot-$arch" | head -1)}
    set -- --package-path "$root" --scratch-path "$out/package" --build-system native --swift-sdk "$triple" --toolset "$out/toolset.json"
    [ -n "${SWIFT_SDKS_PATH:-}" ] && set -- "$@" --swift-sdks-path "$SWIFT_SDKS_PATH"
    c_target="-target $triple --sysroot=$sysroot"
    swift_target="-target $triple -sdk $sysroot -resource-dir $sysroot/usr/lib/swift -use-ld=lld"
    atomic=-latomic
fi
if [ -n "$triple" ] && [ ! -e "$out/toolset.json" ]; then
    echo "no build in $out: run Scripts/build-hitoolbox-32-swift.sh $arch first" >&2
    exit 1
fi
swift build "$@" --product CoreGraphics32
products=$(swift build "$@" --show-bin-path)
swiftc=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}swiftc
clang=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang

for source in "$root"/Frameworks/CoreGraphics/Sources32/*.c; do
    # shellcheck disable=SC2086
    "$clang" $c_target -std=gnu11 -O2 -fPIC $flags \
        -c "$source" -o "$out/CoreGraphics32-$(basename "$source" .c).o"
done
objects=$(find "$products/CoreGraphics32.build" -name '*.o' | sort)
cp "$products/libSilicaCoreGraphicsABI.so" "$out/"
# --no-as-needed keeps Silica's library, where the functions are, whatever
# this one's own code calls.
# shellcheck disable=SC2086
"$swiftc" $swift_target \
    -emit-library -module-name CoreGraphics32 -o "$out/libCoreGraphics.so" $objects "$out"/CoreGraphics32-*.o \
    -L "$out" -Xlinker --no-as-needed -lSilicaCoreGraphicsABI -lFoundation $atomic \
    -Xlinker -soname -Xlinker libCoreGraphics.so -Xlinker -rpath -Xlinker '$ORIGIN'
echo "$out/libCoreGraphics.so"
