#!/bin/bash
# Builds MobileWiFi, a mock platform library and the tests, and runs them on
# this Mac: once against a platform with Wi-Fi, once against one without.
# The framework is linked by @rpath so that it loads from the build folder.
#
# Usage: [TKP_INCLUDE=<dir>] Scripts/test-mobilewifi.sh
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
out=.build/mobilewifi-tests
tkp=${TKP_INCLUDE:-}
for candidate in ../tunki-platform/include ../../tunki-platform/include; do
    [ -n "$tkp" ] || { [ -f "$candidate/TKP.h" ] && tkp=$candidate; }
done
target=${OVERLAY_TARGET:-arm64-apple-macos15.0}
sdk=$(darwin_sdk macosx)
mkdir -p "$out"

INSTALL_NAME=@rpath/MobileWiFi.framework/Versions/A/MobileWiFi TKP_INCLUDE=$tkp \
    Scripts/build-framework.sh MobileWiFi "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -dynamiclib -Wall -I "$tkp" \
    Frameworks/MobileWiFi/Tests/MockPlatform.c -o "$out/libMockPlatform.dylib"
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -fmodules -Wall -F "$out" \
    Frameworks/MobileWiFi/Tests/main.m -framework MobileWiFi -framework Foundation "$out/libMockPlatform.dylib" \
    -Xlinker -rpath -Xlinker "@executable_path" -o "$out/mobilewifi-tests"
DYLD_FRAMEWORK_PATH="$PWD/$out" "$out/mobilewifi-tests" "$PWD/$out/libMockPlatform.dylib"
DYLD_FRAMEWORK_PATH="$PWD/$out" "$out/mobilewifi-tests" "$PWD/$out/libMockPlatform.dylib" nowifi
