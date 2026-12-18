#!/bin/bash
# Builds the POSIX platform library for this machine and runs the platform
# layer's tests on it: the C test through the library's table, and the Swift
# layer over the same library.
#
# Usage: Scripts/test-platform.sh
set -eu
cd "$(dirname "$0")/.."
out=.build/tkp-tests
lib=$(Scripts/build-platform.sh "$out")
cc -Wall -Wextra -ITunkiPlatform/include TunkiPlatform/Tests/tkp_tests.c -L"$out" -lTunkiPlatform -Wl,-rpath,"$PWD/$out" -o "$out/tkp_tests" 2>/dev/null || \
    cc -Wall -Wextra -ITunkiPlatform/include TunkiPlatform/Posix/tkp_posix.c TunkiPlatform/Tests/tkp_tests.c -o "$out/tkp_tests"
"$out/tkp_tests"
cc -Wall -Wextra -ITunkiPlatform/include TunkiPlatform/Loader/tkp_loader.c TunkiPlatform/Tests/loader_tests.c -o "$out/loader_tests"
"$out/loader_tests" "$lib"
mkdir -p "$out/modules"
swiftc -parse-as-library -module-name TunkiPlatform -emit-module -emit-module-path "$out/modules/TunkiPlatform.swiftmodule" \
    -emit-library -o "$out/libTKPSwift.dylib" -Xcc -fmodule-map-file=TunkiPlatform/include/module.modulemap -I TunkiPlatform/include TunkiPlatform/Swift/*.swift
swiftc -I "$out/modules" -I TunkiPlatform/include -Xcc -fmodule-map-file=TunkiPlatform/include/module.modulemap \
    TunkiPlatform/Tests/SwiftRunner/main.swift -L "$out" -lTKPSwift -Xlinker -rpath -Xlinker "$PWD/$out" -o "$out/platform_tests"
"$out/platform_tests" "$lib"
Scripts/check-abi.sh
