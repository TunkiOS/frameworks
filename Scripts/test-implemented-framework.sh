#!/bin/bash
# Builds a framework (Mac Catalyst, for the Mac this runs on) and runs its
# tests: Frameworks/<Name>/Tests/*.swift is one program compiled against the
# built framework's headers and Swift module, and run with the framework
# loaded from the build directory.
#
# Usage: Scripts/test-implemented-framework.sh <Name>
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -eq 1 ] || { echo "usage: $0 <Name>" >&2; exit 1; }
name=$1
out=.build/framework-tests
case $(uname -m) in arm64) arch=arm64 ;; *) arch=x86_64 ;; esac
target=$arch-apple-ios18.0-macabi
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/$name.framework/$name Scripts/build-implemented-framework.sh "$name" "$out" >/dev/null
sdk=$(darwin_sdk macosx)
support=$sdk/System/iOSSupport
darwin_swiftc macosx -target "$target" -sdk "$sdk" -swift-version 5 -F "$out" \
    -I "$support/usr/lib/swift" -Xcc -isystem -Xcc "$support/usr/include" \
    Frameworks/"$name"/Tests/*.swift -framework "$name" -Xlinker -rpath -Xlinker "$PWD/$out" \
    -o "$out/${name}Tests"
"$out/${name}Tests"
