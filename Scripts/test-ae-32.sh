#!/bin/sh
# Runs Frameworks/AE/Tests/Load32.c, and Headers32.c compiled with the
# framework's headers, against the AE that Scripts/build-ae-32.sh built: for i386 and ppc under qemu, over the
# Swift SDK's sysroot, and for x86_64 and aarch64 on the machine itself.
#
# Usage: Scripts/test-ae-32.sh i386|ppc|x86_64|aarch64 [build directory]
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: test-ae-32.sh i386|ppc|x86_64|aarch64 [build directory]}
case $arch in
    i386) triple=i686-unknown-linux-gnu flags="-march=i686 -msse2 -mfpmath=sse -freg-struct-return" qemu=qemu-i386 ;;
    ppc) triple=powerpc-unknown-linux-gnu flags="-fsigned-char" qemu=qemu-ppc ;;
    x86_64|aarch64) triple= ;;
    *) echo "unknown architecture $arch: i386, ppc, x86_64 or aarch64" >&2; exit 1 ;;
esac
if [ -z "$triple" ]; then
    # The machine's own processor: the program runs as it is.
    out=${2:-$root/.build/linux-64/$arch}
    "${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang" -std=gnu11 "$root/Frameworks/AE/Tests/Load32.c" -o "$out/AELoad" -ldl
    LD_LIBRARY_PATH="$out${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$out/AELoad" "$out/libAE.so"
    # The framework's headers, over the toolchain's Core Foundation ones.
    swiftc=$(command -v "${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}swiftc")
    resources=$(dirname "$(dirname "$swiftc")")/lib/swift
    "${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang" -std=gnu11 -fblocks -Wno-nullability-completeness -Wno-four-char-constants \
        -I "$root/Frameworks/AE/include" -I "$resources" "$root/Frameworks/AE/Tests/Headers32.c" -o "$out/AEHeaders" \
        -L "$out" -lAE -Wl,-rpath-link,"$resources/linux"
    LD_LIBRARY_PATH="$out:$resources/linux${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$out/AEHeaders"
    exit
fi
out=${2:-$root/.build/hitoolbox-32-swift/$arch}
sdks=${SWIFT_SDKS_PATH:-$HOME/.swiftpm/swift-sdks}
sysroot=${SWIFT_SDK_SYSROOT:-$(find "$sdks" -maxdepth 3 -type d -name "sysroot-$arch" | head -1)}
# shellcheck disable=SC2086
"${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang" -target "$triple" --sysroot="$sysroot" -fuse-ld=lld -std=gnu11 $flags \
    "$root/Frameworks/AE/Tests/Load32.c" -o "$out/AELoad32" -ldl \
    -Wl,-rpath,/usr/lib/swift/linux
# The SDK's ppc libraries are built for the G4 (-mcpu=7400), with AltiVec.
[ "$arch" != ppc ] || export QEMU_CPU="${QEMU_CPU:-7400}"
LD_LIBRARY_PATH="$out" "$qemu" -L "$sysroot" "$out/AELoad32" "$out/libAE.so"
# The framework's headers, over the Swift SDK's Core Foundation ones.
# shellcheck disable=SC2086
"${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang" -target "$triple" --sysroot="$sysroot" -fuse-ld=lld -std=gnu11 -fblocks $flags \
    -Wno-nullability-completeness -Wno-four-char-constants -I "$root/Frameworks/AE/include" -I "$sysroot/usr/lib/swift" \
    "$root/Frameworks/AE/Tests/Headers32.c" -o "$out/AEHeaders32" \
    -L "$out" -lAE -Wl,-rpath,'$ORIGIN' -Wl,-rpath,/usr/lib/swift/linux -Wl,-rpath-link,"$sysroot/usr/lib/swift/linux"
LD_LIBRARY_PATH="$out" "$qemu" -L "$sysroot" "$out/AEHeaders32"
