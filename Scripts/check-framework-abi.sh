#!/bin/bash
# Compare a built replacement against the declarations and documented exports
# of the SDK for one target. SDKScan's manifests and reports stay in .build.
# Usage: Scripts/check-framework-abi.sh <Framework> <target> <framework-bundle>
# Set SDK_SCAN_EXECUTABLE to an installed sdk-scan, or PERRY_ROOT to its checkout.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ "$#" -eq 3 ] || { echo "usage: $0 <Framework> <target> <framework-bundle>" >&2; exit 1; }
framework=$1
target=$2
bundle=$3
case "$target" in
    *-macabi|*-macos*) platform=macosx ;;
    *-simulator) platform=iphonesimulator ;;
    *-ios*) platform=iphoneos ;;
    *) echo "unsupported SDK target: $target" >&2; exit 1 ;;
esac
arch=${target%%-*}
sdk=$(darwin_sdk "$platform")
scanner=${SDK_SCAN_EXECUTABLE:-}
if [ -z "$scanner" ]; then
    perry=${PERRY_ROOT:-../Perry}
    [ -f "$perry/Scripts/sdk-scan/Package.swift" ] ||
        { echo "Set SDK_SCAN_EXECUTABLE or PERRY_ROOT to the SDKScan executable or source checkout." >&2; exit 1; }
    swift build --package-path "$perry/Scripts/sdk-scan" -c release >&2
    scanner="$(cd "$perry/Scripts/sdk-scan" && swift build -c release --show-bin-path)/sdk-scan"
fi

output=.build/abi-coverage/"$target"
mkdir -p "$output/reference" "$output/candidate"
"$scanner" scan --sdk "$sdk" --framework "$framework" --target "$target" --out "$output/reference"
"$scanner" scan --sdk "$sdk" --framework "$framework" --target "$target" \
    --framework-directory "$bundle" --out "$output/candidate"
# A cross-import overlay framework (_<Framework>_SwiftUI, say) built beside this one holds Swift
# declarations the SDK's reference lists under this framework. Add them to the candidate.
for overlay in "$(dirname "$bundle")/_${framework}_"*.framework; do
    [ -d "$overlay" ] || continue
    overlay_name=$(basename "$overlay" .framework)
    "$scanner" scan --sdk "$sdk" --framework "$overlay_name" --target "$target" \
        --framework-directory "$overlay" --out "$output/candidate"
    python3 -I - "$output/candidate/$framework.json" "$output/candidate/$overlay_name.json" <<'PY'
import json, sys
main, extra = (json.load(open(path)) for path in sys.argv[1:3])
known = {item["path"] for item in main["swiftDeclarations"]}
main["swiftDeclarations"] += [item for item in extra["swiftDeclarations"] if item["path"] not in known]
json.dump(main, open(sys.argv[1], "w"), indent=2, sort_keys=True)
PY
done
darwin_nm "$arch" -gU "$bundle/$framework" > "$output/candidate/$framework.symbols"
"$scanner" coverage "$output/reference/$framework.json" "$output/candidate/$framework.json" \
    --symbols "$output/candidate/$framework.symbols" --out "$output/$framework.coverage.json"
echo "Coverage report: $output/$framework.coverage.json"
