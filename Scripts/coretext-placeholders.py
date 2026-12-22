#!/usr/bin/env python3
"""Writes CoreText's constants, and a placeholder body for every documented
function that Frameworks/CoreText/Sources does not define yet.

Usage: Scripts/coretext-placeholders.py

Reads the declarations of Frameworks/CoreText/include, which match the SDK's
(Scripts/abi-inventory checks them), and the exports of the SDK's .tbd, for
macOS and for iOS, and writes

  Sources/Placeholders.m   functions, each of which stops the program
  Sources/Constants.m      exported strings, with the values the installed
                           library holds

A function counts as defined when a Swift file exports it with @c, or a C or
Objective-C file defines it. Every run starts again from the headers, so the
placeholders shrink as implementations land. Needs a Mac with Xcode.
"""
import ctypes as c
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "Scripts" / "abi-inventory"))
from abi import declarations, libclang as L, manifest, sdk  # noqa: E402

FRAMEWORK = "CoreText"
DIRECTORY = ROOT / "Frameworks" / FRAMEWORK
SOURCES = DIRECTORY / "Sources"
STUBS = SOURCES / "Placeholders.m"
DATA = SOURCES / "Constants.m"
INSTALLED = "/System/Library/Frameworks/CoreText.framework/CoreText"
# The platforms. The Mac's library exports what only iOS's headers declare too.
MAC, PHONE = "arm64-macos", "arm64-ios"

lib = L.library()
for name, result, arguments in (
        ("clang_getTypeSpelling", L.String, [L.Type]),
        ("clang_getCursorResultType", L.Type, [L.Cursor]),
        ("clang_Cursor_getNumArguments", c.c_int, [L.Cursor]),
        ("clang_Cursor_getArgument", L.Cursor, [L.Cursor, c.c_uint])):
    getattr(lib, name).restype, getattr(lib, name).argtypes = result, arguments


def declare(type_text, name):
    """A declaration of `name` with a type: blocks and arrays have the name inside."""
    inside = re.match(r"^(.*?\((?:\*|\^)[^()]*)\)(\(.*\).*)$", type_text)
    if inside:
        return f"{inside[1]} {name}){inside[2]}"
    array = re.match(r"^(.*?)\s*((?:\[[^\]]*\])+)$", type_text)
    if array:
        return f"{array[1]} {name}{array[2]}"
    return f"{type_text} {name}"


def signature(cursor):
    """A function's declaration, without its attributes."""
    def spelled(type_):
        return L.text(lib.clang_getTypeSpelling(type_))
    parameters = []
    for index in range(lib.clang_Cursor_getNumArguments(cursor)):
        argument = lib.clang_Cursor_getArgument(cursor, index)
        parameters.append(declare(spelled(lib.clang_getCursorType(argument)), L.spelling(argument)))
    return declare(spelled(lib.clang_getCursorResultType(cursor)),
                   f"{L.spelling(cursor)}({', '.join(parameters) or 'void'})")


def signatures(target):
    """Every function our headers declare for a target, by name."""
    arguments = ["-x", "objective-c", "-fobjc-arc", "-fblocks", "-w", "-resource-dir", L.resource_directory(),
                 *sdk.TARGETS[target].clang_arguments(), "-I", str(DIRECTORY / "include")]
    index, unit, found = lib.clang_createIndex(0, 0), c.c_void_p(), {}
    with tempfile.TemporaryDirectory(prefix="coretext-placeholders-") as scratch:
        path = pathlib.Path(scratch) / "scan.m"
        path.write_text("#import <CoreText/CoreText.h>\n")
        array = (c.c_char_p * len(arguments))(*[a.encode() for a in arguments])
        status = lib.clang_parseTranslationUnit2(index, str(path).encode(), array, len(array), None, 0, 0x40, c.byref(unit))
        if status:
            raise SystemExit(f"libclang could not parse CoreText's headers ({status})")

    def walk(cursor):
        for child in L.children(cursor):
            if child.kind == declarations.LINKAGE:
                walk(child)
            elif child.kind == declarations.FUNCTION and re.match(r"CT[A-Z]", L.spelling(child)):
                found.setdefault(L.spelling(child), signature(child))

    walk(lib.clang_getTranslationUnitCursor(unit))
    return found


