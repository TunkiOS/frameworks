#!/usr/bin/env python3
"""Inventory the SDKs' framework ABI and measure this repository against it.

    abi-inventory.py scan    read the SDKs into local manifests
    abi-inventory.py build   build this repository's frameworks
    abi-inventory.py report  compare, and write the progress tables
    abi-inventory.py system-usrs MANIFEST...
                             give a replacement's SDKScan manifests the SDK's USRs
    abi-inventory.py swift-declarations REPORT --reference … --candidate …
                             sort a coverage report's Swift declarations by rule

Everything read from an SDK stays under .build/abi-inventory. See README.md.
"""

import argparse
import concurrent.futures
import json
import os
import pathlib
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

from abi import coverage, manifest, report, sdk, swiftdecls, usrs  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def metadata():
    return json.loads((HERE / "frameworks.json").read_text())


def pairs(args):
    names = args.framework or sorted(metadata())
    targets = args.target or list(sdk.TARGETS)
    return [(name, target) for name in names for target in targets]


def scan_one(task):
    framework, target, output, include_swift = task
    try:
        result = manifest.build(framework, target, include_swift)
    except Exception as error:  # reported per pair; the rest still run
        return framework, target, f"{type(error).__name__}: {error}"
    manifest.write(manifest.path_for(output, framework, target), result)
    return framework, target, None


def scan(args):
    tasks = [(f, t, args.out, not args.no_swift) for f, t in pairs(args)]
    failed = 0
    with concurrent.futures.ProcessPoolExecutor(max_workers=args.jobs) as pool:
        for count, (framework, target, error) in enumerate(pool.map(scan_one, tasks), 1):
            if error:
                failed += 1
                print(f"{framework} {target}: {error}", flush=True)
            if count % 50 == 0 or count == len(tasks):
                print(f"{count}/{len(tasks)} scanned", flush=True)
    return 1 if failed else 0


def build_framework(args, framework, targets):
    """Builds one framework for each target in turn: its build scripts share
    a work directory between targets."""
    status = {}
    for target_name in targets:
        target = sdk.TARGETS[target_name]
        # An output of its own: the scripts search it before the SDK, and a
        # partial framework of another's would shadow the SDK's.
        output = args.out / "built" / target_name / framework
        log = args.out / "logs" / f"{framework}-{target_name}.log"
        log.parent.mkdir(parents=True, exist_ok=True)
        # Most frameworks build with one script; a few, which compile
        # against the platform layer's headers, with the other.
        script = "build-implemented-framework.sh"
        variables = {"FRAMEWORK_TARGET": target.triple}
        if metadata().get(framework, {}).get("build") == "framework":
            script = "build-framework.sh"
            variables = {"OVERLAY_TARGET": target.triple}
        with log.open("w") as stream:
            code = subprocess.run(
                [str(ROOT / "Scripts" / script), framework, str(output)], cwd=ROOT,
                stdout=stream, stderr=subprocess.STDOUT,
                env={**os.environ, **variables}).returncode
        status[f"{framework} {target_name}"] = code == 0
        print(f"{framework} {target_name}: {'built' if code == 0 else f'failed, see {log}'}",
              flush=True)
    return status


def build(args):
    """Builds each framework here for each target its SDK counterpart has,
    recording which pairs failed. Frameworks build side by side."""
    wanted = {}
    for framework, target_name in pairs(args):
        path = manifest.path_for(args.out, framework, target_name)
        platforms = metadata().get(framework, {}).get("build_platforms")
        if platforms and sdk.TARGETS[target_name].platform not in platforms:
            continue
        if (ROOT / "Frameworks" / framework / "include").is_dir() and path.exists() \
                and manifest.read(path)["available"]:
            wanted.setdefault(framework, []).append(target_name)
    status = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, args.jobs // 2)) as pool:
        for result in pool.map(lambda item: build_framework(args, *item), wanted.items()):
            status.update(result)
    path = args.out / "build-status.json"
    previous = json.loads(path.read_text()) if path.exists() else {}
    manifest.write(path, {**previous, **status})
    return 0 if all(status.values()) else 1


