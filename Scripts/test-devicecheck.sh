#!/bin/bash
# Test the Swift implementation and an Objective-C client compiled against
# the platform SDK before being linked with the replacement framework.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh

TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh DeviceCheck
out=.build/framework-tests
sdk=$(darwin_sdk macosx)
case $(uname -m) in arm64) arch=arm64 ;; *) arch=x86_64 ;; esac
target=$arch-apple-macos15.0

darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -fmodules \
    -c Frameworks/DeviceCheck/Tests/ABI.m -o "$out/DeviceCheckABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" \
    "$out/DeviceCheckABI.o" -framework DeviceCheck -framework Foundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/DeviceCheckABI"
"$out/DeviceCheckABI"