def defined(names):
    """The names our own sources define."""
    found = set()
    for path in SOURCES.rglob("*"):
        if path in (STUBS, DATA) or path.suffix not in (".swift", ".m", ".c"):
            continue
        text = re.sub(r"/\*.*?\*/|//[^\n]*", "", path.read_text(), flags=re.S)
        if path.suffix == ".swift":
            found |= set(re.findall(r"@c\(\s*(\w+)\s*\)", text))
            found |= set(re.findall(r"@c\s+@implementation\s+(?:public\s+)?func\s+(\w+)", text))
        else:
            found |= {name for name in names if re.search(rf"\b{name}\s*\([^;{{]*\)\s*\{{", text)}
    return found & set(names)


def values(names):
    """What the installed library's string constants hold, read through dlsym."""
    probe = ["#include <CoreFoundation/CoreFoundation.h>", "#include <dlfcn.h>", "#include <stdio.h>", "int main(void) {",
             f"  void *library = dlopen(\"{INSTALLED}\", RTLD_NOW); CFStringRef *p; char text[512];"]
    for name in names:
        probe.append(f"  if ((p = dlsym(library, \"{name}\")) && CFStringGetCString(*p, text, sizeof text, kCFStringEncodingUTF8))"
                     f" printf(\"{name} %s\\n\", text);")
    with tempfile.TemporaryDirectory(prefix="coretext-probe-") as scratch:
        source, binary = pathlib.Path(scratch) / "probe.c", pathlib.Path(scratch) / "probe"
        source.write_text("\n".join(probe + ["  return 0; }"]) + "\n")
        subprocess.run(["xcrun", "clang", "-framework", "CoreFoundation", str(source), "-o", str(binary)], check=True)
        output = subprocess.run([str(binary)], check=True, capture_output=True, text=True).stdout
    return dict(line.split(" ", 1) for line in output.splitlines())


def sections(by_target, line):
    """Lines for the names of both platforms, then for those of the Mac alone."""
    text = [line(name) for name in sorted(by_target[PHONE])]
    alone = sorted(by_target[MAC] - by_target[PHONE])
    if alone:
        text += ["", "#if !TARGET_OS_IPHONE", *map(line, alone), "#endif"]
    return text


def main():
    functions, data, spelled = {}, {}, {}
    for target in (MAC, PHONE):
        scanned = manifest.build(FRAMEWORK, target, include_swift=False)
        exported = {key.split(" ", 1)[1]: entry["kind"] for key, entry in scanned["declarations"].items()
                    if entry["kind"] in ("function", "data") and entry["symbol"] in scanned["exports"]}
        functions[target] = {name for name, kind in exported.items() if kind == "function"}
        data[target] = {name for name, kind in exported.items() if kind == "data"}
        spelled.update(signatures(target))
    documented = functions[MAC] | functions[PHONE]
    ours = defined(documented)
    missing = {target: names - ours for target, names in functions.items()}
    STUBS.write_text("\n".join([
        "// Placeholder bodies for the Core Text functions not written yet.",
        "// Written by Scripts/coretext-placeholders.py: do not edit.",
        "#import <CoreText/CoreText.h>", "#include <stdio.h>", "#include <stdlib.h>", "",
        "__attribute__((noreturn, unused)) static void placeholder(const char *name) {",
        "    fprintf(stderr, \"CoreText: %s is not implemented\\n\", name);", "    abort();", "}", "",
        *sections(missing, lambda name: f"{spelled[name]} {{ placeholder(__func__); }}")]).rstrip() + "\n")
    held = values(sorted(data[MAC] | data[PHONE]))
    absent = (data[MAC] | data[PHONE]) - set(held)
    if absent:
        raise SystemExit(f"not in the installed library: {', '.join(sorted(absent))}")
    DATA.write_text("\n".join([
        "// Core Text's exported strings, with the values the installed library holds.",
        "// Written by Scripts/coretext-placeholders.py: do not edit.",
        "#import <CoreText/CoreText.h>", "",
        *sections(data, lambda name: f"const CFStringRef {name} = CFSTR(\"{held[name]}\");")]) + "\n")
    print(f"{len(documented)} functions, {len(ours)} written, {len(documented - ours)} placeholders; {len(held)} constants")


if __name__ == "__main__":
    main()