def candidate_one(task):
    root_framework, target = task
    return task, coverage.candidate_declarations(ROOT, root_framework, target)


def make_report(args):
    loaded = {}
    for framework, target in pairs(args):
        path = manifest.path_for(args.out, framework, target)
        if path.exists():
            value = manifest.read(path)
            if value["available"]:
                loaded.setdefault(target, {})[framework] = value
    status_path = args.out / "build-status.json"
    built = json.loads(status_path.read_text()) if status_path.exists() else {}
    with concurrent.futures.ProcessPoolExecutor(max_workers=args.jobs) as pool:
        candidates = dict(pool.map(candidate_one, [(framework, target)
                                                   for target, manifests in loaded.items()
                                                   for framework in manifests]))
    results, problems, names = {}, [], {}
    sdk_names = {}
    consumer = json.loads(args.consumer.read_text()) if args.consumer else {}
    for target, manifests in loaded.items():
        declared = coverage.declared_symbols(manifests.values())
        for framework, value in manifests.items():
            exports = coverage.classify(value, declared)
            figures = {key: len(symbols) for key, symbols in exports.items()}
            figures["declarations"] = len(value["declarations"])
            kinds = sdk_names.setdefault(framework, {"class": set(), "protocol": set()})
            for key, entry in value["declarations"].items():
                if entry["kind"] in kinds:
                    kinds[entry["kind"]].add(key.split(" ", 1)[1])
            detail = {"exports": exports, "install_names": value["install_names"],
                      "reexports": value["reexports"], "scan_errors": len(value["errors"])}
            listing = args.out / "undocumented" / target / f"{framework}.txt"
            listing.parent.mkdir(parents=True, exist_ok=True)
            listing.write_text("".join(f"{s}\n" for s in exports["undocumented"]))
            ours = candidates[framework, target]
            if ours is not None:
                missing, different = coverage.compare_declarations(value["declarations"],
                                                                   ours["declarations"])
                figures.update(missing_declarations=len(missing),
                               differing_declarations=len(different))
                detail.update(missing_declarations=missing, differing_declarations=different,
                              header_errors=ours["errors"])
            binary = (args.out / "built" / target / framework
                      / f"{framework}.framework" / framework)
            if built.get(f"{framework} {target}") and binary.exists():
                present = coverage.binary_symbols(binary, sdk.TARGETS[target].arch)
                absent = sorted(set(exports["documented"] + exports["swift"]) - present)
                figures["missing_symbols"] = len(absent)
                detail["missing_symbols"] = absent
            elif ours is not None:
                figures["missing_symbols"] = "not built"
            results.setdefault(framework, {})[target] = figures
            if framework not in names or target == report.PRIMARY[0]:
                names[framework] = (value["install_names"], value["reexports"])
            manifest.write(args.out / "coverage" / target / f"{framework}.json", detail)
            if value["errors"]:
                problems.append((framework, target, len(value["errors"])))
    version = f"Xcode {sdk.xcrun('xcodebuild', '-version').split()[1]}"
    info = metadata()
    providers = {}
    for framework, entry in consumer.items():
        kinds = sdk_names.get(framework)
        if kinds:
            providers[framework] = {
                plural: f"{len(kinds[kind] & set(entry.get(plural, [])))} of {len(kinds[kind])}"
                for kind, plural in (("class", "classes"), ("protocol", "protocols"))}
    (args.reports / "ABI-PROGRESS.md").write_text(report.progress(info, results, version, providers)
                                         + report.dispositions(info, results, names, providers))
    (args.reports / "ABI-UNDOCUMENTED.md").write_text(report.undocumented(results))
    manifest.write(args.out / "figures.json", results)
    for framework, target, count in problems:
        print(f"{framework} {target}: {count} header errors in the SDK scan")
    return 0


def system_usrs(args):
    """Rewrites the file-scoped USRs in SDKScan manifests of a replacement
    framework, read from non-system headers, to the SDK's spelling."""
    if not args.manifests:
        print("system-usrs: name one or more SDKScan manifests", file=sys.stderr)
        return 1
    for path in args.manifests:
        print(f"{path}: {usrs.rewrite_file(path)} USRs put in system-header form")
    return 0


