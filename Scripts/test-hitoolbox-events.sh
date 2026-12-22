#!/bin/bash
# Run public macOS SDK clients against both HIToolbox implementations.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
target=$(uname -m)-apple-macos15.0
sdk=$(darwin_sdk macosx)
out=.build/hitoolbox-events-tests
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/HIToolbox.framework/HIToolbox \
    Scripts/build-implemented-framework.sh HIToolbox "$out" >/dev/null

for fixture in EventABI EventTimerABI TextInputSourcesABI HIObjectABI GeometryABI ThemeMetricsABI ThemeShapesABI ThemeTracksABI ThemeTextABI ThemeDrawingABI EventInputABI; do
    darwin_clang macosx -target "$target" -isysroot "$sdk" -Wno-deprecated-declarations \
        -c "Frameworks/HIToolbox/Tests/$fixture.c" -o "$out/$fixture.o"
    darwin_clang macosx -target "$target" -isysroot "$sdk" "$out/$fixture.o" \
        -framework Carbon -framework CoreServices -framework CoreFoundation -framework CoreGraphics -o "$out/$fixture.sdk"
    "$out/$fixture.sdk" > "$out/$fixture.expected"
    darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" "$out/$fixture.o" \
        -framework HIToolbox -framework ApplicationServices -framework CoreServices -framework CoreFoundation -framework CoreGraphics \
        -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/$fixture"
    "$out/$fixture" > "$out/$fixture.actual"
    diff -u "$out/$fixture.expected" "$out/$fixture.actual"
    cat "$out/$fixture.actual"
done
