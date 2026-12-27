#!/usr/bin/env python3
"""Writes a placeholder body for every function that Core Graphics exports and
Frameworks/CoreGraphics/Sources does not define yet.

Usage: Scripts/coregraphics-placeholders.py BUILT_LIBRARY

Reads the declarations of Frameworks/CoreGraphics/include, the exports of the
SDK's .tbd, and what the framework built from these sources exports, and writes
Sources/Placeholders.m, whose functions each stop the program. What the file
has already doesn't count as defined, so the placeholders shrink as functions
are written. A constant that is missing is named, and not written. Needs a Mac
with Xcode.
"""
import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DIRECTORY = ROOT / "Frameworks" / "CoreGraphics"
OUTPUT = DIRECTORY / "Sources" / "Placeholders.m"


def run(*command, **options):
    return subprocess.run(command, text=True, stdout=subprocess.PIPE, check=True, **options).stdout


def declared():
    """The functions and the constants of the headers, by name: a function's result and parameters, or None."""
    text = run("xcrun", "clang", "-target", "arm64-apple-macos26.0", "-x", "objective-c", "-w", "-fsyntax-only",
               "-I", str(DIRECTORY / "include"), "-Xclang", "-ast-dump=json", "-", input="#import <CoreGraphics/CoreGraphics.h>\n")
    found = {}
    for node in json.loads(text)["inner"]:
        name = node.get("name", "")
        if not re.match(r"k?CG", name) or node.get("storageClass") == "static":
            continue
        if node["kind"] == "VarDecl":
            found[name] = None
        elif node["kind"] == "FunctionDecl":
            whole = node["type"]["qualType"]
            parameters = [(p["type"]["qualType"], p.get("name", "")) for p in node.get("inner", []) if p["kind"] == "ParmVarDecl"]
            found[name] = whole[:whole.index("(")].strip(), parameters
    return found


def spelled(type_text, name):
    """A parameter, whose name is inside a type with a block or a pointer to a function."""
    inside = re.match(r"^(.*?\((?:\*|\^)[^()]*)\)(\(.*\).*)$", type_text)
    if inside:
        return "%s %s)%s" % (inside[1], name, inside[2])
    array = re.match(r"^(.*?)\s*((?:\[[^\]]*\])+)$", type_text)
    return "%s %s%s" % (array[1], name, array[2]) if array else "%s %s" % (type_text, name)


def exported(library):
    lines = run("xcrun", "llvm-nm", "-gU", "-P", library).splitlines()
    return {line.split()[0][1:] for line in lines if line.startswith("_")}


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    sdk = run("xcrun", "--sdk", "macosx", "--show-sdk-path").strip()
    stub = pathlib.Path(sdk, "System/Library/Frameworks/CoreGraphics.framework/CoreGraphics.tbd").read_text()
    wanted = {name[1:] for name in re.findall(r"\b_\w+", stub)}
    before = set(re.findall(r"^\S.*?\b(CG\w+)\(.*Stop\(__func__\)", OUTPUT.read_text(), re.M)) if OUTPUT.exists() else set()
    have = exported(sys.argv[1]) - before
    missing = {name: what for name, what in declared().items() if name in wanted and name not in have}
    lines = ["// Placeholder bodies for what Core Graphics declares and this repository has not written yet.",
             "// Written by Scripts/coregraphics-placeholders.py.", "#import <CoreGraphics/CoreGraphics.h>", "",
             "#include <stdio.h>", "#include <stdlib.h>", "",
             "__attribute__((noreturn)) static void Stop(const char *name) {",
             '    fprintf(stderr, "CoreGraphics: %s is not implemented\\n", name);', "    abort();", "}", ""]
    for name, what in sorted(missing.items()):
        if what is None:
            print("constant not here: " + name, file=sys.stderr)
            continue
        result, parameters = what
        lines.append("%s %s(%s) { Stop(__func__); }" % (
            result, name, ", ".join(spelled(t, n or "argument%d" % i) for i, (t, n) in enumerate(parameters)) or "void"))
    OUTPUT.write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()