# What swift-declarations exits with when a declaration's availability differs
# and the accepted list does not name it.
UNACCEPTED_AVAILABILITY = 3


def swift_declarations(args):
    """Moves the Swift declarations of a coverage report that a rule shows to
    be the SDK's, written differently, out of its missing list."""
    wanted = ("reference", "candidate", "reference_abi", "candidate_abi", "symbols")
    if len(args.manifests) != 1 or any(getattr(args, name) is None for name in wanted):
        print("swift-declarations: name the report, and give --reference, --candidate, "
              "--reference-abi, --candidate-abi and --symbols", file=sys.stderr)
        return 1
    result = swiftdecls.rewrite_report(args.manifests[0],
                                       *(getattr(args, name) for name in wanted))
    if result is None:
        print("swift-declarations: the report's list is not the one its manifests give; "
              "nothing sorted", file=sys.stderr)
        return 1
    for key in swiftdecls.RULES:
        print(f"{len(result[key])} Swift declarations under {key}", file=sys.stderr)
    print(f"{len(result['missingSwiftDeclarations'])} missing or changed Swift declarations "
          "left unexplained", file=sys.stderr)
    print(f"{len(result['swiftAvailabilityDifferences'])} Swift declarations with another "
          "availability on the target", file=sys.stderr)
    if args.accepted_availability is not None:
        new, gone = swiftdecls.unaccepted(result["swiftAvailabilityDifferences"],
                                          swiftdecls.read_accepted(args.accepted_availability))
        for path in gone:
            print(f"{args.accepted_availability}: {path} has the SDK's availability now; "
                  "take it off the list", file=sys.stderr)
        for path in new:
            print(f"error: {path}: availability differs from the SDK's and "
                  f"{args.accepted_availability} does not list it", file=sys.stderr)
        if new:
            return UNACCEPTED_AVAILABILITY
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("command", choices=["scan", "build", "report", "system-usrs",
                                            "swift-declarations"])
    parser.add_argument("manifests", nargs="*", type=pathlib.Path,
                        help="for system-usrs: the SDKScan manifests to rewrite; "
                             "for swift-declarations: the coverage report")
    parser.add_argument("--reference", type=pathlib.Path,
                        help="for swift-declarations: the SDK's SDKScan manifest")
    parser.add_argument("--candidate", type=pathlib.Path,
                        help="for swift-declarations: the replacement's SDKScan manifest")
    parser.add_argument("--reference-abi", type=pathlib.Path,
                        help="for swift-declarations: the SDK module's ABI descriptor")
    parser.add_argument("--candidate-abi", type=pathlib.Path,
                        help="for swift-declarations: the replacement module's ABI descriptor")
    parser.add_argument("--symbols", type=pathlib.Path,
                        help="for swift-declarations: `nm -gU` of the replacement")
    parser.add_argument("--accepted-availability", type=pathlib.Path,
                        help="for swift-declarations: a list of the declarations whose "
                             "availability may differ; another one fails the command")
    parser.add_argument("--framework", action="append", help="limit to this framework")
    parser.add_argument("--target", action="append", choices=list(sdk.TARGETS))
    parser.add_argument("--out", type=pathlib.Path, default=ROOT / ".build/abi-inventory")
    parser.add_argument("--reports", type=pathlib.Path, default=ROOT / "docs",
                        help="where `report` writes the tables")
    parser.add_argument("--consumer", type=pathlib.Path,
                        help="JSON naming the classes and protocols another implementation "
                             "registers per framework")
    parser.add_argument("--jobs", type=int, default=8)
    parser.add_argument("--no-swift", action="store_true", help="skip Swift symbol graphs")
    args = parser.parse_args()
    if args.manifests and args.command not in ("system-usrs", "swift-declarations"):
        parser.error(f"{args.command} takes no manifest arguments")
    args.out = args.out.resolve()
    commands = {"scan": scan, "build": build, "report": make_report, "system-usrs": system_usrs,
                "swift-declarations": swift_declarations}
    return commands[args.command](args)


if __name__ == "__main__":
    sys.exit(main())
