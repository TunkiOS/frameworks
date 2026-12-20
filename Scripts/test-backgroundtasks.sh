#!/bin/bash
# Test the Swift adapter and an Objective-C client compiled against the SDK.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
Scripts/test-implemented-framework.sh BackgroundTasks
out=.build/framework-tests
sdk=$(darwin_sdk macosx)
support=$sdk/System/iOSSupport
case $(uname -m) in arm64) arch=arm64 ;; *) arch=x86_64 ;; esac
target=$arch-apple-ios18.0-macabi
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -fmodules \
    -iframework "$support/System/Library/Frameworks" -isystem "$support/usr/include" \
    -c Frameworks/BackgroundTasks/Tests/ABI.m -o "$out/BackgroundTasksABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" \
    "$out/BackgroundTasksABI.o" -framework BackgroundTasks -framework Foundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/BackgroundTasksABI"
"$out/BackgroundTasksABI"
