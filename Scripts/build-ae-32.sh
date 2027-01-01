#!/bin/sh
# Builds the Apple Event Manager as a Linux library, for 32-bit i386 or ppc,
# or for the machine's own x86_64 or aarch64: the Swift sources of
# Frameworks/AE/Sources over AEPrivate, with the functions that take their
# arguments one after another (Sources/Variadic.m, compiled as C) and the
# exported strings (Sources32/Constants.c), into libAE.so.
#
# Usage: Scripts/build-ae-32.sh i386|ppc|x86_64|aarch64 [build directory]
#
# For i386 and ppc the build directory is build-hitoolbox-32-swift.sh's
# (.build/hitoolbox-32-swift/<arch>), whose package build and toolset this
# reuses; the Swift SDK is found as it finds it, and SWIFT_TOOLCHAIN names the
# same toolchain. For x86_64 and aarch64 it is .build/linux-64/<arch>.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: build-ae-32.sh i386|ppc|x86_64|aarch64 [build directory]}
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
    c_target= swift_target= atomic=
else
    out=${2:-$root/.build/hitoolbox-32-swift/$arch}
    sdks=${SWIFT_SDKS_PATH:-$HOME/.swiftpm/swift-sdks}
    sysroot=${SWIFT_SDK_SYSROOT:-$(find "$sdks" -maxdepth 3 -type d -name "sysroot-$arch" | head -1)}
    if [ ! -e "$out/toolset.json" ]; then
        echo "no build in $out: run Scripts/build-hitoolbox-32-swift.sh $arch first" >&2
        exit 1
    fi
    set -- --package-path "$root" --scratch-path "$out/package" --build-system native --swift-sdk "$triple" --toolset "$out/toolset.json"
    [ -n "${SWIFT_SDKS_PATH:-}" ] && set -- "$@" --swift-sdks-path "$SWIFT_SDKS_PATH"
    c_target="-target $triple --sysroot=$sysroot"
    swift_target="-target $triple -sdk $sysroot -resource-dir $sysroot/usr/lib/swift -use-ld=lld"
    atomic=-latomic
fi
swift build "$@" --product AE32
products=$(swift build "$@" --show-bin-path)
swiftc=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}swiftc
clang=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang

# Sources32 comes first, for its <AE/AE.h>: the types Variadic.m needs where
# there is no SDK under the framework's headers.
for source in "$root/Frameworks/AE/Sources/Variadic.m" "$root/Frameworks/AE/Sources32/Constants.c"; do
    name=$(basename "$source")
    # shellcheck disable=SC2086
    "$clang" $c_target -x c -std=gnu11 -O2 -fPIC $flags -I "$root/Frameworks/AE/Sources32" \
        -c "$source" -o "$out/AE32-${name%.*}.o"
done
objects=$(find "$products/AE32.build" "$products/AEPrivate.build" -name '*.o' | sort)
# shellcheck disable=SC2086
"$swiftc" $swift_target \
    -emit-library -module-name AE32 -o "$out/libAE.so" $objects "$out"/AE32-*.o \
    -lFoundation $atomic \
    -Xlinker -soname -Xlinker libAE.so -Xlinker -rpath -Xlinker '$ORIGIN'
echo "$out/libAE.so"
