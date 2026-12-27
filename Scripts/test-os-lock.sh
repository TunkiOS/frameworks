#!/bin/bash
# Runs Overlays/os/Tests/UnfairLock.swift with the system's libswiftos,
# compiled with the SDK's module, or with the one that Scripts/build-overlay.sh
# wrote for the os overlay when it is given.
# Usage: Scripts/test-os-lock.sh [os.swiftmodule]
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
out=.build/os-lock-test
rm -rf "$out"
mkdir -p "$out/modules"
options=()
if [ $# -gt 0 ]; then
    cp "$1" "$out/modules/os.swiftmodule"
    options=(-I "$out/modules")
fi
darwin_swiftc macosx -target "$(uname -m)-apple-macos15.0" -sdk "$(darwin_sdk macosx)" ${options[@]+"${options[@]}"} \
    Overlays/os/Tests/UnfairLock.swift -o "$out/UnfairLock"
"$out/UnfairLock"
