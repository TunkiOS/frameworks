#!/bin/sh
# Runs Frameworks/CarbonCore/Tests/Load32.c against the 32-bit CarbonCore
# that Scripts/build-carboncore-32.sh built, under qemu, over the Swift SDK's
# sysroot.
#
# Usage: Scripts/test-carboncore-32.sh i386|ppc [build directory]
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: test-carboncore-32.sh i386|ppc [build directory]}
case $arch in
    i386) triple=i686-unknown-linux-gnu flags="-march=i686 -msse2 -mfpmath=sse -freg-struct-return" qemu=qemu-i386 ;;
    ppc) triple=powerpc-unknown-linux-gnu flags="-fsigned-char" qemu=qemu-ppc ;;
    *) echo "unknown architecture $arch: i386 or ppc" >&2; exit 1 ;;
esac
out=${2:-$root/.build/hitoolbox-32-swift/$arch}
sdks=${SWIFT_SDKS_PATH:-$HOME/.swiftpm/swift-sdks}
sysroot=${SWIFT_SDK_SYSROOT:-$(find "$sdks" -maxdepth 3 -type d -name "sysroot-$arch" | head -1)}
# The program's own functions are exported, for the components it registers from a file.
# shellcheck disable=SC2086
"${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang" -target "$triple" --sysroot="$sysroot" -fuse-ld=lld -std=gnu11 $flags \
    "$root/Frameworks/CarbonCore/Tests/Load32.c" -o "$out/CarbonCoreLoad32" -ldl -rdynamic \
    -Wl,-rpath,/usr/lib/swift/linux
# The SDK's ppc libraries are built for the G4 (-mcpu=7400), with AltiVec.
[ "$arch" != ppc ] || export QEMU_CPU="${QEMU_CPU:-7400}"
LD_LIBRARY_PATH="$out" "$qemu" -L "$sysroot" "$out/CarbonCoreLoad32" "$out/libCarbonCore.so"
