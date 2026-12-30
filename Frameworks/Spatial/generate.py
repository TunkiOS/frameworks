#!/usr/bin/env python3
"""Writes Frameworks/Spatial/include from the declarations of the SDK's Spatial headers.

Usage: Frameworks/Spatial/generate.py [--check]

Scripts/scaffold-framework.py does the work, with two things it does not do alone:

  The SDK keeps Spatial in usr/include/Spatial, not in a framework, so the script is shown
  that folder as a framework's Headers.

  Spatial's functions are all inline ones, which the script leaves out. Here each is declared
  once, with what the SDK's declarations of it say together (linkage, type, parameter names,
  attributes, availability), and no body: the parser is told to skip the bodies, and a
  declaration printed with one stops this script.

  A header that names a fixed-width integer type includes <stdint.h> itself.

The functions named in placeholder-bodies.txt also get a body that stops the program, in
include/Spatial/PlaceholderBodies.h, which the umbrella header includes last.

--check compares what is written with the SDK instead, as Scripts/check-scaffold.py does for
a framework. Needs a Mac with Xcode; nothing read from the SDK is stored but the declarations.
"""
import importlib.util
import pathlib
import re
import shutil
import sys
import tempfile

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
NAME = "Spatial"
sys.path.insert(0, str(ROOT / "Scripts" / "abi-inventory"))
from abi import sdk  # noqa: E402

ATTRIBUTE = re.compile(r"__attribute__\(\((?:[^()]|\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\))*\)\)"
                       r"|API_\w+\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)")


def script(name):
    spec = importlib.util.spec_from_file_location(name.replace("-", "_"), ROOT / "Scripts" / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def as_framework(scratch):
    """Makes the SDK's usr/include/Spatial the Headers of a framework, for the scripts that look for one."""
    bundle = pathlib.Path(scratch) / f"{NAME}.framework"
    bundle.mkdir()
    (bundle / "Headers").symlink_to(sdk.sdk_path("macosx") / "usr/include" / NAME)
    found = sdk.framework_directory
    sdk.framework_directory = lambda target, framework: bundle if framework == NAME else found(target, framework)


def generate():
    scaffold = script("scaffold-framework")
    lib, L, D = scaffold.lib, scaffold.L, scaffold.D
    lib.clang_getCursorUSR.restype, lib.clang_getCursorUSR.argtypes = L.String, [L.Cursor]
    entries = scaffold.Scaffold.entries
    signatures = {}

    def with_inline_functions(self, unit, relative):
        found = entries(self, unit, relative)
        declared = {}
        for offset, cursor in unit.files.get(relative, []):
            if cursor.kind == D.FUNCTION and (lib.clang_Cursor_isFunctionInlined(cursor)
                                              or lib.clang_Cursor_getStorageClass(cursor) == 3):
                declared.setdefault(L.text(lib.clang_getCursorUSR(cursor)), []).append((offset, cursor))
        for cursors in declared.values():
            attributes, signature = [], None
            for _, cursor in cursors:
                printed = scaffold.pretty(cursor)
                if "{" in printed or "}" in printed:
                    raise SystemExit(f"{L.spelling(cursor)}: the printer gave more than a declaration")
                text = scaffold.marked(cursor, scaffold.without_macros(scaffold.tidy(printed), unit.macros).rstrip(";") + ";")
                attributes += ATTRIBUTE.findall(text)
                bare = re.sub(r"\s+", " ", ATTRIBUTE.sub(" ", text.rstrip(";"))).strip()
                bare = re.sub(r"^(?:static |inline |extern )*", "", bare)
                if signature not in (None, bare):
                    raise SystemExit(f"{L.spelling(cursor)}: declared in two ways, {signature} and {bare}")
                signature = bare
            attributes = list(dict.fromkeys(attributes))
            overloads = signatures.setdefault(L.spelling(cursors[0][1]), [])
            if (signature, "__attribute__((overloadable))" in attributes) not in overloads:
                overloads.append((signature, "__attribute__((overloadable))" in attributes))
            found.append((cursors[0][0], "declaration", f"static inline {signature} {' '.join(attributes)}".rstrip() + ";"))
        return sorted(found, key=lambda entry: entry[0])

    scaffold.Scaffold.entries = with_inline_functions
    with tempfile.TemporaryDirectory(prefix="spatial-") as scratch:
        as_framework(scratch)
        base = pathlib.Path(scratch) / "written"
        report = scaffold.Scaffold(NAME).write(base)
        problems = {key: report[key] for key in ("missing", "extra", "differing", "errors") if report[key]}
        if problems:
            raise SystemExit(f"the headers written differ from the SDK's: {problems}")
        include = base / "include"
        wanted = (HERE / "placeholder-bodies.txt").read_text().split()
        unknown = sorted(set(wanted) - set(signatures))
        if unknown:
            raise SystemExit(f"placeholder-bodies.txt names functions the headers do not declare: {', '.join(unknown)}")
        lines = ["// Bodies that stop the program, for the functions named in placeholder-bodies.txt: the ones that",
                 "// the Swift overlay's protocol conformances call, which it can't be linked without.",
                 "// Written by Frameworks/Spatial/generate.py.", "#pragma once", ""]
        for name in sorted(wanted):
            for signature, overloadable in signatures[name]:
                lines.append(f"{'__attribute__((overloadable)) ' * overloadable}static inline {signature} {{ __builtin_trap(); }}")
        (include / NAME / "PlaceholderBodies.h").write_text("\n".join(lines) + "\n")
        umbrella = include / NAME / f"{NAME}.h"
        umbrella.write_text(umbrella.read_text() + f"#include <{NAME}/PlaceholderBodies.h>\n")
        # The SDK's headers leave the fixed-width integers to what is included before them.
        for header in sorted((include / NAME).glob("*.h")):
            text = header.read_text()
            if re.search(r"\bu?int\d+_t\b", text) and "<stdint.h>" not in text:
                header.write_text(text.replace("#include <os/availability.h>\n", "#include <os/availability.h>\n#include <stdint.h>\n", 1))
        shutil.rmtree(HERE / "include", ignore_errors=True)
        shutil.copytree(include, HERE / "include")
    functions = sum(len(overloads) for overloads in signatures.values())
    bodies = sum(len(signatures[name]) for name in wanted)
    print(f"{NAME}: {report['headers']} headers, {functions} inline functions declared, {bodies} of them with a placeholder body")


def check():
    checker = script("check-scaffold")
    failed = False
    with tempfile.TemporaryDirectory(prefix="spatial-") as scratch:
        as_framework(scratch)
        for arch in ("arm64", "x86_64"):
            problems, line = checker.check(NAME, arch, pathlib.Path(scratch) / "built")
            print(line)
            for problem in problems:
                print(f"  {problem}")
            failed |= bool(problems)
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    check() if "--check" in sys.argv[1:] else generate()
