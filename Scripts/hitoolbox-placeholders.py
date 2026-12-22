#!/usr/bin/env python3
"""Writes HIToolbox's placeholders: a body for every documented export of the
SDK's HIToolbox that Frameworks/HIToolbox/Sources does not define yet.

Usage: Scripts/hitoolbox-placeholders.py [--target arm64-macos]

Reads the SDK's HIToolbox declarations (never its comments) through
Scripts/abi-inventory's libclang helpers and its exports from the .tbd, and
writes

  Sources/Placeholders.c      functions: those that return an OSStatus or an
                              OSErr return unimpErr, the rest stop the program
  Sources/PlaceholderData.c   exported data, with the values the installed
                              library holds

A function or constant counts as defined when a C file of Sources defines it,
or a Swift file exports it with @c or @_cdecl. Objective-C files, and Swift
files wholly inside `#if os(macOS)` or `#if canImport(Darwin)`, are built on
Apple platforms only: what only they define gets a placeholder elsewhere, so
the C interface is complete on every platform. Every run starts again from the
SDK, so the output shrinks as implementations land. Needs a Mac with Xcode.
"""
import argparse
import ctypes as c
import pathlib
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "Scripts" / "abi-inventory"))
from abi import declarations, libclang as L, manifest, sdk  # noqa: E402

FRAMEWORK = "HIToolbox"
SOURCES = ROOT / "Frameworks" / FRAMEWORK / "Sources"
STUBS = SOURCES / "Placeholders.c"
DATA = SOURCES / "PlaceholderData.c"
GENERATED = {STUBS.name, DATA.name}
# Where the installed library is, for reading the values of its constants.
INSTALLED = "/System/Library/Frameworks/Carbon.framework/Frameworks/HIToolbox.framework/HIToolbox"
STATUS_TYPES = ("OSStatus", "OSErr")
# HIToolbox exists on macOS only among Apple's platforms; elsewhere the C interface builds without an SDK.
GUARD = "#if defined(__APPLE__)\n#include <TargetConditionals.h>\n#endif\n#if !defined(__APPLE__) || TARGET_OS_OSX"

lib = L.library()
lib.clang_getCursorPrintingPolicy.restype = c.c_void_p
lib.clang_getCursorPrintingPolicy.argtypes = [L.Cursor]
lib.clang_getTypeSpelling.restype = L.String
lib.clang_getTypeSpelling.argtypes = [L.Type]
lib.clang_getCursorResultType.restype = L.Type
lib.clang_getCursorResultType.argtypes = [L.Cursor]
lib.clang_getCanonicalType.restype = L.Type
lib.clang_getCanonicalType.argtypes = [L.Type]
lib.clang_Cursor_getNumArguments.restype = c.c_int
lib.clang_Cursor_getNumArguments.argtypes = [L.Cursor]
lib.clang_Cursor_getArgument.restype = L.Cursor
lib.clang_Cursor_getArgument.argtypes = [L.Cursor, c.c_uint]
lib.clang_isFunctionTypeVariadic.restype = c.c_uint
lib.clang_isFunctionTypeVariadic.argtypes = [L.Type]


def spelling(type_):
    return L.text(lib.clang_getTypeSpelling(type_))


def declare(type_text, name):
    """A declaration of `name` with the spelled type: function pointers and
    arrays put the name inside the type."""
    m = re.match(r"^(.*\((?:\*|\^)[^)]*?)\)(\(.*\).*)$", type_text)
    if m:
        return f"{m.group(1)}{name}){m.group(2)}"
    m = re.match(r"^(.*?)\s*((?:\[[^\]]*\])+)$", type_text)
    if m:
        return f"{m.group(1)} {name}{m.group(2)}"
    return type_text + ("" if type_text.endswith("*") else " ") + name


def sdk_cursors(target):
    """The SDK's HIToolbox functions and variables by name, from its headers."""
    directory = sdk.framework_directory(target, FRAMEWORK)
    headers = directory / "Headers"
    names = declarations.headers_in(headers)
    source = "".join(f"#import <{FRAMEWORK}/{h}>\n" for h in sorted(names, key=lambda h: (h != f"{FRAMEWORK}.h", h)))
    arguments = ["-x", "objective-c", "-fobjc-arc", "-fblocks", "-w", "-resource-dir",
                 L.resource_directory(), *target.clang_arguments(), "-F", str(directory.parent)]
    index = lib.clang_createIndex(0, 0)
    unit = c.c_void_p()
    with tempfile.TemporaryDirectory(prefix="hitoolbox-placeholders-") as scratch:
        path = pathlib.Path(scratch) / "scan.m"
        path.write_text(source)
        array = (c.c_char_p * len(arguments))(*[a.encode() for a in arguments])
        status = lib.clang_parseTranslationUnit2(index, str(path).encode(), array, len(array),
                                                 None, 0, 0x40, c.byref(unit))
        if status:
            raise SystemExit(f"libclang could not parse the SDK's {FRAMEWORK} headers ({status})")
    prefix = str(headers.resolve()) + "/"
    found = {}

    def walk(cursor):
        for child in L.children(cursor):
            if child.kind == declarations.LINKAGE:
                walk(child)
            elif child.kind in (declarations.FUNCTION, declarations.VARIABLE):
                file = L.filename(child)
                if file and str(pathlib.Path(file).resolve()).startswith(prefix):
                    found.setdefault(L.spelling(child), child)

    walk(lib.clang_getTranslationUnitCursor(unit))
    return found


