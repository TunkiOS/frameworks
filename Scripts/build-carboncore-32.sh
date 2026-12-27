#!/bin/sh
# Builds CarbonCore as a 32-bit Linux library, for i386 or ppc: SwiftPM
# builds CarbonCorePrivate as libCarbonCorePrivate.so over the
# libGraphiteToolbox.so that Scripts/build-hitoolbox-32-swift.sh builds, and
# the CarbonCore target's Swift exports, whose objects are linked with those of
# the C sources in Frameworks/CarbonCore/Sources32, the placeholders among
# them, into libCarbonCore.so beside them.
#
# Usage: Scripts/build-carboncore-32.sh i386|ppc [build directory]
#
# The build directory is build-hitoolbox-32-swift.sh's
# (.build/hitoolbox-32-swift/<arch>), whose package build and toolset this
# reuses, and that script runs this one before it links HIToolbox; the
# Swift SDK is found as it finds it, and SWIFT_TOOLCHAIN names the same
# toolchain.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: build-carboncore-32.sh i386|ppc [build directory]}
case $arch in
    i386) triple=i686-unknown-linux-gnu flags="-march=i686 -msse2 -mfpmath=sse -freg-struct-return" ;;
    ppc) triple=powerpc-unknown-linux-gnu flags="-fsigned-char" ;;
    *) echo "unknown architecture $arch: i386 or ppc" >&2; exit 1 ;;
esac
out=${2:-$root/.build/hitoolbox-32-swift/$arch}
sdks=${SWIFT_SDKS_PATH:-$HOME/.swiftpm/swift-sdks}
sysroot=${SWIFT_SDK_SYSROOT:-$(find "$sdks" -maxdepth 3 -type d -name "sysroot-$arch" | head -1)}
if [ ! -e "$out/libGraphiteToolbox.so" ] || [ ! -e "$out/toolset.json" ]; then
    echo "no build in $out: run Scripts/build-hitoolbox-32-swift.sh $arch first" >&2
    exit 1
fi

export FRAMEWORKS_WITHOUT_CORETEXT=1 FRAMEWORKS_WITHOUT_QTKIT=1 FRAMEWORKS_WITHOUT_MOBILEDEVICE=1
export FRAMEWORKS_SHARED_GRAPHITE=1
set -- --package-path "$root" --scratch-path "$out/package" --build-system native --swift-sdk "$triple" --toolset "$out/toolset.json"
[ -n "${SWIFT_SDKS_PATH:-}" ] && set -- "$@" --swift-sdks-path "$SWIFT_SDKS_PATH"
swift build "$@" --product CarbonCorePrivate
swift build "$@" --target CarbonCore
products=$(swift build "$@" --show-bin-path)
swiftc=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}swiftc
clang=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang

for source in "$root"/Frameworks/CarbonCore/Sources32/*.c; do
    # shellcheck disable=SC2086
    "$clang" -target "$triple" --sysroot="$sysroot" -std=gnu11 -O2 -fPIC $flags \
        -c "$source" -o "$out/CarbonCore32-$(basename "$source" .c).o"
done
objects=$(find "$products/CarbonCore.build" -name '*.o' | sort)
cp "$products/libCarbonCorePrivate.so" "$out/"
# shellcheck disable=SC2086
"$swiftc" -target "$triple" -sdk "$sysroot" -resource-dir "$sysroot/usr/lib/swift" -use-ld=lld \
    -emit-library -module-name CarbonCore -o "$out/libCarbonCore.so" $objects "$out"/CarbonCore32-*.o \
    -L "$out" -lCarbonCorePrivate -lGraphiteToolbox -lFoundation -latomic \
    -Xlinker -soname -Xlinker libCarbonCore.so -Xlinker -rpath -Xlinker '$ORIGIN'

# Every export once: a placeholder that is also a Swift export would not
# link, and one of Graphite's would be hidden by it.
nm=$(command -v llvm-nm || command -v nm)
"$nm" -D --defined-only "$out/libCarbonCore.so" | awk '$2 ~ /^[TW]$/ { print $3 }' | sort > "$out/carboncore-defined.txt"
"$nm" -D --defined-only "$out/libGraphiteToolbox.so" | awk '$2 ~ /^[TW]$/ { print $3 }' | sort > "$out/graphite-defined.txt"
hidden=$(comm -12 "$out/carboncore-defined.txt" "$out/graphite-defined.txt")
if [ -n "$hidden" ]; then
    echo "CarbonCore exports that hide Graphite's functions:" >&2
    echo "$hidden" >&2
    exit 1
fi
echo "$out/libCarbonCore.so"
