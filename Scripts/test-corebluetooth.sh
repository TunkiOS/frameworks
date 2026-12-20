#!/bin/bash
# Builds CoreBluetooth, a mock platform library and the tests, and runs them
# on this Mac. The framework is linked by @rpath so that it loads beside the
# system's own CoreBluetooth rather than being replaced by it.
#
# Usage: [TKP_INCLUDE=<dir>] Scripts/test-corebluetooth.sh
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
out=.build/corebluetooth-tests
tkp=${TKP_INCLUDE:-}
for candidate in ../tunki-platform/include ../../tunki-platform/include; do
    [ -n "$tkp" ] || { [ -f "$candidate/TKP.h" ] && tkp=$candidate; }
done
target=${OVERLAY_TARGET:-arm64-apple-macos15.0}
sdk=$(darwin_sdk macosx)
mkdir -p "$out"

INSTALL_NAME=@rpath/CoreBluetooth.framework/Versions/A/CoreBluetooth \
    Scripts/build-framework.sh CoreBluetooth "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -dynamiclib -Wall -I "$tkp" \
    Frameworks/CoreBluetooth/Tests/MockPlatform.c -o "$out/libMockPlatform.dylib"
# Swift finds the framework's module through -F; its headers need no -I.
darwin_swiftc macosx -target "$target" -sdk "$sdk" -swift-version 5 -F "$out" -I "$tkp" -I "$out/.package-modules" \
    Frameworks/CoreBluetooth/Tests/main.swift -framework CoreBluetooth \
    -Xlinker -rpath -Xlinker "@executable_path" -o "$out/corebluetooth-tests"
cp -R "$out/CoreBluetooth.framework" "$out/Frameworks-link" 2>/dev/null || true
rm -rf "$out/Frameworks-link"
DYLD_FRAMEWORK_PATH="$PWD/$out" "$out/corebluetooth-tests" "$PWD/$out/libMockPlatform.dylib"
darwin_swiftc macosx -target "$target" -sdk "$sdk" -swift-version 5 -F "$out" -I "$tkp" -I "$out/.package-modules" \
    Frameworks/CoreBluetooth/Tests/gatt-instances.swift -framework CoreBluetooth \
    -Xlinker -rpath -Xlinker "@executable_path" -o "$out/gatt-instance-tests"
DYLD_FRAMEWORK_PATH="$PWD/$out" "$out/gatt-instance-tests" "$PWD/$out/libMockPlatform.dylib"
