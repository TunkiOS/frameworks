#!/bin/sh
# Builds QD as a 32-bit Linux library, for i386 or ppc: Graphite's QuickDraw,
# in the libGraphiteToolbox.so that Scripts/build-hitoolbox-32-swift.sh
# builds, the functions of the other *32.c files in Frameworks/QD/Sources, and
# the placeholders of Placeholders32.c there for the rest, into libQD.so beside
# it.
#
# Usage: Scripts/build-qd-32.sh i386|ppc [build directory]
#
# The build directory is build-hitoolbox-32-swift.sh's
# (.build/hitoolbox-32-swift/<arch>); the Swift SDK is found as it finds it,
# and SWIFT_TOOLCHAIN names the same toolchain. The library needs
# libGraphiteToolbox.so, so a program that loads it finds QuickDraw's
# functions there, under the same names, and the same script's
# libCarbonCore.so, for the Memory Manager's handles and the File Manager, and
# its libCoreGraphics.so (Scripts/build-coregraphics-32.sh), for the contexts
# that draw in ports and the pictures drawn in contexts.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
arch=${1:?usage: build-qd-32.sh i386|ppc [build directory]}
case $arch in
    i386) triple=i686-unknown-linux-gnu flags="-march=i686 -msse2 -mfpmath=sse -freg-struct-return" ;;
    ppc) triple=powerpc-unknown-linux-gnu flags="-fsigned-char" ;;
    *) echo "unknown architecture $arch: i386 or ppc" >&2; exit 1 ;;
esac
out=${2:-$root/.build/hitoolbox-32-swift/$arch}
sdks=${SWIFT_SDKS_PATH:-$HOME/.swiftpm/swift-sdks}
sysroot=${SWIFT_SDK_SYSROOT:-$(find "$sdks" -maxdepth 3 -type d -name "sysroot-$arch" | head -1)}
if [ ! -e "$out/libGraphiteToolbox.so" ]; then
    echo "no $out/libGraphiteToolbox.so: run Scripts/build-hitoolbox-32-swift.sh $arch first" >&2
    exit 1
fi
clang=${SWIFT_TOOLCHAIN:+$SWIFT_TOOLCHAIN/bin/}clang

objects=
for source in "$root"/Frameworks/QD/Sources/*32.c; do
    object=$out/QD$(basename "$source" .c).o
    # shellcheck disable=SC2086
    "$clang" -target "$triple" --sysroot="$sysroot" -std=gnu11 -O2 -fPIC $flags \
        -c "$source" -o "$object"
    objects="$objects $object"
done
# --no-as-needed keeps both libraries whatever QD's own code calls: Graphite's
# is where most of its functions are.
# shellcheck disable=SC2086
"$clang" -target "$triple" --sysroot="$sysroot" -fuse-ld=lld -shared -o "$out/libQD.so" $objects \
    -Wl,-soname,libQD.so -Wl,--no-as-needed -L "$out" -lGraphiteToolbox -lCarbonCore -lCoreGraphics \
    -L "$sysroot/usr/lib/swift/linux" -lFoundation -lm -Wl,-rpath,'$ORIGIN' -Wl,-rpath,/usr/lib/swift/linux

# A placeholder of a function Graphite implements would hide it: regenerate
# the placeholders (Scripts/qd-placeholders.py) after raising Graphite.
nm=$(command -v llvm-nm || command -v nm)
"$nm" -D --defined-only "$out/libQD.so" | awk '$2 ~ /^[TW]$/ { print $3 }' | sort > "$out/qd-defined.txt"
"$nm" -D --defined-only "$out/libGraphiteToolbox.so" | awk '$2 ~ /^[TW]$/ { print $3 }' | sort > "$out/graphite-defined.txt"
hidden=$(comm -12 "$out/qd-defined.txt" "$out/graphite-defined.txt")
if [ -n "$hidden" ]; then
    echo "placeholders that hide Graphite's functions:" >&2
    echo "$hidden" >&2
    exit 1
fi
echo "$out/libQD.so"
