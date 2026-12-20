#!/bin/bash
# Prepare the original BitPaint source and determine which C APIs its Carbon
# branch requires beyond the current macOS arm64 SDK's declarations.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
revision=d19d065f6464e1c54fc3a3f23e0ac47c3ba4c654
source_dir=${BITPAINT_SOURCE:-"$PWD/.build/bitpaint-source"}
out="$PWD/.build/bitpaint-probe"
mkdir -p "$out"

if [ ! -d "$source_dir/.git" ]; then
    mkdir -p "$source_dir"
    git -C "$source_dir" init -q
    git -C "$source_dir" remote add origin https://github.com/steventroughtonsmith/BitPaint.git
    git -C "$source_dir" fetch --depth 1 origin "$revision"
    git -C "$source_dir" checkout -q --detach FETCH_HEAD
fi
if [ "$(git -C "$source_dir" rev-parse HEAD)" != "$revision" ]; then
    echo "BitPaint source must be checked out at $revision" >&2
    exit 1
fi

if darwin_clang macosx -target arm64-apple-macos15.0 -DTARGET_API_MAC_CARBON=1 \
    -fpascal-strings -fsyntax-only -ferror-limit=0 "$source_dir/BitPaint.c" \
    > "$out/sdk-diagnostics.log" 2>&1; then
    echo "BitPaint now compiles against the unmodified 64-bit SDK"
    exit 1
fi

sed -n "s/.*call to undeclared function '\([^']*\)'.*/\1/p" \
    "$out/sdk-diagnostics.log" | LC_ALL=C sort -u > "$out/legacy-apis.txt"
diff -u Frameworks/Carbon/Tests/BitPaint/LegacyAPIs.txt "$out/legacy-apis.txt"
printf 'BitPaint requires %s legacy API declarations beyond the 64-bit SDK\n' "$(wc -l < "$out/legacy-apis.txt" | tr -d ' ')"
