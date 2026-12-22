#!/bin/sh
# Compares a 32-bit Linux HIToolbox library's exports with the 32-bit export
# list, read with nm from a 32-bit SDK's HIToolbox stub library on this
# machine (the same names for i386 and ppc; nothing from it is stored in the
# repository). Exports beyond the list must be in ABI/Extras32.txt, with the
# reason. It runs where such a stub is at hand, not in CI.
#
# Usage: HITOOLBOX_32_STUB=<32-bit SDK>/.../HIToolbox.framework/Versions/A/HIToolbox \
#        Scripts/check-hitoolbox-32-abi.sh <libHIToolbox.so> [--with-swift]
#
# Without --with-swift the library is the C target alone
# (Scripts/build-hitoolbox-32.sh), so the functions the Swift sources export
# with @c or @_cdecl are reported apart and not counted as missing.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
library=${1:?usage: check-hitoolbox-32-abi.sh <libHIToolbox.so> [--with-swift]}
with_swift=${2:-}
stub=${HITOOLBOX_32_STUB:?set HITOOLBOX_32_STUB to the HIToolbox stub library of a 32-bit SDK}
abi=$root/Frameworks/HIToolbox/ABI
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

nm=$(command -v llvm-nm || command -v nm)
"$nm" -D --defined-only "$library" | awk 'NF == 3 { print $3 }' | sort -u > "$work/actual"
# The stub's i386 slice, less the static linker's `$ld$` directives, without
# Mach-O's leading underscore.
"$nm" -gU -arch i386 "$stub" | awk 'NF == 3 && $3 ~ /^_/ && $3 !~ /^\$ld\$/ { print substr($3, 2) }' \
    | sort -u > "$work/expected"
sed 's/#.*//' "$abi/Extras32.txt" | awk 'NF { print $1 }' | sort -u > "$work/extras"

# What the Swift sources export, on every platform: files wholly inside
# `#if os(macOS)` or `#if canImport(Darwin)` are built on Apple platforms only.
: > "$work/swift"
if [ "$with_swift" != --with-swift ]; then
    find "$root/Frameworks/HIToolbox/Sources" -name '*.swift' | while read -r file; do
        first=$(grep -v '^[[:space:]]*\(//.*\)\{0,1\}$' "$file" | head -1)
        case $first in '#if os(macOS)'|'#if canImport(Darwin)') continue ;; esac
        sed -n 's/.*@c(\([A-Za-z0-9_]*\)).*/\1/p; s/.*@_cdecl("\([A-Za-z0-9_]*\)").*/\1/p' "$file"
    done | sort -u > "$work/swift"
fi

comm -23 "$work/expected" "$work/actual" > "$work/absent"
comm -12 "$work/absent" "$work/swift" > "$work/swift-absent"
comm -23 "$work/absent" "$work/swift" > "$work/missing"
comm -13 "$work/expected" "$work/actual" | comm -23 - "$work/extras" > "$work/extra"

printf '%s: %d exports, %d expected\n' "$library" "$(wc -l < "$work/actual")" "$(wc -l < "$work/expected")"
printf 'missing %d, extra %d' "$(wc -l < "$work/missing")" "$(wc -l < "$work/extra")"
[ "$with_swift" = --with-swift ] || printf ', from the Swift target (not built here) %d' "$(wc -l < "$work/swift-absent")"
printf '\n'
sed 's/^/missing: /' "$work/missing"
sed 's/^/extra: /' "$work/extra"
[ ! -s "$work/missing" ] && [ ! -s "$work/extra" ]
