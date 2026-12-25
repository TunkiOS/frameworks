#!/bin/bash
# Lists the Swift symbols a reference overlay exports that one built here
# doesn't, demangled: what programs built against the reference can call
# that this overlay would leave unresolved. Run on a Mac with Xcode.
#
# Usage: Scripts/check-overlay.sh <dylib> <reference>...
#   A reference is a dylib (Xcode's Swift 5.0 overlay) or an SDK's .tbd
#   stub (what the current OS exports); the missing symbols are those of
#   any of them.
#   CHECK_ARCH: the dylibs' slice to compare (default x86_64)
#   CHECK_MANGLED=1 prints the mangled names beside the demangled ones.
#
# Example, for os:
#   Scripts/check-overlay.sh .build/swift-runtime/libswiftos.dylib \
#     "$(xcode-select -p)/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift-5.0/macosx/libswiftos.dylib" \
#     "$(xcrun --sdk macosx --show-sdk-path)/usr/lib/swift/libswiftos.tbd"
set -eu
. "$(dirname "$0")/darwin-toolchain.sh"
[ $# -ge 2 ] || { echo "usage: $0 <dylib> <reference>..." >&2; exit 1; }
overlay=$1
shift
arch=${CHECK_ARCH:-x86_64}
symbols() {
    case $1 in
    *.tbd) grep -o "'_\$s[^']*'" "$1" | tr -d "'" ;;
    *) darwin_nm "$arch" -gU "$1" | awk '$3 ~ /^_\$s/ { print $3 }' ;;
    esac
}
# A stub that only re-exports a framework names no symbols of its own, and a
# dylib without the slice asked for lists none: neither can be compared.
for library in "$overlay" "$@"; do
    [ -n "$(symbols "$library" || true)" ] || {
        echo "$library lists no Swift symbols for $arch: name the library that exports them (CHECK_ARCH picks the slice)" >&2
        exit 1
    }
done
missing=$(comm -23 <(for reference in "$@"; do symbols "$reference"; done | sort -u) <(symbols "$overlay" | sort -u))
if [ -z "$missing" ]; then
    echo "$(basename "$overlay"): nothing missing" >&2
    exit 0
fi
if [ "${CHECK_MANGLED:-0}" = 1 ]; then
    echo "$missing" | darwin_demangle
else
    echo "$missing" | darwin_demangle --simplified --compact
fi
echo "$(basename "$overlay"): $(echo "$missing" | wc -l | tr -d ' ') missing" >&2
exit 1
