#!/bin/bash
# Test the Swift adapter and an Objective-C client compiled against the SDK.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh SpriteKit
out=.build/framework-tests
sdk=$(darwin_sdk macosx)
case $(uname -m) in arm64) arch=arm64 ;; *) arch=x86_64 ;; esac
target=$arch-apple-macos15.0
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -fmodules \
    -c Frameworks/SpriteKit/Tests/ABI.m -o "$out/SpriteKitABI.o"
darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" \
    "$out/SpriteKitABI.o" -framework SpriteKit -framework Foundation \
    -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/SpriteKitABI"
"$out/SpriteKitABI"

# SpriteView lives in the _SpriteKit_SwiftUI overlay; build it beside SpriteKit and run a SwiftUI client.
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/_SpriteKit_SwiftUI.framework/_SpriteKit_SwiftUI \
    Scripts/build-implemented-framework.sh _SpriteKit_SwiftUI "$out"
darwin_swiftc macosx -target "$target" -F "$out" -I "$out/.package-modules" \
    -Xlinker -rpath -Xlinker "$PWD/$out" Frameworks/_SpriteKit_SwiftUI/Tests/main.swift -o "$out/SpriteViewClient"
"$out/SpriteViewClient"
