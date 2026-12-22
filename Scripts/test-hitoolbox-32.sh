#!/bin/sh
# Runs Frameworks/HIToolbox/Tests/Load32.c against the 32-bit Linux
# HIToolbox that Scripts/build-hitoolbox-32.sh built, under qemu-user (qemu-i386
# or qemu-ppc), with the target's C library from its cross package.
# Usage: Scripts/test-hitoolbox-32.sh i386|ppc [build directory]
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: test-hitoolbox-32.sh i386|ppc [build directory]}
case $arch in
    i386) triple=i686-linux-gnu flags="-march=i686 -msse2 -mfpmath=sse -freg-struct-return" linker=-fuse-ld=lld
          loader=/lib/ld-linux.so.2 qemu=qemu-i386 ;;
    ppc) triple=powerpc-linux-gnu flags="-fsigned-char" linker="-fuse-ld=bfd -B/usr/bin/powerpc-linux-gnu-" loader=/lib/ld.so.1 qemu=qemu-ppc ;;
    *) echo "unknown architecture $arch: i386 or ppc" >&2; exit 1 ;;
esac
out=${2:-$root/.build/hitoolbox-32/$arch}
sysroot=${CROSS_SYSROOT:-/usr/$triple}
if [ -z "${CF_INCLUDE:-}" ]; then
    swiftc=$(command -v swiftc || true)
    CF_INCLUDE=${swiftc:+$(dirname "$(dirname "$swiftc")")/lib/swift}
fi
# Core Foundation comes with the 32-bit Swift toolchain. Until then the
# program links a stand-in made from what the library imports beyond the C
# library: each data symbol is zero and each function stops the program, so
# the load test still shows that every import resolves.
nm=$(command -v llvm-nm || command -v nm)
"$nm" -D --undefined-only "$out/libHIToolbox.so" | awk '$2 !~ /@/ { print $2 }' | sort -u | awk '
    /^(k|_k|\$)/ { printf "char standIn%d[64] __asm__(\"%s\");\n", NR, $0; next }
    { printf "void standIn%d(void) __asm__(\"%s\");\nvoid standIn%d(void) { __builtin_trap(); }\n", NR, $0, NR }
' > "$out/CoreFoundationStandIn.c"
# shellcheck disable=SC2086
clang -target "$triple" --sysroot="$sysroot" $flags -fPIC -c "$out/CoreFoundationStandIn.c" -o "$out/CoreFoundationStandIn.o"
# shellcheck disable=SC2086
clang -target "$triple" $linker -shared -nostdlib -Wl,-soname,libCoreFoundationStandIn.so \
    -o "$out/libCoreFoundationStandIn.so" "$out/CoreFoundationStandIn.o"
# shellcheck disable=SC2086
clang -target "$triple" --sysroot="$sysroot" -isystem "$sysroot/include" -std=gnu11 -fblocks $flags \
    -Wno-nullability-completeness -I "$root/Frameworks/HIToolbox/include" \
    -I "$root/Frameworks/CoreGraphics/include" -I "$CF_INCLUDE" \
    -c "$root/Frameworks/HIToolbox/Tests/Load32.c" -o "$out/Load32.o"
# The C library's start files, without GCC's: the program needs neither
# constructors of its own nor exceptions.
# shellcheck disable=SC2086
clang -target "$triple" $linker -nostdlib -rdynamic -Wl,--dynamic-linker="$loader" \
    -Wl,-rpath,'$ORIGIN' -o "$out/Load32" "$sysroot/lib/crt1.o" "$sysroot/lib/crti.o" "$out/Load32.o" \
    "$out/libHIToolbox.so" "$out/libCoreFoundationStandIn.so" "$sysroot/lib/libc.so.6" "$sysroot/lib/libc_nonshared.a" "$sysroot/lib/crtn.o"
LD_BIND_NOW=1 "$qemu" -L "$sysroot" "$out/Load32"
