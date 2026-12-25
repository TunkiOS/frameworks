#!/bin/bash
# Compares UIKit, built for one target, with what the SDK declares and exports for it
# (Scripts/check-framework-abi.sh), and fails when the comparison shows a difference that is not already
# known. The known ones are listed in Frameworks/UIKit/Tests/ABI/known-gaps-<platform>.txt, for
# maccatalyst and for ios (which its simulator shares): a missing declaration, a declaration that differs,
# a documented export that is missing, or a Swift declaration that is missing or differs. A change may
# shorten a list and must not add to what the comparison finds.
#
# Usage: Scripts/test-uikit-abi.sh [<target> [<UIKit.framework>]]
#   default target: arm64-apple-ios18.0-macabi. Without a bundle, UIKit is built for the target in
#   .build/uikit-abi/<target>.
#   A listed difference that is gone is named, without failing: take its line out of the list.
#   UIKIT_ABI_UPDATE=1 writes the list from the comparison instead of checking it.
#   The comparison needs SDKScan: see Scripts/check-framework-abi.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
target=${1:-arm64-apple-ios18.0-macabi}
bundle=${2:-}
case $target in
*-macabi) platform=maccatalyst ;;
*-ios*) platform=ios ;;
*) echo "unsupported target: $target" >&2; exit 1 ;;
esac
if [ -z "$bundle" ]; then
    FRAMEWORK_TARGET=$target Scripts/build-implemented-framework.sh UIKit ".build/uikit-abi/$target" >/dev/null
    bundle=.build/uikit-abi/$target/UIKit.framework
fi
# The comparison's status says that differences remain, which the list below answers for, and also that it
# could not run. Only a report this run wrote is read: one left by an earlier run is removed first.
report=.build/abi-coverage/$target/UIKit.coverage.json
rm -f "$report"
status=0
Scripts/check-framework-abi.sh UIKit "$target" "$bundle" || status=$?
[ -f "$report" ] || { echo "the comparison with the SDK did not run for $target (status $status): no $report" >&2; exit 1; }
python3 -I - "$report" "Frameworks/UIKit/Tests/ABI/known-gaps-$platform.txt" "$target" "${UIKIT_ABI_UPDATE:-}" <<'PY'
import json, sys

report_path, list_path, target, update = sys.argv[1:5]
report = json.load(open(report_path))
found = set()
found |= {("missing declaration", name) for name in report["missingDeclarations"]}
found |= {("differs in " + ", ".join(sorted(item["differences"])), item["name"]) for item in report["mismatchedDeclarations"]}
found |= {("missing export", name) for name in report["missingDocumentedExports"]}
found |= {("Swift", name) for name in report["missingSwiftDeclarations"]}

if update:
    with open(list_path, "w") as out:
        out.write("# What Scripts/test-uikit-abi.sh may find; see that script. One difference a line: its kind, a tab, the declaration.\n")
        for kind, name in sorted(found):
            out.write(f"{kind}\t{name}\n")
    print(f"{list_path}: {len(found)} differences written")
    sys.exit(0)

known = set()
for line in open(list_path):
    line = line.rstrip("\n")
    if line and not line.startswith("#"):
        kind, _, name = line.partition("\t")
        known.add((kind, name))
for kind, name in sorted(known - found):
    print(f"no longer a difference for {target}, take it out of {list_path}: {kind}: {name}")
new = sorted(found - known)
for kind, name in new:
    print(f"new difference from the SDK for {target}: {kind}: {name}", file=sys.stderr)
if new:
    sys.exit(f"{len(new)} differences from the SDK that {list_path} does not list")
print(f"ok: {len(found)} differences from the SDK for {target}, all of them known")
PY
