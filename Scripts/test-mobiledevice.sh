#!/bin/bash
# Builds MobileDevice (with MobileDevicePrivate, which links libimobiledevice
# and libplist), a mock of those libraries, and the C tests, and runs them on
# this Mac. The framework is linked by @rpath so that it loads from the build
# folder. The mock is built once under the file name of each library that
# MobileDevicePrivate links, with that library's install name, and
# DYLD_LIBRARY_PATH loads it in their place; the test program links the
# libimobiledevice one, to read what the mock was asked.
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
rm -rf "$out"
mkdir -p "$out/libraries"

INSTALL_NAME=@rpath/MobileDevice.framework/Versions/A/MobileDevice TKP_INCLUDE=$tkp \
    Scripts/build-framework.sh MobileDevice "$out" >/dev/null
mock=
for library in $(otool -L "$out/MobileDevicePrivate.framework/MobileDevicePrivate" | awk '/libimobiledevice-1\.0|libplist-2\.0/ { print $1 }'); do
    darwin_clang macosx -target "$target" -isysroot "$sdk" -dynamiclib -Wall -Wno-unused-function \
        Frameworks/MobileDevice/Tests/MockLibimobiledevice.c -install_name "$library" -o "$out/libraries/$(basename "$library")"
    case $library in *libimobiledevice*) mock=$out/libraries/$(basename "$library") ;; esac
done
[ -n "$mock" ] || { echo "MobileDevicePrivate does not link libimobiledevice" >&2; exit 1; }
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -fmodules -Wall -Wno-nonnull -F "$out" \
    Frameworks/MobileDevice/Tests/main.m -framework MobileDevice -framework Foundation "$mock" \
    -Xlinker -rpath -Xlinker "@executable_path" -o "$out/mobiledevice-tests"
DYLD_FRAMEWORK_PATH="$PWD/$out" DYLD_LIBRARY_PATH="$PWD/$out/libraries" "$out/mobiledevice-tests"
