#!/usr/bin/env python3
"""Builds frameworks laid out by Scripts/scaffold-framework.py and compares them with the SDK.

Usage: Scripts/check-scaffold.py [<Framework>...] [--jobs 4] [--arch arm64] [--arch x86_64]

Without names, every framework under Frameworks whose README names this script is
checked. For each one and each architecture it compares

  the declarations of its headers with those of the SDK's headers, and
  the symbols it exports with the documented exports of the SDK's stub.

Exports that no public header declares are counted, not required.
"""
import argparse
import concurrent.futures
import os
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "Scripts" / "abi-inventory"))
from abi import declarations, manifest, sdk  # noqa: E402

FRAMEWORKS = ROOT / "Frameworks"


def scaffolds():
    for base in sorted(FRAMEWORKS.iterdir()):
        if "Scripts/check-scaffold.py" in ((base / "README.md").read_text() if (base / "README.md").exists() else ""):
            yield base.name


def check(name, arch, output):
    """The problems of one framework on one architecture, and a line that sums it up."""
    target = sdk.TARGETS[f"{arch}-macos"]
    directory = sdk.framework_directory(target, name)
    headers_only = not (FRAMEWORKS / name / "Sources").exists()
    build = headers_only or subprocess.run([str(ROOT / "Scripts/build-implemented-framework.sh"), name, str(output / arch / name)],
                           capture_output=True, text=True, env={**os.environ, "FRAMEWORK_TARGET": f"{arch}-apple-macos26.0"})
    if not headers_only and build.returncode:
        errors = [line for line in build.stderr.splitlines()
                  if ": error: " in line or ": fatal error: " in line or line.startswith(("Undefined", "  \"", "ld:"))]
        return errors or build.stderr.splitlines()[-5:], f"{name} {arch}: does not build"
    bundle = output / arch / name / f"{name}.framework"
    arguments = target.clang_arguments() + ["-F", str(directory.parent), "-F", str(directory / "Frameworks")]
    headers = declarations.headers_in(directory / "Headers")
    include = FRAMEWORKS / name / "include"
    theirs, known = declarations.scan(name, headers, arguments, [directory / "Headers"])
    ours, errors = declarations.scan(name, headers, ["-I", str(include), *arguments], [include / name])
    # What the SDK's own headers get wrong when they are all imported together (OpenGL's) does not count.
    known = {error.partition("error: ")[2] for error in known}
    problems = [f"header error: {error}" for error in errors if error.partition("error: ")[2] not in known]
    problems += [f"missing declaration: {key}" for key in sorted(set(theirs) - set(ours))]
    problems += [f"extra declaration: {key}" for key in sorted(set(ours) - set(theirs))]
    problems += [f"differs: {key}" for key in sorted(set(theirs) & set(ours)) if theirs[key] != ours[key]]
    exported = set()
    for library in manifest.stub_libraries(target, name, directory) + manifest.inner_libraries(target, name, directory):
        exported |= set(library["exports"])
    documented = {symbol for key, entry in theirs.items() for symbol in declarations.symbols_of(key, entry)}
    symbols = [] if headers_only else subprocess.run(["xcrun", "nm", "-arch", arch, "-gUj", str(bundle / name)],
                                                     check=True, capture_output=True, text=True).stdout.split()
    built = set(symbols)
    problems += [f"missing symbol: {symbol}" for symbol in sorted((documented & exported) - built)]
    problems += [f"extra symbol: {symbol}" for symbol in sorted(built - exported)]
    return problems, (f"{name} {arch}: {len(theirs)} declarations, {len(documented & exported)} symbols, "
                      f"{len(problems)} problems ({len(exported - documented)} undocumented exports left out)")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("frameworks", nargs="*")
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--arch", action="append", choices=["arm64", "x86_64"])
    parser.add_argument("--output", type=pathlib.Path, default=ROOT / ".build/scaffolds")
    parser.add_argument("--limit", type=int, default=20, help="problems to list for each framework")
    arguments = parser.parse_args()
    names = arguments.frameworks or list(scaffolds())
    work = [(name, arch) for name in names for arch in arguments.arch or ["arm64", "x86_64"]]
    failed = 0
    with concurrent.futures.ProcessPoolExecutor(arguments.jobs) as pool:
        for problems, line in pool.map(check, *zip(*work), [arguments.output] * len(work)):
            failed += bool(problems)
            print(line)
            for problem in problems[:arguments.limit]:
                print(f"  {problem}")
            if len(problems) > arguments.limit:
                print(f"  and {len(problems) - arguments.limit} more")
    print(f"{len(work) - failed} of {len(work)} match")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
