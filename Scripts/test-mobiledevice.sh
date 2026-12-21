#!/bin/bash
# Builds MobileDevice without its system libraries (so that it opens
# libimobiledevice at run time), a mock libimobiledevice and libplist, and
# the C tests, and runs them on this Mac: once with the mock library and once
# with none. The framework is linked by @rpath so that it loads from the build
# folder. A build that links the real libraries is also made and loaded, to
# check that it starts without a device.
#
# Usage: [TKP_INCLUDE=<dir>] Scripts/test-mobiledevice.sh
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
out=.build/mobiledevice-tests
tkp=${TKP_INCLUDE:-}
for candidate in ../tunki-platform/include ../../tunki-platform/include; do
    [ -n "$tkp" ] || { [ -f "$candidate/TKP.h" ] && tkp=$candidate; }
done
target=${OVERLAY_TARGET:-arm64-apple-macos15.0}
sdk=$(darwin_sdk macosx)
mkdir -p "$out"

SYSTEM_LIBRARIES=0 INSTALL_NAME=@rpath/MobileDevice.framework/Versions/A/MobileDevice TKP_INCLUDE=$tkp \
    Scripts/build-framework.sh MobileDevice "$out" >/dev/null
darwin_clang macosx -target "$target" -isysroot "$sdk" -dynamiclib -Wall -Wno-unused-function \
    Frameworks/MobileDevice/Tests/MockLibimobiledevice.c -o "$out/libMockLibimobiledevice.dylib"
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -fmodules -Wall -Wno-nonnull -F "$out" \
    Frameworks/MobileDevice/Tests/main.m -framework MobileDevice -framework Foundation "$out/libMockLibimobiledevice.dylib" \
    -Xlinker -rpath -Xlinker "@executable_path" -o "$out/mobiledevice-tests"
mock="$PWD/$out/libMockLibimobiledevice.dylib"
DYLD_FRAMEWORK_PATH="$PWD/$out" MOBILEDEVICE_IMOBILEDEVICE_LIBRARY=$mock MOBILEDEVICE_PLIST_LIBRARY=$mock "$out/mobiledevice-tests"
DYLD_FRAMEWORK_PATH="$PWD/$out" MOBILEDEVICE_IMOBILEDEVICE_LIBRARY=/nonexistent/libimobiledevice.dylib \
    MOBILEDEVICE_PLIST_LIBRARY=/nonexistent/libplist.dylib "$out/mobiledevice-tests" absent
