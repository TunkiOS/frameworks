#!/bin/sh
# Builds HIToolbox's C interface as a 32-bit Linux library, for i386 or ppc:
# the headers, Sources' C files (the placeholders and exported data) and the
# layout checks, into .build/hitoolbox-32/<arch>/libHIToolbox.so.
#
# Usage: Scripts/build-hitoolbox-32.sh i386|ppc [output directory]
#
# It runs on Linux with clang and lld, as the swift:6.4 image has them, and
# the target's C library from Debian's or Ubuntu's cross packages
# (libc6-dev-i386-cross, libc6-dev-powerpc-cross), under /usr/<triple>, or
# CROSS_SYSROOT. ppc links with binutils' ld (binutils-powerpc-linux-gnu):
# lld's 32-bit PowerPC output does not run. Core Foundation's headers are the Swift toolchain's
# (lib/swift/CoreFoundation beside swiftc), or CF_INCLUDE.
#
# The library presents Darwin's 32-bit calling convention where Linux's
# differs and a compiler flag can close the gap: on i386, structures of up to
# 8 bytes come back in registers (-freg-struct-return); on ppc, char is
# signed. What no flag covers is in Frameworks/HIToolbox/README.md.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: build-hitoolbox-32.sh i386|ppc [output directory]}
case $arch in
    i386) triple=i686-linux-gnu flags="-march=i686 -msse2 -mfpmath=sse -freg-struct-return" linker=-fuse-ld=lld ;;
    ppc) triple=powerpc-linux-gnu flags="-fsigned-char" linker="-fuse-ld=bfd -B/usr/bin/powerpc-linux-gnu-" ;;
    *) echo "unknown architecture $arch: i386 or ppc" >&2; exit 1 ;;
esac
out=${2:-$root/.build/hitoolbox-32/$arch}
sysroot=${CROSS_SYSROOT:-/usr/$triple}
if [ -z "${CF_INCLUDE:-}" ]; then
    swiftc=$(command -v swiftc || true)
    CF_INCLUDE=${swiftc:+$(dirname "$(dirname "$swiftc")")/lib/swift}
fi
if [ ! -e "${CF_INCLUDE:-}/CoreFoundation/CoreFoundation.h" ]; then
    echo "no Core Foundation headers: set CF_INCLUDE to the directory holding CoreFoundation/" >&2
    exit 1
fi
if [ ! -e "$sysroot/include/stdio.h" ]; then
    echo "no $triple C library at $sysroot: install its cross package or set CROSS_SYSROOT" >&2
    exit 1
fi
framework=$root/Frameworks/HIToolbox
mkdir -p "$out/objects"
cflags="-target $triple --sysroot=$sysroot -isystem $sysroot/include -std=gnu11 -fblocks -O2 -fPIC $flags
    -Werror=implicit-function-declaration -Wno-deprecated-declarations -Wno-nullability-completeness
    -I $framework/include -I $root/Frameworks/CoreGraphics/include -I $CF_INCLUDE"

# The records of the 32-bit declarations have the 32-bit SDK's sizes.
# shellcheck disable=SC2086
clang $cflags -fsyntax-only "$framework/Tests/Layout32.c"

objects=
for source in "$framework"/Sources/*.c; do
    object=$out/objects/$(basename "$source" .c).o
    # shellcheck disable=SC2086
    clang $cflags -c "$source" -o "$object"
    objects="$objects $object"
done
# Core Foundation is not linked: its 32-bit library comes with the 32-bit
# Swift toolchain. Everything else is the C library's.
# shellcheck disable=SC2086
clang -target "$triple" $linker -shared -nostdlib \
    -Wl,-soname,libHIToolbox.so -o "$out/libHIToolbox.so" $objects "$sysroot/lib/libc.so.6"
echo "$out/libHIToolbox.so"