def apple_only(path, text):
    """Whether a source file is built on Apple platforms only."""
    if path.suffix == ".m":
        return True
    if path.suffix != ".swift":
        return False
    lines = [line.strip() for line in text.splitlines() if line.strip() and not line.strip().startswith("//")]
    return bool(lines) and re.match(r"#if (os\(macOS\)|canImport\(Darwin\))$", lines[0]) is not None \
        and lines[-1] == "#endif"


def defined_names(documented):
    """The documented names our sources define: {name: True when on every platform}."""
    found = {}
    for path in sorted(SOURCES.rglob("*")):
        if path.name in GENERATED or path.suffix not in (".swift", ".c", ".m"):
            continue
        text = path.read_text()
        everywhere = not apple_only(path, text)
        if path.suffix == ".swift":
            names = set(re.findall(r"@c\(\s*\"?(\w+)\"?\s*\)", text))
            names |= set(re.findall(r"@_cdecl\(\s*\"(\w+)\"\s*\)", text))
        else:
            body = re.sub(r"/\*.*?\*/|//[^\n]*", "", text, flags=re.S)
            names = set()
            for name in documented:
                function = rf"\b{name}\s*\([^;{{]*\)\s*\{{"
                data = rf"^[ \t]*(?!extern\b)[\w \t\*]*\b{name}\s*(=|__asm__|;)"
                if re.search(function, body) or re.search(data, body, re.M):
                    names.add(name)
        for name in names & set(documented):
            found[name] = found.get(name, False) or everywhere
    return found


def function_stub(cursor):
    name = L.spelling(cursor)
    result = spelling(lib.clang_getCursorResultType(cursor))
    count = lib.clang_Cursor_getNumArguments(cursor)
    parameters = []
    for index in range(count):
        argument = lib.clang_Cursor_getArgument(cursor, index)
        parameters.append(declare(spelling(lib.clang_getCursorType(argument)),
                                  L.spelling(argument) or f"argument{index}"))
    if lib.clang_isFunctionTypeVariadic(lib.clang_getCursorType(cursor)):
        parameters.append("...")
    signature = declare(result, f"{name}({', '.join(parameters) or 'void'})")
    if result in STATUS_TYPES:
        body = "return unimplemented;"
    else:
        body = "HIToolboxPlaceholder(__func__);"
    return f"{signature} {{ {body} }}\n"


def data_kind(cursor):
    canonical = spelling(lib.clang_getCanonicalType(lib.clang_getCursorType(cursor)))
    if "__CFString" in canonical or "NSString" in canonical:
        return "string"
    if canonical in ("const float", "float", "const double", "double"):
        return "number"
    if canonical in ("const HIViewID", "const struct HIViewID", "HIViewID") or "ControlID" in canonical:
        return "viewid"
    raise SystemExit(f"{L.spelling(cursor)}: no placeholder for data of type {canonical}")


def observed_values(names):
    """Reads each constant from the installed library through dlsym: its public interface."""
    probe = ["#include <CoreFoundation/CoreFoundation.h>", "#include <dlfcn.h>", "#include <stdio.h>",
             "#include <stdint.h>",
             "static void string(const char *name, CFStringRef value) {",
             "  char buffer[1024]; printf(\"%s string \", name);",
             "  if (value && CFStringGetCString(value, buffer, sizeof buffer, kCFStringEncodingUTF8))",
             "    for (const char *p = buffer; *p; p++) printf(\"%02x\", (unsigned char)*p);",
             "  printf(\"\\n\"); }",
             "int main(void) {",
             f"  void *library = dlopen(\"{INSTALLED}\", RTLD_NOW); void *p;",
             "  if (!library) return 1;"]
    for name, kind in sorted(names.items()):
        probe.append(f'  p = dlsym(library, "{name}");')
        if kind == "string":
            probe.append(f'  if (p) string("{name}", *(CFStringRef *)p);')
        elif kind == "number":
            probe.append(f'  if (p) printf("{name} number %.9g\\n", (double)*(float *)p);')
        else:
            probe.append(f'  if (p) printf("{name} viewid %u %d\\n", ((uint32_t *)p)[0], ((int32_t *)p)[1]);')
    probe.append("  return 0; }")
    with tempfile.TemporaryDirectory(prefix="hitoolbox-probe-") as scratch:
        source = pathlib.Path(scratch) / "probe.c"
        source.write_text("\n".join(probe) + "\n")
        binary = pathlib.Path(scratch) / "probe"
        subprocess.run(["xcrun", "clang", "-framework", "CoreFoundation", str(source), "-o", str(binary)], check=True)
        output = subprocess.run([str(binary)], check=True, capture_output=True, text=True).stdout
    values = {}
    for line in output.splitlines():
        name, kind, *rest = line.split(" ")
        if kind == "string":
            values[name] = bytes.fromhex(rest[0] if rest else "").decode("utf-8")
        elif kind == "number":
            values[name] = rest[0]
        else:
            values[name] = (int(rest[0]), int(rest[1]))
    return values


