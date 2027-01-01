#!/bin/sh
# Builds HIServices as a Linux library, for 32-bit i386 or ppc, or for the
# machine's own x86_64 or aarch64, with what
# Frameworks/HIServices/Sources32 has: HIView's shapes, over the ones in
# Graphite, into libHIServices.so.
#
# Usage: Scripts/build-hiservices-32.sh i386|ppc|x86_64|aarch64 [build directory]
#
# For i386 and ppc the build directory is build-hitoolbox-32-swift.sh's
# (.build/hitoolbox-32-swift/<arch>), whose package build and toolset this
# reuses; the Swift SDK is found as it finds it, and SWIFT_TOOLCHAIN names the
# same toolchain. For x86_64 and aarch64 it is build-coregraphics-32.sh's,
# .build/linux-64/<arch>. The library needs its libGraphiteToolbox.so, for QuickDraw's
# regions, and the libCoreGraphics.so of Scripts/build-coregraphics-32.sh.
# For i386 and ppc it also has the Icon Utilities, whose handles and resources
# are those of the libCarbonCore.so of Scripts/build-carboncore-32.sh.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: build-hiservices-32.sh i386|ppc|x86_64|aarch64 [build directory]}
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
    c_target= swift_target= atomic= carboncore=
else
    out=${2:-$root/.build/hitoolbox-32-swift/$arch}
    sdks=${SWIFT_SDKS_PATH:-$HOME/.swiftpm/swift-sdks}
    sysroot=${SWIFT_SDK_SYSROOT:-$(find "$sdks" -maxdepth 3 -type d -name "sysroot-$arch" | head -1)}
    set -- --package-path "$root" --scratch-path "$out/package" --build-system native --swift-sdk "$triple" --toolset "$out/toolset.json"
    [ -n "${SWIFT_SDKS_PATH:-}" ] && set -- "$@" --swift-sdks-path "$SWIFT_SDKS_PATH"
    c_target="-target $triple --sysroot=$sysroot"
    swift_target="-target $triple -sdk $sysroot -resource-dir $sysroot/usr/lib/swift -use-ld=lld"
    atomic=-latomic
    carboncore=-lCarbonCore
    if [ ! -e "$out/libCarbonCore.so" ]; then
        echo "no $out/libCarbonCore.so: run Scripts/build-carboncore-32.sh $arch first" >&2
        exit 1
    fi
fi
if [ ! -e "$out/libCoreGraphics.so" ]; then
    echo "no $out/libCoreGraphics.so: run Scripts/build-coregraphics-32.sh $arch first" >&2
    exit 1
fi
swift build "$@" --product HIServices32
products=$(swift build "$@" --show-bin-path)
swiftc=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}swiftc
clang=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang

for source in "$root"/Frameworks/HIServices/Sources32/*.c; do
    # shellcheck disable=SC2086
    "$clang" $c_target -std=gnu11 -O2 -fPIC $flags \
        -c "$source" -o "$out/HIServices32-$(basename "$source" .c).o"
done
objects=$(find "$products/HIServices32.build" -name '*.o' | sort)
[ -e "$out/libGraphiteToolbox.so" ] || cp "$products/libGraphiteToolbox.so" "$out/"
# shellcheck disable=SC2086
"$swiftc" $swift_target \
    -emit-library -module-name HIServices32 -o "$out/libHIServices.so" $objects "$out"/HIServices32-*.o \
    -L "$out" -lGraphiteToolbox $carboncore -lCoreGraphics -lSilicaCoreGraphicsABI -lFoundation $atomic \
    -Xlinker -soname -Xlinker libHIServices.so -Xlinker -rpath -Xlinker '$ORIGIN'
echo "$out/libHIServices.so"
