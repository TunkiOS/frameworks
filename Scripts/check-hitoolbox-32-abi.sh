#!/bin/sh
# Compares a 32-bit Linux HIToolbox library's exports with the 32-bit export
# list, read with nm from a 32-bit SDK's HIToolbox stub library on this
# machine (the same names for i386 and ppc; nothing from it is stored in the
# repository). Exports beyond the list must be in ABI/Extras32.txt, with the
# reason. It runs where such a stub is at hand, not in CI.
#
# Usage: HITOOLBOX_32_STUB=<32-bit SDK>/.../HIToolbox.framework/Versions/A/HIToolbox \
#        Scripts/check-hitoolbox-32-abi.sh <libHIToolbox.so>
#
# The library is the one Scripts/build-hitoolbox-32-swift.sh builds, whose
# functions, placeholders included, are all Swift.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
library=${1:?usage: check-hitoolbox-32-abi.sh <libHIToolbox.so>}
stub=${HITOOLBOX_32_STUB:?set HITOOLBOX_32_STUB to the HIToolbox stub library of a 32-bit SDK}
abi=$root/Frameworks/HIToolbox/ABI
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

nm=$(command -v llvm-nm || command -v nm)
# The C symbols: Swift's own (mangled `$s` names and the runtime's `swift`
# hooks) are the Swift module's, not the C interface's.
"$nm" -D --defined-only "$library" | awk 'NF == 3 && $3 !~ /^\$s/ && $3 !~ /^_*swift/ { print $3 }' \
    | sort -u > "$work/actual"
# The stub's i386 slice, less the static linker's `$ld$` directives, without
# Mach-O's leading underscore.
"$nm" -gU -arch i386 "$stub" | awk 'NF == 3 && $3 ~ /^_/ && $3 !~ /^\$ld\$/ { print substr($3, 2) }' \
    | sort -u > "$work/expected"
sed 's/#.*//' "$abi/Extras32.txt" | awk 'NF { print $1 }' | sort -u > "$work/extras"

comm -23 "$work/expected" "$work/actual" > "$work/missing"
comm -13 "$work/expected" "$work/actual" | comm -23 - "$work/extras" > "$work/extra"

printf '%s: %d exports, %d expected\n' "$library" "$(wc -l < "$work/actual")" "$(wc -l < "$work/expected")"
printf 'missing %d, extra %d\n' "$(wc -l < "$work/missing")" "$(wc -l < "$work/extra")"
sed 's/^/missing: /' "$work/missing"
sed 's/^/extra: /' "$work/extra"
[ ! -s "$work/missing" ] && [ ! -s "$work/extra" ]