def c_string(value):
    out = []
    for ch in value:
        if ch in "\\\"":
            out.append("\\" + ch)
        elif 0x20 <= ord(ch) < 0x7F:
            out.append(ch)
        else:
            out.extend(f"\\x{b:02x}\"\"" for b in ch.encode("utf-8"))
    return "\"" + "".join(out) + "\""


def four_char(value):
    text = value.to_bytes(4, "big")
    if all(0x20 <= b < 0x7F and b not in (0x27, 0x5C) for b in text):
        return f"'{text.decode('ascii')}'"
    return hex(value)


def write_data(cursors, names, elsewhere_only):
    kinds = {name: data_kind(cursors[name]) for name in names}
    values = observed_values(kinds)
    apple, portable, constructor, common = [], [], [], []
    for name in sorted(names):
        if name not in values:
            raise SystemExit(f"{name}: not found in the installed library")
        kind, value = kinds[name], values[name]
        objc = "NSString" in spelling(lib.clang_getCursorType(cursors[name]))
        if kind == "string":
            text = c_string(value)
            if name not in elsewhere_only:
                qualifier = "" if objc else "const "
                apple.append(f"{qualifier}CFStringRef {name} = CFSTR({text});")
            portable.append(f"CFStringRef HIToolboxData_{name} __asm__(\"{name}\");")
            constructor.append(f"    HIToolboxData_{name} = CFSTR({text});")
        else:
            if kind == "number":
                line = f"const float {name} = {value}f;" if "." in value or "e" in value else f"const float {name} = {value}.0f;"
            else:
                type_name = spelling(lib.clang_getCursorType(cursors[name])).replace("const ", "")
                line = f"const {type_name} {name} = {{ {four_char(value[0])}, {value[1]} }};"
            (common if name not in elsewhere_only else portable).append(line)
    lines = ["// Exported data of HIToolbox, with the values the installed library holds.",
             "// Written by Scripts/hitoolbox-placeholders.py: do not edit.",
             GUARD, "#include <HIToolbox/HIToolbox.h>", ""]
    lines += common + [""]
    lines += ["#if defined(__APPLE__)"] + apple
    lines += ["#else", "// Core Foundation's constant strings are made at load time off Apple platforms."]
    lines += portable
    if constructor:
        lines += ["", "__attribute__((constructor)) static void HIToolboxPlaceholderData(void) {"]
        lines += constructor + ["}"]
    lines += ["#endif", "#endif"]
    DATA.write_text("\n".join(lines) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--target", default="arm64-macos", choices=[t for t in sdk.TARGETS if t.endswith("macos")])
    args = parser.parse_args()
    target = sdk.TARGETS[args.target]
    scanned = manifest.build(FRAMEWORK, args.target, include_swift=False)
    exports = set(scanned["exports"])
    documented = {key.split(" ", 1)[1]: entry for key, entry in scanned["declarations"].items()
                  if entry["kind"] in ("function", "data") and entry["symbol"] in exports}
    cursors = sdk_cursors(target)
    ours = defined_names(documented)
    missing = sorted(n for n in documented if n not in ours)
    elsewhere_only = {n for n, everywhere in ours.items() if not everywhere}

    functions = [n for n in missing + sorted(elsewhere_only) if documented[n]["kind"] == "function"]
    data = [n for n in missing + sorted(elsewhere_only) if documented[n]["kind"] == "data"]
    apple = [function_stub(cursors[n]) for n in sorted(functions) if n not in elsewhere_only]
    portable = [function_stub(cursors[n]) for n in sorted(functions) if n in elsewhere_only]
    text = ["// Placeholder bodies for the HIToolbox functions not written yet.",
            "// Written by Scripts/hitoolbox-placeholders.py: do not edit.",
            GUARD, "#include <HIToolbox/HIToolbox.h>", "#include <stdio.h>", "#include <stdlib.h>", "",
            "/// unimpErr: what a routine that is not implemented returns.",
            "static const OSStatus unimplemented = -4;", "",
            "__attribute__((noreturn)) static void HIToolboxPlaceholder(const char *name) {",
            "    fprintf(stderr, \"HIToolbox: %s is not implemented\\n\", name);",
            "    abort();",
            "}", ""]
    text += apple
    if portable:
        text += ["", "#if !defined(__APPLE__)", "// Written for Apple platforms only so far."] + portable + ["#endif"]
    text += ["#endif"]
    STUBS.write_text("\n".join(t.rstrip("\n") for t in text) + "\n")
    write_data(cursors, data, elsewhere_only)
    print(f"{len(documented)} documented exports; {len(ours)} written "
          f"({len(elsewhere_only)} on Apple platforms only); "
          f"{len(functions)} function and {len(data)} data placeholders")


if __name__ == "__main__":
    main()
