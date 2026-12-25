#!/bin/bash
# Runs UIKit's tests as iOS programs, in an iOS simulator of the selected Xcode, over this repository's UIKit
# in place of the simulator's: the test program (Scripts/test-implemented-framework.sh UIKit) and the header
# programs (Scripts/test-uikit-headers.sh), built for <arch>-apple-ios18.0-simulator. The simulator's loader is
# given the build directory as DYLD_FRAMEWORK_PATH, so that every library that asks for UIKit gets the one
# built here. Tests/LoadedImageTests.swift fails the run if the program's UIKit is another one, or if a second
# UIKit is loaded beside it, as the program starts and again after every test but the last. The last one,
# document properties' link metadata, loads the system's Link Presentation and is not run under
# DYLD_FRAMEWORK_PATH: what that library loads would be given this UIKit, and on Mac Catalyst 27.0 the same
# arrangement stops the program inside dlopen, over a private symbol this UIKit does not have. No run in a
# simulator has been seen yet (Frameworks/UIKit/README.md).
#
# Usage: [FRAMEWORK_TEST_SIMULATOR=<device>] Scripts/test-uikit-ios-simulator.sh [<arch> ...]
#   <arch> is arm64 or x86_64; without one, the architecture of this Mac. An x86_64 program runs in the
#   simulator of an Apple silicon Mac only with Rosetta and a runtime that has x86_64 code. Whether the device
#   runs an architecture is found by starting a small C program built for it; where that does not start, the
#   tests are compiled and linked only, and the script says so.
#   FRAMEWORK_TEST_SIMULATOR names a booted device (its identifier, or "booted" for the only one). Without it
#   a device that is already booted is used, or one is created for the newest iOS runtime that is installed,
#   booted, and deleted again at the end.
#
# Exit status: 0 when every program ran and passed; 69 when nothing failed and some could not be run (no iOS
# runtime is installed, which Xcode > Settings > Components or `xcodebuild -downloadPlatform iOS` installs, or
# the device does not run an architecture that was asked for); another status for a failure.
set -euo pipefail
cd "$(dirname "$0")/.."
[ $# -gt 0 ] || set -- "$(uname -m)"
for arch; do
    case $arch in arm64 | x86_64) ;; *) echo "usage: $0 [arm64|x86_64 ...]" >&2; exit 1 ;; esac
done

# One line for each iOS runtime that can be used, newest first: its identifier and the type of an iPhone it
# supports.
ios_runtimes() {
    xcrun simctl list -j runtimes | python3 -c '
import json, sys
runtimes = [r for r in json.load(sys.stdin).get("runtimes", [])
            if r.get("isAvailable") and (r.get("platform") == "iOS" or ".SimRuntime.iOS-" in r.get("identifier", ""))]
def version(runtime):
    return [int(part) for part in runtime.get("version", "0").split(".") if part.isdigit()]
for runtime in sorted(runtimes, key=version, reverse=True):
    phones = [d["identifier"] for d in runtime.get("supportedDeviceTypes", []) if d.get("productFamily") == "iPhone"]
    if phones:
        print(runtime["identifier"], phones[0])
'
}

# The identifier of a booted iOS device, if there is one.
booted_device() {
    xcrun simctl list -j devices booted | python3 -c '
import json, sys
for runtime, devices in json.load(sys.stdin).get("devices", {}).items():
    if ".SimRuntime.iOS-" not in runtime:
        continue
    for device in devices:
        if device.get("state") == "Booted":
            print(device["udid"])
            sys.exit()
'
}

created=
cleanup() {
    [ -z "$created" ] || { xcrun simctl shutdown "$created" >/dev/null 2>&1 || true; xcrun simctl delete "$created" >/dev/null 2>&1 || true; }
}
trap cleanup EXIT

device=${FRAMEWORK_TEST_SIMULATOR:-}
[ -n "$device" ] || device=$(booted_device)
if [ -z "$device" ]; then
    runtime=$(ios_runtimes | head -n 1)
    if [ -z "$runtime" ]; then
        echo "no iOS simulator runtime is installed for $(xcodebuild -version | head -n 1) (xcrun simctl list runtimes):" >&2
        echo "UIKit's tests for the simulator can be compiled and linked here, and not run" >&2
        exit 69
    fi
    read -r identifier phone <<< "$runtime"
    created=$(xcrun simctl create "UIKit tests" "$phone" "$identifier")
    device=$created
    xcrun simctl bootstatus "$device" -b >/dev/null
    echo "booted a $(basename "$phone" | sed 's/.*SimDeviceType\.//') with $(basename "$identifier" | sed 's/.*SimRuntime\.//')"
fi

# Whether the device starts a program of an architecture: a C program that only returns is built and spawned.
. Scripts/darwin-toolchain.sh
probes=$(mktemp -d)
trap 'rm -rf "$probes"; cleanup' EXIT
runs() {
    echo 'int main(void) { return 0; }' > "$probes/probe.c"
    darwin_clang iphonesimulator -target "$1-apple-ios18.0-simulator" -isysroot "$(darwin_sdk iphonesimulator)" \
        "$probes/probe.c" -o "$probes/probe-$1"
    xcrun simctl spawn "$device" "$probes/probe-$1"
}

status=0
unavailable=0
for arch; do
    target=$arch-apple-ios18.0-simulator
    if ! runs "$arch"; then
        echo "the simulator does not start a program for $target (above), so UIKit's tests are compiled and linked only" >&2
        # Without a device: the one in the environment was just seen not to start this architecture.
        FRAMEWORK_TEST_TARGET=$target FRAMEWORK_TEST_SIMULATOR= Scripts/test-implemented-framework.sh UIKit || status=$?
        unavailable=69
        continue
    fi
    echo "UIKit's tests for $target:"
    FRAMEWORK_TEST_TARGET=$target FRAMEWORK_TEST_SIMULATOR=$device Scripts/test-implemented-framework.sh UIKit || status=$?
    FRAMEWORK_TEST_TARGET=$target FRAMEWORK_TEST_SIMULATOR=$device Scripts/test-uikit-headers.sh || status=$?
done
[ "$status" -ne 0 ] || status=$unavailable
exit "$status"
