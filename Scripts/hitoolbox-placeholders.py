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
the C interface is complete on every platform. Files for macOS and 32-bit
Linux leave placeholders for 64-bit Linux. The 32-bit exports that the shared
Graphite library defines (LOWER_LIBRARY) get none. Every run starts again from the
SDK, so the output shrinks as implementations land. Needs a Mac with Xcode.
"""
import argparse
import os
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


def without_64_bit_linux(path, text):
    """Whether a Swift file is built for macOS and 32-bit Linux, and not 64-bit Linux."""
    return path.suffix == ".swift" and text.startswith("#if os(macOS) || !canImport(Darwin) && !_pointerBitWidth(_64)\n")


def names_without_64_bit_linux():
    return {name for path in sorted(SOURCES.rglob("*.swift")) if without_64_bit_linux(path, path.read_text())
            for name in re.findall(r"@c\(\s*(\w+)\s*\)", path.read_text())}


def defined_names(documented):
    """The documented names our sources define: {name: True when on every platform}."""
    found = {}
    for path in sorted(SOURCES.rglob("*")):
        if path.name in GENERATED or path.suffix not in (".swift", ".c", ".m"):
            continue
        text = path.read_text()
        everywhere = not apple_only(path, text) and not without_64_bit_linux(path, text)
        if path.suffix == ".swift":
            names = set(re.findall(r"@c\(\s*\"?(\w+)\"?\s*\)", text))
            names |= set(re.findall(r"@_cdecl\(\s*\"(\w+)\"\s*\)", text))
        else:
            body = re.sub(r"/\*.*?\*/|//[^\n]*", "", text, flags=re.S)
            names = set()
            for name in documented:
                # The name may be in parentheses, to keep a macro off it.
                function = rf"\b{name}\)?\s*\([^;{{]*\)\s*\{{"
                data = rf"^[ \t]*(?!extern\b)[\w \t\*]*\b{name}\s*(=|__asm__|;)"
                if re.search(function, body) or re.search(data, body, re.M):
                    names.add(name)
        for name in names & set(documented):
            found[name] = found.get(name, False) or everywhere
    return found


def function_stub(cursor, shielded=False):
    """A placeholder definition; `shielded` puts the name in parentheses, so a
    function-like macro of the same name (a UPP helper) leaves it alone."""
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
    signature = declare(result, f"{f'({name})' if shielded else name}({', '.join(parameters) or 'void'})")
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
            constructor.append(f"    HIToolboxData_{name} = CFStringCreateWithCString(NULL, {text}, kCFStringEncodingUTF8);")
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
    lines += ["#else", "// Off Apple platforms the strings are made at load time. They aren't CFSTR's:",
              "// the portable Core Foundation's hold wrong flags on 32-bit big-endian",
              "// processors, where its C functions misread them."]
    lines += portable
    if constructor:
        lines += ["", "__attribute__((constructor)) static void HIToolboxPlaceholderData(void) {"]
        lines += constructor + ["}"]
    lines += ["#endif", "#endif"]
    DATA.write_text("\n".join(lines) + "\n")


# ---------------------------------------------------------------------------
# 32-bit Linux (i386 and ppc)
#
# The 32-bit HIToolbox exports far more than the 64-bit one: windows, menus,
# controls, dialogs, TextEdit and the rest of Carbon. Their names are read
# with nm from a 32-bit SDK's HIToolbox stub library on this machine, given
# with --export-stub or $HITOOLBOX_32_STUB; nothing from it is stored in the
# repository. Without one, the 32-bit files are left as they are. Their
# declarations are the current SDK's own, read with the headers parsed for
# i386, where the sections that 64-bit builds leave out are visible. What our
# headers declare, and every export of the 64-bit list above, is left out, so
# the output shrinks as the 32-bit groups move declarations into our headers
# and write bodies.

LEGACY_ROOT = ROOT / "Frameworks" / FRAMEWORK
LEGACY_STUB_VARIABLE = "HITOOLBOX_32_STUB"
LEGACY_TYPES = LEGACY_ROOT / "include" / FRAMEWORK / "HIToolboxPortableTypes32.h"
LEGACY_HEADER = LEGACY_ROOT / "include" / FRAMEWORK / "HIToolboxDeclared32.h"
LEGACY_STUBS = SOURCES / "Placeholders32.c"
LEGACY_DATA = SOURCES / "PlaceholderData32.c"
LEGACY_LAYOUT = LEGACY_ROOT / "Tests" / "Layout32.c"
GENERATED |= {LEGACY_STUBS.name, LEGACY_DATA.name}
LEGACY_GUARD = "#if !defined(__APPLE__) && !defined(__LP64__)"
# Exports of the 32-bit HIToolbox that the shared Graphite library, which the
# Linux library is built over and needs, defines itself: its QuickDraw's
# Palette Manager calls on windows. A program finds them through that library,
# and a placeholder here would take their place.
LOWER_LIBRARY = frozenset({"ActivatePalette", "AnimateEntry", "AnimatePalette", "DisposePalette", "GetPalette",
                           "NSetPalette", "SetPalette"})
# Parsed as a 32-bit Mac, the current SDK shows the 32-bit declarations.
LEGACY_TRIPLE = "i386-apple-macos10.13"
# What swift-corelibs-foundation's CFBase.h declares of MacTypes off Apple
# platforms: the rest of MacTypes is declared here.
CF_MACTYPES = {"Boolean", "UInt8", "SInt8", "UInt16", "SInt16", "UInt32", "SInt32", "UInt64", "SInt64",
               "OSStatus", "Float32", "Float64", "UniChar", "UniCharCount", "StringPtr", "ConstStringPtr",
               "Str255", "ConstStr255Param", "OSErr", "RegionCode", "LangCode", "ScriptCode",
               "FourCharCode", "OSType", "Byte", "SignedByte", "UTF32Char", "UTF16Char", "UTF8Char"}

for _name, (_result, _arguments) in {
    "getTypedefDeclUnderlyingType": (L.Type, [L.Cursor]),
    "getTypeDeclaration": (L.Cursor, [L.Type]),
    "getCursorReferenced": (L.Cursor, [L.Cursor]),
    "getCursorDefinition": (L.Cursor, [L.Cursor]),
    "isCursorDefinition": (c.c_uint, [L.Cursor]),
    "Cursor_isNull": (c.c_int, [L.Cursor]),
    "Cursor_isAnonymous": (c.c_uint, [L.Cursor]),
    "getEnumDeclIntegerType": (L.Type, [L.Cursor]),
    "getEnumConstantDeclUnsignedValue": (c.c_ulonglong, [L.Cursor]),
    "Type_getNamedType": (L.Type, [L.Type]),
    "getPointeeType": (L.Type, [L.Type]),
    "getArrayElementType": (L.Type, [L.Type]),
    "Type_getSizeOf": (c.c_longlong, [L.Type]),
    "Type_getAlignOf": (c.c_longlong, [L.Type]),
    "Type_getOffsetOf": (c.c_longlong, [L.Type, c.c_char_p]),
}.items():
    getattr(lib, "clang_" + _name).restype = _result
    getattr(lib, "clang_" + _name).argtypes = _arguments

TYPE_REF = 43
ELABORATED, RECORD, ENUM_TYPE = 119, 105, 106


def parse(source, arguments):
    """Every top-level declaration of a C translation unit, in order."""
    index = lib.clang_createIndex(0, 0)
    unit = c.c_void_p()
    with tempfile.TemporaryDirectory(prefix="hitoolbox-placeholders-") as scratch:
        path = pathlib.Path(scratch) / "scan.c"
        path.write_text(source)
        arguments = ["-x", "c", "-std=gnu11", "-w", "-resource-dir", L.resource_directory(), *arguments]
        array = (c.c_char_p * len(arguments))(*[a.encode() for a in arguments])
        status = lib.clang_parseTranslationUnit2(index, str(path).encode(), array, len(array),
                                                 None, 0, 0x40, c.byref(unit))
        if status:
            raise SystemExit(f"libclang could not parse {FRAMEWORK}'s 32-bit headers ({status})")
    for number in range(lib.clang_getNumDiagnostics(unit)):
        diagnostic = lib.clang_getDiagnostic(unit, number)
        if lib.clang_getDiagnosticSeverity(diagnostic) >= 3:
            raise SystemExit(L.text(lib.clang_formatDiagnostic(diagnostic, 1)))
    found = []

    def walk(cursor):
        for child in L.children(cursor):
            if child.kind == declarations.LINKAGE:
                walk(child)
            else:
                found.append(child)

    walk(lib.clang_getTranslationUnitCursor(unit))
    return unit, found


def anonymous(cursor):
    name = L.spelling(cursor)
    return not name or "(" in name


def location(cursor):
    handle, line, column, offset = c.c_void_p(), c.c_uint(), c.c_uint(), c.c_uint()
    lib.clang_getExpansionLocation(lib.clang_getCursorLocation(cursor), c.byref(handle),
                                   c.byref(line), c.byref(column), c.byref(offset))
    file = L.text(lib.clang_getFileName(handle)) if handle else ""
    return (str(pathlib.Path(file).resolve()) if file else "", offset.value)


def key(cursor):
    return (cursor.kind, L.spelling(cursor)) + location(cursor)


def names_of(cursors):
    """Ordinary identifiers and tags a list of declarations declares."""
    identifiers, tags = set(), set()
    for cursor in cursors:
        name = L.spelling(cursor)
        if cursor.kind in (declarations.STRUCT, declarations.UNION, declarations.ENUM):
            if not anonymous(cursor):
                tags.add(name)
            if cursor.kind == declarations.ENUM:
                identifiers |= {L.spelling(e) for e in L.children(cursor) if e.kind == declarations.ENUMERATOR}
        elif cursor.kind in (declarations.TYPEDEF, declarations.FUNCTION, declarations.VARIABLE):
            identifiers.add(name)
    return identifiers, tags


def portable_names():
    """What HIToolboxPortableTypes.h declares, read from its text."""
    text = (LEGACY_ROOT / "include" / FRAMEWORK / "HIToolboxPortableTypes.h").read_text()
    text = re.sub(r"/\*.*?\*/|//[^\n]*", "", text, flags=re.S)
    identifiers = set(re.findall(r"\(\s*\*\s*(\w+)\s*\)\s*\(", text))
    identifiers |= set(re.findall(r"typedef[^;(]*?\b(\w+)\s*(?:\[[^\]]*\])*\s*;", text))
    tags = set(re.findall(r"\b(?:struct|union|enum)\s+(\w+)\s*[{;]", text))
    return identifiers, tags


class Writer:
    """Turns declarations into C text, naming only what they declare."""

    def __init__(self):
        self.lines = []

    def record_body(self, cursor, indent):
        members = []
        pending = None
        for child in L.children(cursor):
            if child.kind in (declarations.STRUCT, declarations.UNION) and anonymous(child):
                pending = child
                continue
            if child.kind != declarations.FIELD:
                continue
            type_ = lib.clang_getCursorType(child)
            target = lib.clang_getTypeDeclaration(lib.clang_Type_getNamedType(type_))
            name = L.spelling(child)
            if pending is not None and not lib.clang_Cursor_isNull(target) and anonymous(target):
                tag = "union" if target.kind == declarations.UNION else "struct"
                inner = self.record_body(target, indent + "    ")
                members.append(f"{indent}    {tag} {{\n{inner}{indent}    }} {name};\n")
                pending = None
                continue
            width = lib.clang_getFieldDeclBitWidth(child)
            text = declare(spelling(type_), name)
            members.append(f"{indent}    {text}{f' : {width}' if width >= 0 else ''};\n")
        return "".join(members)

    def enum_body(self, cursor, skip=frozenset()):
        unsigned = spelling(lib.clang_getCanonicalType(lib.clang_getEnumDeclIntegerType(cursor))).startswith("unsigned")
        items = []
        for child in L.children(cursor):
            if child.kind != declarations.ENUMERATOR or L.spelling(child) in skip:
                continue
            value = (lib.clang_getEnumConstantDeclUnsignedValue(child) if unsigned
                     else lib.clang_getEnumConstantDeclValue(child))
            text = four_char(value) if 0x20202020 <= value <= 0x7E7E7E7E else str(value)
            if value > 0x7FFFFFFF:
                text = f"{value}u" if value <= 0xFFFFFFFF else f"{value}ull"
            items.append(f"    {L.spelling(child)} = {text},\n")
        return "".join(items)

    @staticmethod
    def packed(record, text):
        """The record's text, inside the packing its 32-bit layout has: Carbon's
        records are mostly two-byte aligned, as on the 68000."""
        alignment = lib.clang_Type_getAlignOf(lib.clang_getCursorType(record))
        natural = max([lib.clang_Type_getAlignOf(lib.clang_getCursorType(field))
                       for field in L.children(record) if field.kind == declarations.FIELD] or [1])
        if alignment <= 0 or alignment >= natural:
            return text
        return f"#pragma pack(push, {alignment})\n{text}#pragma pack(pop)\n"

    def emit(self, cursor, skip=frozenset()):
        """C text for a declaration, or None for nothing to declare."""
        name = L.spelling(cursor)
        kind = cursor.kind
        if kind in (declarations.STRUCT, declarations.UNION):
            if anonymous(cursor):
                return None
            tag = "union" if kind == declarations.UNION else "struct"
            if not lib.clang_isCursorDefinition(cursor):
                return f"{tag} {name};\n"
            return self.packed(cursor, f"{tag} {name} {{\n{self.record_body(cursor, '')}}};\n")
        if kind == declarations.ENUM:
            body = self.enum_body(cursor, skip)
            if not body:
                return None
            return f"enum{'' if anonymous(cursor) else ' ' + name} {{\n{body}}};\n"
        if kind == declarations.TYPEDEF:
            underlying = lib.clang_getTypedefDeclUnderlyingType(cursor)
            target = lib.clang_getTypeDeclaration(lib.clang_Type_getNamedType(underlying))
            if not lib.clang_Cursor_isNull(target) and target.kind == declarations.ENUM:
                integer = spelling(lib.clang_getEnumDeclIntegerType(target))
                body = self.enum_body(target, skip) if anonymous(target) else ""
                enum = f"enum {{\n{body}}};\n" if body else ""
                return f"{enum}typedef {integer} {name};\n"
            if not lib.clang_Cursor_isNull(target) and anonymous(target) and \
                    target.kind in (declarations.STRUCT, declarations.UNION):
                tag = "union" if target.kind == declarations.UNION else "struct"
                return self.packed(target, f"typedef {tag} {{\n{self.record_body(target, '')}}} {name};\n")
            return f"typedef {declare(spelling(underlying), name)};\n"
        if kind == declarations.FUNCTION:
            if lib.clang_Cursor_isFunctionInlined(cursor):
                return None
            return "extern " + function_stub(cursor, shielded=True).split(" {", 1)[0] + ";\n"
        if kind == declarations.VARIABLE:
            return f"extern {declare(spelling(lib.clang_getCursorType(cursor)), name)};\n"
        return None


def references(cursor):
    """The declarations a declaration names, through its types."""
    found = []

    def visit(child, _parent, _data):
        if child.kind == TYPE_REF:
            referenced = lib.clang_getCursorReferenced(child)
            if not lib.clang_Cursor_isNull(referenced):
                copy = L.Cursor()
                c.pointer(copy)[0] = referenced
                found.append(copy)
        return 2  # recurse

    lib.clang_visitChildren(cursor, L.Visitor(visit), None)
    return found


def legacy_exports(stub):
    """The 32-bit exports of a 32-bit SDK's stub library, {name: "T" for a
    function, "D" for data}: the names its i386 and ppc slices export, less
    the static linker's own `$ld$` directives, which are not symbols a
    program binds to."""
    found = {}
    for arch, flag in (("i386", ["-arch", "i386"]), ("ppc", ["-arch", "all"])):
        output = subprocess.run(["nm", "-gU", *flag, str(stub)], check=True, capture_output=True,
                                text=True).stdout
        names = set()
        for line in output.splitlines():
            if arch == "ppc" and "for architecture" in line:
                break
            fields = line.split()
            if len(fields) == 3 and fields[2].startswith("_") and not fields[2].startswith("$ld$"):
                names.add(("T" if fields[1] == "T" else "D", fields[2][1:]))
        found[arch] = names
    if found["i386"] != found["ppc"]:
        raise SystemExit("the i386 and ppc export lists differ: keep them apart")
    return {name: kind for kind, name in found["i386"]}


def legacy(documented, defined, exports):
    """Writes the 32-bit declarations, placeholders and layout checks."""
    sdk_target = sdk.TARGETS["x86_64-macos"]
    headers_dir = sdk.framework_directory(sdk_target, FRAMEWORK)
    sdk_headers = str((headers_dir / "Headers").resolve()) + "/"
    names = declarations.headers_in(headers_dir / "Headers")
    arguments = ["-target", LEGACY_TRIPLE, "-isysroot", str(sdk_target.sdk), "-F", str(headers_dir.parent)]
    source = "".join(f"#include <{FRAMEWORK}/{h}>\n" for h in sorted(names, key=lambda h: (h != f"{FRAMEWORK}.h", h)))
    _, sdk_cursors_ = parse(source, arguments)
    # Our own headers as a 32-bit Mac sees them: what they declare is not generated.
    ours_dir = str((LEGACY_ROOT / "include" / FRAMEWORK).resolve()) + "/"
    _, our_cursors = parse(f"#include <{FRAMEWORK}/{FRAMEWORK}.h>\n",
                           ["-I", str(LEGACY_ROOT / "include"), *arguments])
    ours = [cursor for cursor in our_cursors if location(cursor)[0].startswith(ours_dir)]
    our_identifiers, our_tags = names_of(ours)
    portable_identifiers, portable_tags = portable_names()
    core_graphics = "".join(path.read_text() for path in sorted((ROOT / "Frameworks" / "CoreGraphics" / "include").rglob("*.h")))

    def lower_available(cursor):
        """Whether Linux has a lower framework's declaration already."""
        file = location(cursor)[0]
        name = L.spelling(cursor)
        if "/CoreFoundation.framework/" in file:
            return True
        if "/CoreGraphics.framework/" in file:
            return re.search(rf"\b{re.escape(name)}\b", core_graphics) is not None
        if "/usr/include/" in file and not file.endswith("/MacTypes.h"):
            return True
        if cursor.kind in (declarations.STRUCT, declarations.UNION, declarations.ENUM):
            return anonymous(cursor) or name in portable_tags
        return name in CF_MACTYPES or name in portable_identifiers

    order = {key(cursor): index for index, cursor in enumerate(sdk_cursors_)}
    by_key = {key(cursor): cursor for cursor in sdk_cursors_}
    own, lower = [], {}
    pending = []
    for cursor in sdk_cursors_:
        if not location(cursor)[0].startswith(sdk_headers):
            continue
        name = L.spelling(cursor)
        if cursor.kind in (declarations.STRUCT, declarations.UNION):
            if anonymous(cursor) or name in our_tags:
                continue
        elif cursor.kind == declarations.ENUM:
            if not anonymous(cursor) and name in our_tags:
                continue
        elif name in our_identifiers or name in documented:
            continue
        own.append(cursor)
        pending.append(cursor)
    while pending:
        cursor = pending.pop()
        for referenced in references(cursor):
            if location(referenced)[0].startswith(sdk_headers):
                continue
            if referenced.kind in (declarations.STRUCT, declarations.UNION):
                definition = lib.clang_getCursorDefinition(referenced)
                if not lib.clang_Cursor_isNull(definition):
                    referenced = definition
            identity = key(referenced)
            if identity in lower or lower_available(referenced) or identity not in order:
                continue
            lower[identity] = by_key[identity]
            pending.append(by_key[identity])

    writer = Writer()
    emitted_identifiers = set()

    def block(cursors):
        text = []
        for cursor in cursors:
            skip = frozenset(our_identifiers | emitted_identifiers)
            if cursor.kind == declarations.TYPEDEF and L.spelling(cursor) in emitted_identifiers:
                continue
            piece = writer.emit(cursor, skip)
            if not piece or "^" in piece:
                continue
            emitted_identifiers.update(names_of([cursor])[0])
            text.append(piece)
        return text

    lower_text = block(sorted(lower.values(), key=lambda cursor: order[key(cursor)]))
    own_text = block(own)
    write_legacy_header(LEGACY_TYPES, "HIToolboxPortableTypes32", lower_text,
                        "The 32-bit types of HIToolbox's lower frameworks (QuickDraw, Carbon Core,\n"
                        "/// ATS and others) that HIToolboxDeclared32.h names, for 32-bit builds\n"
                        "/// without Apple's SDK.")
    write_legacy_header(LEGACY_HEADER, "HIToolboxDeclared32", own_text,
                        "HIToolbox's 32-bit-only declarations that our headers do not carry yet,\n"
                        "/// for 32-bit builds without Apple's SDK.")

    # Placeholders: every 32-bit export the 64-bit list does not cover and the
    # sources do not define.
    sdk_by_name = {}
    for cursor in sdk_cursors_:
        if cursor.kind in (declarations.FUNCTION, declarations.VARIABLE):
            sdk_by_name.setdefault(L.spelling(cursor), cursor)
    for cursor in ours:
        if cursor.kind in (declarations.FUNCTION, declarations.VARIABLE):
            sdk_by_name[L.spelling(cursor)] = cursor
    wanted = sorted(n for n in exports if n not in documented and n not in defined)
    functions, data, untyped, untyped_data = [], [], [], []
    for name in wanted:
        cursor = sdk_by_name.get(name)
        if cursor is None:
            (untyped_data if exports[name] == "D" else untyped).append(name)
        elif cursor.kind == declarations.FUNCTION:
            functions.append(function_stub(cursor, shielded=True))
        else:
            data.append(cursor)
    text = ["// Placeholder bodies for the 32-bit-only HIToolbox functions not written yet.",
            "// Written by Scripts/hitoolbox-placeholders.py: do not edit.",
            LEGACY_GUARD, "#include <HIToolbox/HIToolbox.h>", "#include <stdio.h>", "#include <stdlib.h>", "",
            "/// unimpErr: what a routine that is not implemented returns.",
            "static const OSStatus unimplemented = -4;", "",
            "__attribute__((noreturn)) static void HIToolboxPlaceholder(const char *name) {",
            "    fprintf(stderr, \"HIToolbox: %s is not implemented\\n\", name);",
            "    abort();",
            "}", ""]
    text += functions
    if untyped:
        text += ["", "// Exported by the 32-bit library but declared by no header of the current SDK."]
        text += [f"void ({name})(void) {{ HIToolboxPlaceholder(__func__); }}" for name in untyped]
    text += ["#endif"]
    LEGACY_STUBS.write_text("\n".join(t.rstrip("\n") for t in text) + "\n")
    lines = ["// Exported 32-bit-only data of HIToolbox, zero until its values are known.",
             "// Written by Scripts/hitoolbox-placeholders.py: do not edit.",
             LEGACY_GUARD, "#include <HIToolbox/HIToolbox.h>", ""]
    for cursor in data:
        type_ = lib.clang_getCursorType(cursor)
        canonical = lib.clang_getCanonicalType(type_)
        zero = "{0}" if canonical.kind in (RECORD, 112) else "0"
        lines.append(f"{declare(spelling(type_), L.spelling(cursor))} = {zero};")
    if untyped_data:
        lines += ["", "// Exported by the 32-bit library but declared by no header of the current SDK."]
        lines += [f"const void *const {name} = 0;" for name in untyped_data]
    lines += ["#endif"]
    LEGACY_DATA.write_text("\n".join(lines) + "\n")
    write_layout(own + sorted(lower.values(), key=lambda cursor: order[key(cursor)]), emitted_identifiers)
    return len(exports), len(functions), len(untyped), len(data) + len(untyped_data)


