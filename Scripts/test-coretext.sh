#!/bin/bash
# Compiles Frameworks/CoreText/Tests against the SDK's Core Text and against
# this repository's, and runs both: what the tests expect of ours is true of
# the system's. The two are compiled at once, to take less time. The second is
# also run with the system's, to test the functions in our headers on it.
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/coretext-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/CoreText.framework/CoreText \
    Scripts/build-implemented-framework.sh CoreText "$out" >/dev/null
Scripts/check-swiftuicore-symbols.sh CoreText "$out/CoreText.framework/CoreText"
# Programs of before must not be run in place of ones that don't compile.
rm -f "$out/CoreTextSDKTests" "$out/CoreTextTests"
# The engine's module is over the machine's font libraries.
flags=()
for flag in $(pkg-config --cflags fontconfig freetype2 harfbuzz); do flags+=(-Xcc "$flag"); done
darwin_swiftc macosx -target "$target" -sdk "$sdk" -swift-version 5 \
    Frameworks/CoreText/Tests/*.swift -o "$out/CoreTextSDKTests" &
system=$!
darwin_swiftc macosx -target "$target" -sdk "$sdk" -swift-version 5 -F "$out" -I "$out/.package-modules" "${flags[@]}" \
    Frameworks/CoreText/Tests/*.swift -framework CoreText -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/CoreTextTests"
wait "$system"
# Both are to be linked to what they are named for.
otool -L "$out/CoreTextTests" | grep -q "@rpath/CoreText.framework/" || { echo "the tests aren't linked to this repository's Core Text" >&2; exit 1; }
"$out/CoreTextSDKTests"
"$out/CoreTextTests"
# Once more with the system's Core Text in place of ours, which leaves only the inline functions of our headers, the
# initializers of CTFont, to be ours: they are compiled into the program.
rm -f "$out/libraries"
DYLD_FRAMEWORK_PATH=/System/Library/Frameworks DYLD_PRINT_LIBRARIES=1 DYLD_PRINT_TO_FILE="$PWD/$out/libraries" "$out/CoreTextTests"
grep -q " /System/Library/Frameworks/CoreText.framework/" "$out/libraries" || { echo "the tests didn't run with the system's Core Text" >&2; exit 1; }
