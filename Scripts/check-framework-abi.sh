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
# clang names a static function or constant of a header found through -F after its file, where
# the SDK's, a system header's, has the plain name. Put the candidate's in the SDK's form, so the
# two are matched and their availability and types compared.
python3 Scripts/abi-inventory/abi-inventory.py system-usrs "$output/candidate/$framework.json" >&2
darwin_nm "$arch" -gU "$bundle/$framework" > "$output/candidate/$framework.symbols"
# A program bound to the framework finds there the symbols of the frameworks it re-exports too, as the
# SDK's stub lists them: those of this repository's that were built beside it are read with its own.
if [ -f "Frameworks/$framework/Reexports" ]; then
    while IFS= read -r reexported; do
        [ -f "$(dirname "$bundle")/$reexported.framework/$reexported" ] || continue
        darwin_nm "$arch" -gU "$(dirname "$bundle")/$reexported.framework/$reexported" >> "$output/candidate/$framework.symbols"
    done < "Frameworks/$framework/Reexports"
fi
status=0
"$scanner" coverage "$output/reference/$framework.json" "$output/candidate/$framework.json" \
    --symbols "$output/candidate/$framework.symbols" --out "$output/$framework.coverage.json" || status=$?
# A .tbd lists two entry points for a Swift convenience initializer in an extension of an
# Objective-C class: the allocating one (fC) and the initializing one (fc). The compiler emits
# only the allocating one unless the initializer is @objc, so no program can call the other, and
# the system's own libraries lack it as well (observed with dlsym on Mac Catalyst 27.0 and macOS
# 27.0.1). Where the candidate exports the allocating entry point, the initializing one is listed
# apart, under unemittedInitializingEntryPoints, rather than as missing.
python3 -I - "$output/$framework.coverage.json" "$output/candidate/$framework.symbols" <<'PY'
import json, sys
report = json.load(open(sys.argv[1]))
exported = {line.split()[-1] for line in open(sys.argv[2]) if line.strip()}
apart = [s for s in report["missingDocumentedExports"]
         if s.startswith("_$sSo") and s.endswith("fc") and s[:-2] + "fC" in exported]
if apart:
    report["missingDocumentedExports"] = [s for s in report["missingDocumentedExports"] if s not in apart]
    report["unemittedInitializingEntryPoints"] = apart
    json.dump(report, open(sys.argv[1], "w"), indent=2, sort_keys=True)
    print(f"{len(apart)} initializing entry points of convenience initializers listed apart; "
          f"{len(report['missingDocumentedExports'])} documented exports missing", file=sys.stderr)
PY
# SDKScan lists a Swift declaration whose text differs between the two symbol graphs, or that the
# candidate's graph lacks. Some are the SDK's entry points written differently: members the
# compiler derives, and properties stored in a type whose fields nothing can see. The compiler's
# ABI descriptors of the two modules say which (the SDK's is made here from its interface; the
# candidate's was written by its build), and Scripts/abi-inventory/abi/swiftdecls.py moves those
# into a list per rule, leaving the unexplained ones in missingSwiftDeclarations.
candidate_abi=$(ls "$bundle/Modules/$framework.swiftmodule/$arch"-*.abi.json 2>/dev/null | head -n 1)
digester=$(darwin_find swift-api-digester 2>/dev/null || command -v swift-api-digester || true)
if [ -n "$candidate_abi" ] && [ -n "$digester" ]; then
    digester_flags=()
    case "$target" in *-macabi)
        support=$sdk/System/iOSSupport
        digester_flags+=(-Fsystem "$support/System/Library/Frameworks" -I "$support/usr/lib/swift" -I "$support/usr/include") ;;
    esac
    if "$digester" -dump-sdk -abi -module "$framework" -target "$target" -sdk "$sdk" \
        ${digester_flags[@]+"${digester_flags[@]}"} -o "$output/reference/$framework.abi.json" >&2; then
        # Frameworks/<Framework>/SwiftAvailabilityDifferences.txt names the declarations whose
        # availability is known to differ from the SDK's. One it does not name fails the check
        # (the command exits with 3 for that), whatever the coverage step found.
        accepted=()
        [ ! -f "Frameworks/$framework/SwiftAvailabilityDifferences.txt" ] ||
            accepted=(--accepted-availability "Frameworks/$framework/SwiftAvailabilityDifferences.txt")
        sorted=0
        python3 Scripts/abi-inventory/abi-inventory.py swift-declarations "$output/$framework.coverage.json" \
            --reference "$output/reference/$framework.json" --candidate "$output/candidate/$framework.json" \
            --reference-abi "$output/reference/$framework.abi.json" --candidate-abi "$candidate_abi" \
            --symbols "$output/candidate/$framework.symbols" ${accepted[@]+"${accepted[@]}"} || sorted=$?
        [ "$sorted" -ne 3 ] || status=3
    else
        echo "No ABI descriptor of the SDK's $framework: its Swift declarations are not sorted." >&2
    fi
fi
echo "Coverage report: $output/$framework.coverage.json"
exit $status