def write_legacy_header(path, guard, pieces, summary):
    lines = [f"/// {summary}",
             "///",
             "/// Written by Scripts/hitoolbox-placeholders.py: do not edit. Declarations",
             "/// leave this file as they move, with comments, into the header they belong to.",
             f"#ifndef __{guard.upper()}__", f"#define __{guard.upper()}__", "", LEGACY_GUARD,
             "", "#ifdef __cplusplus", "extern \"C\" {", "#endif", ""]
    lines += [piece.rstrip("\n") for piece in pieces]
    lines += ["", "#ifdef __cplusplus", "}", "#endif", "", "#endif",
              f"#endif /* __{guard.upper()}__ */"]
    path.write_text("\n".join(lines) + "\n")


def write_layout(cursors, emitted):
    """Static checks that the generated records have the 32-bit SDK's layout."""
    checks = []
    for cursor in cursors:
        name = L.spelling(cursor)
        if cursor.kind == declarations.TYPEDEF:
            type_ = lib.clang_getTypedefDeclUnderlyingType(cursor)
            spelled = name
        elif cursor.kind in (declarations.STRUCT, declarations.UNION) and not anonymous(cursor) \
                and lib.clang_isCursorDefinition(cursor):
            type_ = lib.clang_getCursorType(cursor)
            spelled = ("union " if cursor.kind == declarations.UNION else "struct ") + name
        else:
            continue
        if cursor.kind == declarations.TYPEDEF and name not in emitted:
            continue
        canonical = lib.clang_getCanonicalType(type_)
        if canonical.kind != RECORD:
            continue
        size = lib.clang_Type_getSizeOf(canonical)
        if size <= 0:
            continue
        alignment = lib.clang_Type_getAlignOf(canonical)
        checks.append(f"_Static_assert(sizeof({spelled}) == {size}, \"{spelled}\");")
        checks.append(f"_Static_assert(_Alignof({spelled}) == {alignment}, \"{spelled}\");")
    lines = ["// The sizes the 32-bit SDK gives the records of HIToolboxDeclared32.h and",
             "// HIToolboxPortableTypes32.h, checked where they are compiled.",
             "// Written by Scripts/hitoolbox-placeholders.py: do not edit.",
             LEGACY_GUARD, "#include <HIToolbox/HIToolbox.h>", ""] + checks + ["#endif"]
    LEGACY_LAYOUT.write_text("\n".join(lines) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--target", default="arm64-macos", choices=[t for t in sdk.TARGETS if t.endswith("macos")])
    parser.add_argument("--export-stub", type=pathlib.Path,
                        help="a 32-bit SDK's HIToolbox stub library, to read the 32-bit export list from "
                             f"(default: ${LEGACY_STUB_VARIABLE})")
    args = parser.parse_args()
    stub = args.export_stub or (pathlib.Path(os.environ[LEGACY_STUB_VARIABLE])
                                if os.environ.get(LEGACY_STUB_VARIABLE) else None)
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
    wide = names_without_64_bit_linux()
    portable = [function_stub(cursors[n]) for n in sorted(functions) if n in elsewhere_only and n not in wide]
    portable_64 = [function_stub(cursors[n]) for n in sorted(functions) if n in elsewhere_only and n in wide]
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
    if portable_64:
        text += ["", "#if !defined(__APPLE__) && defined(__LP64__)", "// Written for macOS and 32-bit Linux only so far."] + portable_64 + ["#endif"]
    text += ["#endif"]
    STUBS.write_text("\n".join(t.rstrip("\n") for t in text) + "\n")
    write_data(cursors, data, elsewhere_only)
    print(f"{len(documented)} documented exports; {len(ours)} written "
          f"({len(elsewhere_only)} on Apple platforms only); "
          f"{len(functions)} function and {len(data)} data placeholders")
    if stub is None:
        print(f"32-bit: no stub library (--export-stub or ${LEGACY_STUB_VARIABLE}); 32-bit files left as they are")
    else:
        exported = legacy_exports(stub)
        defined = {n for n, everywhere in defined_names(exported).items() if everywhere}
        defined |= LOWER_LIBRARY
        count, typed, untyped, constants = legacy(documented, defined, exported)
        print(f"32-bit: {count} exports; {typed} typed and {untyped} untyped function and "
              f"{constants} data placeholders")


if __name__ == "__main__":
    main()
