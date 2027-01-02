#!/bin/sh
# Builds PrintCore as a Linux library for 32-bit i386 or ppc: the Swift
# sources of Frameworks/PrintCore/Sources over PrintCorePrivate, into
# libPrintCore.so. It links Foundation, and CarbonCore for the Memory
# Manager's handles.
#
# Usage: Scripts/build-printcore-32.sh i386|ppc [build directory]
#
# The build directory is build-hitoolbox-32-swift.sh's
# (.build/hitoolbox-32-swift/<arch>), whose package build and toolset this
# reuses; the Swift SDK is found as it finds it, and SWIFT_TOOLCHAIN names the
# same toolchain.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: build-printcore-32.sh i386|ppc [build directory]}
case $arch in
    i386) triple=i686-unknown-linux-gnu ;;
    ppc) triple=powerpc-unknown-linux-gnu ;;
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
swift build "$@" --product PrintCore32
products=$(swift build "$@" --show-bin-path)
swiftc=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}swiftc
objects=$(find "$products/PrintCore32.build" "$products/PrintCorePrivate.build" -name '*.o' | sort)
# shellcheck disable=SC2086
"$swiftc" -target "$triple" -sdk "$sysroot" -resource-dir "$sysroot/usr/lib/swift" -use-ld=lld \
    -emit-library -module-name PrintCore32 -o "$out/libPrintCore.so" $objects \
    -L "$out" -lCarbonCore -lFoundation -latomic \
    -Xlinker -soname -Xlinker libPrintCore.so -Xlinker -rpath -Xlinker '$ORIGIN'
echo "$out/libPrintCore.so"
