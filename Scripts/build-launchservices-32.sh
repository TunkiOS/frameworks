#!/bin/sh
# Builds LaunchServices as a Linux library for 32-bit i386 or ppc, with what
# Frameworks/LaunchServices/Sources32 has: where a file name's extension
# starts, an OSType's string, what an item is shown as, and the searches for an
# application, for a machine with no database of them, opening items, and
# uniform type identifiers, into
# libLaunchServices.so. It links libGraphiteToolbox.so, which has the rules,
# and libCarbonCore.so, which has the path of an FSRef.
#
# Usage: Scripts/build-launchservices-32.sh i386|ppc [build directory]
#
# The build directory is build-hitoolbox-32-swift.sh's
# (.build/hitoolbox-32-swift/<arch>), whose package build and toolset this
# reuses; the Swift SDK is found as it finds it, and SWIFT_TOOLCHAIN names the
# same toolchain.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: build-launchservices-32.sh i386|ppc [build directory]}
case $arch in
    i386) triple=i686-unknown-linux-gnu flags="-march=i686 -msse2 -mfpmath=sse -freg-struct-return" ;;
    ppc) triple=powerpc-unknown-linux-gnu flags="-fsigned-char" ;;
    *) echo "unknown architecture $arch: i386 or ppc" >&2; exit 1 ;;
esac
export FRAMEWORKS_WITHOUT_CORETEXT=1 FRAMEWORKS_WITHOUT_QTKIT=1 FRAMEWORKS_WITHOUT_MOBILEDEVICE=1
export FRAMEWORKS_SHARED_GRAPHITE=1
out=${2:-$root/.build/hitoolbox-32-swift/$arch}
sdks=${SWIFT_SDKS_PATH:-$HOME/.swiftpm/swift-sdks}
sysroot=${SWIFT_SDK_SYSROOT:-$(find "$sdks" -maxdepth 3 -type d -name "sysroot-$arch" | head -1)}
if [ ! -e "$out/libCarbonCore.so" ]; then
    echo "no $out/libCarbonCore.so: run Scripts/build-carboncore-32.sh $arch first" >&2
    exit 1
fi
if [ ! -e "$out/toolset.json" ]; then
    echo "no build in $out: run Scripts/build-hitoolbox-32-swift.sh $arch first" >&2
    exit 1
fi
set -- --package-path "$root" --scratch-path "$out/package" --build-system native --swift-sdk "$triple" --toolset "$out/toolset.json"
[ -n "${SWIFT_SDKS_PATH:-}" ] && set -- "$@" --swift-sdks-path "$SWIFT_SDKS_PATH"
swift build "$@" --product LaunchServices32
products=$(swift build "$@" --show-bin-path)
swiftc=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}swiftc
clang=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang
# The strings the library exports, which are C.
for source in "$root"/Frameworks/LaunchServices/Sources32/*.c; do
    # shellcheck disable=SC2086
    "$clang" -target "$triple" --sysroot="$sysroot" -std=gnu11 -O2 -fPIC $flags \
        -c "$source" -o "$out/LaunchServices32-$(basename "$source" .c).o"
done
objects=$(find "$products/LaunchServices32.build" -name '*.o' | sort)
# shellcheck disable=SC2086
"$swiftc" -target "$triple" -sdk "$sysroot" -resource-dir "$sysroot/usr/lib/swift" -use-ld=lld \
    -emit-library -module-name LaunchServices32 -o "$out/libLaunchServices.so" $objects "$out"/LaunchServices32-*.o \
    -L "$out" -lGraphiteToolbox -lCarbonCore -lFoundation -latomic \
    -Xlinker -soname -Xlinker libLaunchServices.so -Xlinker -rpath -Xlinker '$ORIGIN'
echo "$out/libLaunchServices.so"
