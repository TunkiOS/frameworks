#!/bin/bash
# Builds CoreWLAN, a mock platform library and the tests, and runs them on
# this Mac, once with the mock's Wi-Fi extension and once without it. The
# framework is linked by @rpath so that it loads beside the system's own
# CoreWLAN rather than being replaced by it.
#
# Usage: [TKP_INCLUDE=<dir>] Scripts/test-corewlan.sh
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
out=.build/corewlan-tests
tkp=${TKP_INCLUDE:-}
for candidate in ../tunki-platform/include ../../tunki-platform/include; do
    [ -n "$tkp" ] || { [ -f "$candidate/TKP.h" ] && tkp=$candidate; }
done
target=${OVERLAY_TARGET:-arm64-apple-macos15.0}
sdk=$(darwin_sdk macosx)
mkdir -p "$out"

INSTALL_NAME=@rpath/CoreWLAN.framework/Versions/A/CoreWLAN \
    Scripts/build-framework.sh CoreWLAN "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -dynamiclib -Wall -I "$tkp" \
    Frameworks/CoreWLAN/Tests/MockPlatform.c -o "$out/libMockPlatform.dylib"
# Swift finds the framework's module through -F; its headers need no -I.
darwin_swiftc macosx -target "$target" -sdk "$sdk" -swift-version 5 -suppress-warnings -F "$out" -I "$tkp" \
    Frameworks/CoreWLAN/Tests/main.swift -framework CoreWLAN \
    -Xlinker -rpath -Xlinker "@executable_path" -o "$out/corewlan-tests"
DYLD_FRAMEWORK_PATH="$PWD/$out" "$out/corewlan-tests" "$PWD/$out/libMockPlatform.dylib"
MOCK_NO_WIFI=1 DYLD_FRAMEWORK_PATH="$PWD/$out" "$out/corewlan-tests" "$PWD/$out/libMockPlatform.dylib" nowifi
