#!/bin/sh
# Runs Frameworks/HIToolbox/Tests/Load32.c against the 32-bit Linux
# HIToolbox that Scripts/build-hitoolbox-32.sh built, under qemu-user (qemu-i386
# or qemu-ppc), with the target's C library from its cross package.
# With --swift it runs it against the library with the Swift targets in it,
# from Scripts/build-hitoolbox-32-swift.sh, over the Swift SDK's sysroot: its
# C library, Swift runtime and Core Foundation, and Graphite's library for the
# QD calls the test makes itself, compiled and linked with the
# Clang of SWIFT_TOOLCHAIN (a toolchain's usr directory) when it is set.
# Usage: Scripts/test-hitoolbox-32.sh i386|ppc [--swift] [build directory]
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: test-hitoolbox-32.sh i386|ppc [--swift] [build directory]}
shift
swift=
if [ "${1:-}" = --swift ]; then
    swift=1
    shift
fi
case $arch in
    i386) triple=i686-linux-gnu flags="-march=i686 -msse2 -mfpmath=sse -freg-struct-return" linker=-fuse-ld=lld
          loader=/lib/ld-linux.so.2 qemu=qemu-i386 ;;
    ppc) triple=powerpc-linux-gnu flags="-fsigned-char" linker="-fuse-ld=bfd -B/usr/bin/powerpc-linux-gnu-" loader=/lib/ld.so.1 qemu=qemu-ppc ;;
    *) echo "unknown architecture $arch: i386 or ppc" >&2; exit 1 ;;
esac

if [ -n "$swift" ]; then
    out=${1:-$root/.build/hitoolbox-32-swift/$arch}
    sdks=${SWIFT_SDKS_PATH:-$HOME/.swiftpm/swift-sdks}
    sysroot=${SWIFT_SDK_SYSROOT:-$(find "$sdks" -maxdepth 3 -type d -name "sysroot-$arch" | head -1)}
    swift_triple=$(echo "$triple" | sed 's/-linux-gnu$/-unknown-linux-gnu/')
    libraries=$sysroot/usr/lib/swift/linux
    # shellcheck disable=SC2086
    "${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang" -target "$swift_triple" --sysroot="$sysroot" -fuse-ld=lld -std=gnu11 -fblocks $flags -DHITOOLBOX_SWIFT \
        -Wno-nullability-completeness -I "$root/Frameworks/HIToolbox/include" \
        -I "$root/Frameworks/CoreGraphics/include" -I "$sysroot/usr/lib/swift" \
        "$root/Frameworks/HIToolbox/Tests/Load32.c" -o "$out/Load32" \
        -L "$out" -lHIToolbox -lCarbonCore -lAE -lHIServices -lCoreGraphics -lSilicaCoreGraphicsABI -lGraphiteToolbox -L "$libraries" -lFoundation -lswiftCore \
        -Wl,-rpath,'$ORIGIN' -Wl,-rpath,/usr/lib/swift/linux -Wl,-rpath-link,"$libraries"
    # The SDK's ppc libraries are built for the G4 (-mcpu=7400), with
    # AltiVec, which qemu-ppc's default processor lacks.
    [ "$arch" != ppc ] || export QEMU_CPU="${QEMU_CPU:-7400}"
    LD_BIND_NOW=1 "$qemu" -L "$sysroot" "$out/Load32"
    exit
fi
out=${1:-$root/.build/hitoolbox-32/$arch}
sysroot=${CROSS_SYSROOT:-/usr/$triple}
if [ -z "${CF_INCLUDE:-}" ]; then
    swiftc=$(command -v swiftc || true)
    CF_INCLUDE=${swiftc:+$(dirname "$(dirname "$swiftc")")/lib/swift}
fi
# Core Foundation comes with the 32-bit Swift toolchain. Until then the
# program links a stand-in made from what the library imports beyond the C
# library: each data symbol is zero and each function but one stops the program, so
# the load test still shows that every import resolves.
nm=$(command -v llvm-nm || command -v nm)
"$nm" -D --undefined-only "$out/libHIToolbox.so" | awk '$2 !~ /@/ { print $2 }' | sort -u | awk '
    /^(k|_k|\$)/ { printf "char standIn%d[64] __asm__(\"%s\");\n", NR, $0; next }
    # The exported string constants are made with this one at load time.
    $0 == "CFStringCreateWithCString" { printf "const void *standIn%d(void) __asm__(\"%s\");\nconst void *standIn%d(void) { return 0; }\n", NR, $0, NR; next }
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
