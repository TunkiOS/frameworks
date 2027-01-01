#!/bin/sh
# Builds NavigationServices as a Linux library for 32-bit i386 or ppc, with
# what Frameworks/NavigationServices/Sources32 has: Navigation Services'
# calls, into libNavigationServices.so. It needs the build directory's
# libGraphiteToolbox.so, for what the alerts ask, libHIToolbox.so, whose
# standard alert shows them, and libAE.so, for a reply's selection.
#
# Usage: Scripts/build-navigationservices-32.sh i386|ppc [build directory]
#
# The build directory is build-hitoolbox-32-swift.sh's
# (.build/hitoolbox-32-swift/<arch>), whose package build and toolset this
# reuses; the Swift SDK is found as it finds it, and SWIFT_TOOLCHAIN names the
# same toolchain.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: build-navigationservices-32.sh i386|ppc [build directory]}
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
if [ ! -e "$out/toolset.json" ]; then
    echo "no build in $out: run Scripts/build-hitoolbox-32-swift.sh $arch first" >&2
    exit 1
fi
set -- --package-path "$root" --scratch-path "$out/package" --build-system native --swift-sdk "$triple" --toolset "$out/toolset.json"
[ -n "${SWIFT_SDKS_PATH:-}" ] && set -- "$@" --swift-sdks-path "$SWIFT_SDKS_PATH"
if [ ! -e "$out/libHIToolbox.so" ]; then
    echo "no $out/libHIToolbox.so: run Scripts/build-hitoolbox-32-swift.sh $arch first" >&2
    exit 1
fi
swift build "$@" --product NavigationServices32
products=$(swift build "$@" --show-bin-path)
swiftc=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}swiftc
objects=$(find "$products/NavigationServices32.build" -name '*.o' | sort)
# shellcheck disable=SC2086
"$swiftc" -target "$triple" -sdk "$sysroot" -resource-dir "$sysroot/usr/lib/swift" -use-ld=lld \
    -emit-library -module-name NavigationServices32 -o "$out/libNavigationServices.so" $objects \
    -L "$out" -lHIToolbox -lGraphiteToolbox -lAE -lFoundation -latomic \
    -Xlinker -soname -Xlinker libNavigationServices.so -Xlinker -rpath -Xlinker '$ORIGIN'
echo "$out/libNavigationServices.so"
