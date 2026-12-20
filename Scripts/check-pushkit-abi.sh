#!/bin/bash
# Build and check PushKit against each supported SDK target.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
scanner=${SDK_SCAN_EXECUTABLE:-}
if [ -z "$scanner" ]; then
    perry=${PERRY_ROOT:-../Perry}
    [ -f "$perry/Scripts/sdk-scan/Package.swift" ] || { echo 'Set SDK_SCAN_EXECUTABLE or PERRY_ROOT.' >&2; exit 1; }
    swift build --package-path "$perry/Scripts/sdk-scan" -c release >&2
    scanner="$(cd "$perry/Scripts/sdk-scan" && swift build -c release --show-bin-path)/sdk-scan"
fi
for target in arm64-apple-macos15.0 x86_64-apple-macos15.0 arm64-apple-ios18.0 \
    arm64-apple-ios18.0-simulator x86_64-apple-ios18.0-simulator \
    arm64-apple-ios18.0-macabi x86_64-apple-ios18.0-macabi; do
    case "$target" in
        *-macabi|*-macos*) platform=macosx ;;
        *-simulator) platform=iphonesimulator ;;
        *) platform=iphoneos ;;
    esac
    sdk=$(darwin_sdk "$platform")
    out=.build/pushkit-abi/$target
    FRAMEWORK_TARGET=$target Scripts/build-implemented-framework.sh PushKit "$out"
    "$scanner" scan --sdk "$sdk" --target "$target" --framework PushKit --out "$out/reference"
    "$scanner" scan --sdk "$sdk" --target "$target" --framework PushKit --out "$out/candidate" \
        --framework-directory "$PWD/$out/PushKit.framework"
    darwin_nm "${target%%-*}" -gU "$out/PushKit.framework/PushKit" > "$out/symbols.txt"
    "$scanner" coverage "$out/reference/PushKit.json" "$out/candidate/PushKit.json" \
        --symbols "$out/symbols.txt" --out "$out/report.json"
    expected=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["libraries"][0]["installName"])' "$out/reference/PushKit.json")
    actual=$(otool -D "$out/PushKit.framework/PushKit" | tail -1)
    [ "$actual" = "$expected" ] || { echo "$target: install name $actual, expected $expected" >&2; exit 1; }
done
