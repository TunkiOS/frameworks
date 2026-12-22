#!/usr/bin/env python3
"""Lays out a macOS framework this repository does not have yet: headers with the
declarations the SDK fixes, and placeholder bodies for what its stub exports.

Usage: Scripts/scaffold-framework.py <Framework>... [--force]

For each framework it writes Frameworks/<Name>/

  include/<Name>/*.h          one header for each of the SDK's, printed from the
                              parsed declarations: names, types, attributes,
                              availability, values and layouts. No comment, no
                              inline body and no deprecation message is taken over.
  include/module.modulemap
  Sources/Placeholders.m      a body that stops the program for each documented
                              function and method
  Sources/PlaceholderData.m   the documented constants, with the values the
                              installed library holds
  Reexports                   the public frameworks an umbrella framework re-exports
  README.md

The headers are a starting point, to be edited by hand once behavior is written, so a
framework that already has a folder is left alone unless --force is given. Only the
64-bit macOS interface is read. Exports that no public header declares are left out.
Needs a Mac with Xcode; what it reads from the SDK is never stored.
"""
import argparse
import ctypes as c
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "Scripts" / "abi-inventory"))
from abi import declarations as D, libclang as L, manifest, sdk, tbd  # noqa: E402

TARGET = sdk.TARGETS["arm64-macos"]
INTEL = sdk.TARGETS["x86_64-macos"]
MACRO, INCLUSION = 501, 503
OBJC_ONLY = (D.INTERFACE, D.CATEGORY, D.PROTOCOL, D.CLASS_REF, D.PROTOCOL_REF)
PROPERTY_BITS = ["readonly", "getter", "assign", "readwrite", "retain", "copy", "nonatomic", "setter",
                 "atomic", "weak", "strong", "unsafe_unretained", "class"]
NULLABILITY = ("nullable", "nonnull", "null_resettable", "null_unspecified")
PLATFORMS = {"macos": "macos", "ios": "ios", "maccatalyst": "macCatalyst", "tvos": "tvos",
             "watchos": "watchos", "xros": "visionos", "anyappleos": "anyappleos"}

lib = L.library()
for name, result, arguments in (
        ("getCursorPrintingPolicy", c.c_void_p, [L.Cursor]),
        ("getCursorPrettyPrinted", L.String, [L.Cursor, c.c_void_p]),
        ("getTypeSpelling", L.String, [L.Type]),
        ("getCanonicalType", L.Type, [L.Type]),
        ("getCursorResultType", L.Type, [L.Cursor]),
        ("getTypeDeclaration", L.Cursor, [L.Type]),
        ("getArrayElementType", L.Type, [L.Type]),
        ("getArraySize", c.c_longlong, [L.Type]),
        ("Cursor_isMacroFunctionLike", c.c_uint, [L.Cursor]),
        ("Cursor_getNumArguments", c.c_int, [L.Cursor]),
        ("Cursor_getArgument", L.Cursor, [L.Cursor, c.c_uint]),
        ("getIncludedFile", c.c_void_p, [L.Cursor]),
        ("isFunctionTypeVariadic", c.c_uint, [L.Type])):
    function = getattr(lib, "clang_" + name)
    function.restype, function.argtypes = result, arguments


class Range(c.Structure):
    _fields_ = [("data", c.c_void_p * 2), ("begin", c.c_uint), ("end", c.c_uint)]


lib.clang_getCursorExtent.restype, lib.clang_getCursorExtent.argtypes = Range, [L.Cursor]
lib.clang_getRangeStart.restype, lib.clang_getRangeStart.argtypes = L.Location, [Range]
lib.clang_getRangeEnd.restype, lib.clang_getRangeEnd.argtypes = L.Location, [Range]


class Version(c.Structure):
    _fields_ = [("major", c.c_int), ("minor", c.c_int), ("subminor", c.c_int)]

    def __str__(self):
        return ".".join(str(part) for part in (self.major, max(self.minor, 0), self.subminor) if part >= 0)


class PlatformAvailability(c.Structure):
    _fields_ = [("platform", L.String), ("introduced", Version), ("deprecated", Version), ("obsoleted", Version),
                ("unavailable", c.c_int), ("message", L.String)]


lib.clang_getCursorPlatformAvailability.restype = c.c_int
lib.clang_getCursorPlatformAvailability.argtypes = [L.Cursor, c.c_void_p, c.c_void_p, c.c_void_p, c.c_void_p, c.c_void_p, c.c_int]


def platform_attributes(cursor):
    """The availability of a declaration, as the attributes the printer would give for it."""
    entries = (PlatformAvailability * 16)()
    count = lib.clang_getCursorPlatformAvailability(cursor, None, None, None, None, entries, 16)
    bodies = []
    for entry in entries[:min(count, 16)]:
        platform = L.text(entry.platform)
        facts = ["unavailable"] if entry.unavailable else [
            f"{name}={version}" for name, version in (("introduced", entry.introduced), ("deprecated", entry.deprecated),
                                                      ("obsoleted", entry.obsoleted))
            if version.major >= 0]
        if facts:
            bodies.append(f"availability({platform}, {', '.join(facts)})")
    return bodies


def marked(cursor, text, before=False):
    """The text, saying so if macOS lacks the declaration and the text does not say it yet."""
    if not macos_unavailable(cursor) or re.search(r"API_(UNAVAILABLE|OBSOLETED\w*)\((\"[^\"]*\"|[^)])*\bmacos\b", text):
        return text
    return "API_UNAVAILABLE(macos)" + ("\n" if before else " ") + text if before else f"{text.rstrip('; ')} API_UNAVAILABLE(macos);"


def pretty(cursor):
    return L.text(lib.clang_getCursorPrettyPrinted(cursor, lib.clang_getCursorPrintingPolicy(cursor))).strip()


def type_text(type_):
    return L.text(lib.clang_getTypeSpelling(type_))


def offset_of(location):
    value = c.c_uint()
    lib.clang_getExpansionLocation(location, None, None, None, c.byref(value))
    return value.value


# -- Attributes

def split_attributes(text):
    """The text as a list of strings and, for each __attribute__((...)), a tuple of its contents."""
    parts, start, i = [], 0, 0
    while True:
        i = text.find("__attribute__((", start)
        if i < 0:
            parts.append(text[start:])
            return parts
        parts.append(text[start:i])
        depth, j, quoted = 2, i + len("__attribute__(("), False
        while depth:
            ch = text[j]
            if ch == "\\" and quoted:
                j += 1
            elif ch == '"':
                quoted = not quoted
            elif not quoted:
                depth += (ch == "(") - (ch == ")")
            j += 1
        parts.append((text[i + len("__attribute__(("):j - 2],))
        start = j


def availability(bodies):
    """The API_ macros that say what a run of availability attributes says."""
    introduced, deprecated, obsoleted, unavailable, other = [], {}, {}, [], []
    # A platform may have its versions in attributes of their own.
    joint = {}
    for body in bodies:
        platform = body[len("availability("):-1].partition(",")[0].strip()
        key = body if platform == "swift" or re.search(r"[, ]unavailable\b", body) else platform
        joint[key] = f"{joint[key][:-1]},{body[:-1].partition(',')[2]})" if key in joint and key != body else body
    bodies = list(joint.values())
    for body in bodies:
        inner = body[len("availability("):-1]
        platform, _, facts = inner.partition(",")
        platform = platform.strip()
        if platform == "swift":
            other.append('NS_SWIFT_UNAVAILABLE("Not available in Swift.")' if "unavailable" in facts else "")
            continue
        macro = PLATFORMS.get(platform)
        if macro is None:
            continue
        values = dict(re.findall(r"(introduced|deprecated|obsoleted)=([\d._]+)", facts))
        if re.search(r"(^|,)\s*unavailable\b", facts):
            unavailable.append(macro)
        elif "deprecated" in values or "obsoleted" in values:
            replacement = re.search(r'replacement="([^"]*)"', facts)
            key = replacement.group(1) if replacement else ""
            if "obsoleted" in values:
                first = values.get("introduced", values["obsoleted"])
                obsoleted.setdefault(key, []).append(
                    f"{macro}({first}, {values.get('deprecated', values['obsoleted'])}, {values['obsoleted']})")
                continue
            deprecated.setdefault(key, []).append(
                f"{macro}({values.get('introduced', values['deprecated'])}, {values['deprecated']})")
        elif "introduced" in values:
            introduced.append(f"{macro}({values['introduced']})")
    out = []
    if introduced:
        out.append(f"API_AVAILABLE({', '.join(introduced)})")
    for replacement, platforms in deprecated.items():
        if replacement:
            out.append(f'API_DEPRECATED_WITH_REPLACEMENT("{replacement}", {", ".join(platforms)})')
        else:
            out.append(f'API_DEPRECATED("No longer supported.", {", ".join(platforms)})')
    for replacement, platforms in obsoleted.items():
        if replacement:
            out.append(f'API_OBSOLETED_WITH_REPLACEMENT("{replacement}", {", ".join(platforms)})')
        else:
            out.append(f'API_OBSOLETED("No longer supported.", {", ".join(platforms)})')
    if unavailable:
        out.append(f"API_UNAVAILABLE({', '.join(unavailable)})")
    return " ".join(dict.fromkeys(out + [o for o in other if o]))


def tidy(text, bare=False):
    """A printed declaration with its attributes in the form the headers use, or with none."""
    out, pending, depth = [], [], 0

    def flush():
        if pending:
            macros = availability(pending)
            if macros and not depth_inside:
                out.append(macros)
            pending.clear()

    depth_inside = False
    for part in split_attributes(text):
        if isinstance(part, tuple):
            body = part[0].strip()
            if bare:
                continue
            if body.startswith("availability("):
                depth_inside = depth > 0
                pending.append(body)
                continue
            flush()
            if body.startswith("unavailable"):
                body = "unavailable"
            elif body.startswith("swift_attr") and "(message" in body:
                body = body.partition("(message")[0] + '")'
            elif body.startswith("deprecated"):
                body = 'deprecated("No longer supported.")'
            body = re.sub(r'^(enum_extensibility|swift_wrapper|swift_newtype|swift_async|swift_async_error|swift_error|ns_error_domain)'
                          r'\("?(\w+)"?', r"\1(\2", body)
            out.append(f"__attribute__(({body}))")
        elif part.strip() or not pending:
            flush()
            depth += part.count("(") - part.count(")")
            out.append(part)
    flush()
    result = re.sub(r"[ \t]{2,}(?=\S)", lambda m: m.group(0) if m.string[:m.start()].endswith("\n") or m.start() == 0 else " ",
                    " ".join(o.strip(" ") if not o.startswith("\n") else o.rstrip(" ") for o in out if o))
    result = re.sub(r"\bstruct __va_list_tag \*\s*", "va_list ", result).replace("va_list )", "va_list)")  # Intel's
    # ARC infers these in a parameter list.
    result = re.sub(r"\s*\b(__autoreleasing|__strong)\b(?=\s*[*\w)])", "", result)
    result = re.sub(r"'\\U([0-9a-fA-F]{8})'", four_characters, result)
    # The nullability of an array parameter goes inside its brackets.
    if "{" not in result:
        result = re.sub(r"(\b\w+|_Nonnull|_Nullable) (_Nonnull|_Nullable) (\w+)\[", r"\1 \3[\2 ", result)
    result = re.sub(r"\[(_Nonnull|_Nullable) \]", r"[\1]", result)
    result = re.sub(r"\s+([;,)])", r"\1", result)
    result = re.sub(r"\(\s+", "(", result)
    return re.sub(r"[ \t]+\n", "\n", result).strip()


def without_macros(text, macros, source=""):
    """The text without the macro names the printer leaves where a macro gave a type its attributes.
    What the macro said is added at the end, for the ones that name or date a declaration."""
    found = []

    def drop(match):
        if match.group(1) not in macros:
            return match.group(0)
        found.append(match.group(1))
        return ""

    text = re.sub(r"(?<![\w\"'@.])(_*[A-Z][A-Z0-9_]{3,})\b(?!\()[ ]?", drop, text)
    for name in dict.fromkeys(found):
        said = re.search(rf"\b{name}\s*(\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\))", source)
        if said and name in ("NS_SWIFT_NAME", "API_AVAILABLE", "API_UNAVAILABLE") and name + "(" not in text:
            ending = ";" if text.endswith(";") else ""
            text = f"{text.rstrip('; ')} {name}{said.group(1)}{ending}"
    return text


def four_characters(match):
    raw = bytes.fromhex(match.group(1))
    if all(0x20 <= b < 0x7F and b not in (0x27, 0x5C, 0x3F) for b in raw):
        return f"'{raw.decode()}'"
    return "0x" + match.group(1)


def macos_unavailable(cursor):
    """Whether macOS lacks the declaration, as opposed to its being marked unusable everywhere."""
    if lib.clang_getCursorAvailability(cursor) != D.UNAVAILABLE:
        return False
    if cursor.kind == D.PROPERTY:
        return "availability(macos, unavailable)" in platform_attributes(cursor)
    head = pretty(cursor)
    if cursor.kind in (D.INTERFACE, D.PROTOCOL, D.CATEGORY, D.STRUCT, D.UNION, D.ENUM):
        head = head.partition("{" if "@" not in head else "\n-")[0]
    return re.search(r"availability\(macos,[^)]*unavailable", head) is not None or "unavailable(" not in head


# -- Reading the SDK

class Unit:
    """The SDK's headers of one framework, parsed as one language."""

    def __init__(self, framework, directory, headers, objc, target=TARGET):
        self.root = os.path.realpath(directory / "Headers")
        umbrella = f"{framework}.h"
        ordered = sorted(headers, key=lambda h: (h != umbrella, h.endswith("Macro.h"), h))
        arguments = ["-x", "objective-c" if objc else "c", "-fblocks", "-ferror-limit=0", "-w", "-fapinotes",
                     "-resource-dir", L.resource_directory(), *target.clang_arguments(), "-F", str(directory.parent),
                     *(["-fobjc-arc"] if objc else [])]
        with tempfile.TemporaryDirectory(prefix="scaffold-") as scratch:
            path = pathlib.Path(scratch) / ("scan.m" if objc else "scan.c")
            path.write_text("".join(f"#include <{framework}/{h}>\n" for h in ordered))
            array = (c.c_char_p * len(arguments))(*[a.encode() for a in arguments])
            self.unit = c.c_void_p()
            # 0x41: record the preprocessor's work, and skip function bodies.
            status = lib.clang_parseTranslationUnit2(lib.clang_createIndex(0, 0), str(path).encode(), array,
                                                     len(array), None, 0, 0x41, c.byref(self.unit))
        if status:
            raise SystemExit(f"{framework}: libclang could not parse the headers ({status})")
        self.errors = []
        for number in range(lib.clang_getNumDiagnostics(self.unit)):
            diagnostic = lib.clang_getDiagnostic(self.unit, number)
            if lib.clang_getDiagnosticSeverity(diagnostic) >= 3:
                self.errors.append(L.text(lib.clang_formatDiagnostic(diagnostic, 1)))
        self.files, self.includes, cache, names = {}, {}, {}, {}
        self.macros = set()

        def place(cursor):
            """The file a cursor is in, as (path, path below the framework's headers or None)."""
            handle = c.c_void_p()
            lib.clang_getExpansionLocation(lib.clang_getCursorLocation(cursor), c.byref(handle), None, None, None)
            if handle.value not in cache:
                real = os.path.realpath(L.text(lib.clang_getFileName(handle))) if handle else ""
                cache[handle.value] = (real, os.path.relpath(real, self.root) if real.startswith(self.root + os.sep) else None)
            return cache[handle.value]

        def walk(cursor):
            for child in L.children(cursor):
                if child.kind == MACRO:
                    self.macros.add(L.spelling(child))
                elif child.kind > 500 and child.kind != INCLUSION:
                    continue
                real, relative = place(child)
                if child.kind == D.LINKAGE:
                    if relative is not None:
                        walk(child)
                    continue
                if child.kind == INCLUSION:
                    handle = lib.clang_getIncludedFile(child)
                    if handle not in names:
                        names[handle] = os.path.realpath(L.text(lib.clang_getFileName(handle))) if handle else ""
                    self.includes.setdefault(real, []).append(names[handle])
                if relative is not None:
                    self.files.setdefault(relative, []).append((offset_of(lib.clang_getCursorLocation(child)), child))

        walk(lib.clang_getTranslationUnitCursor(self.unit))
        for entries in self.files.values():
            entries.sort(key=lambda entry: entry[0])

    def reaches(self, relative, needle):
        """Whether a header includes, at any depth, a file whose path has `needle` in it."""
        seen, queue = set(), [os.path.join(self.root, relative)]
        while queue:
            file = queue.pop()
            if file in seen:
                continue
            seen.add(file)
            if needle in file:
                return True
            queue += self.includes.get(file, [])
        return False


def accessors(cursor):
    """(sign, getter, setter or None) of a property."""
    bits = lib.clang_Cursor_getObjCPropertyAttributes(cursor, 0)
    getter = L.text(lib.clang_Cursor_getObjCPropertyGetterName(cursor))
    setter = None if bits & 1 else L.text(lib.clang_Cursor_getObjCPropertySetterName(cursor))
    return ("+" if bits & (1 << 12) else "-"), getter, setter


def members(cursor, everything=False):
    """The methods and properties of a class, category or protocol, without the methods its
    properties stand for and, unless asked for everything, without what macOS lacks."""
    children = [m for m in L.children(cursor) if m.kind in (D.INSTANCE_METHOD, D.CLASS_METHOD, D.PROPERTY)]
    implied = set()
    for member in children:
        if member.kind == D.PROPERTY:
            sign, getter, setter = accessors(member)
            implied |= {(sign, getter), (sign, setter)}
    for member in children:
        sign = "-" if member.kind == D.INSTANCE_METHOD else "+"
        if member.kind != D.PROPERTY and (sign, L.spelling(member)) in implied:
            continue
        if everything or not macos_unavailable(member):
            yield member


def said(cursor):
    """What the SDK's file has for a declaration, for reading the arguments of a macro in it."""
    extent = lib.clang_getCursorExtent(cursor)
    begin, end = offset_of(lib.clang_getRangeStart(extent)), offset_of(lib.clang_getRangeEnd(extent))
    contents = pathlib.Path(L.filename(cursor)).read_bytes()
    line = contents.find(b";", end)
    return contents[begin:max(end, line)].decode("utf-8", "replace")


def before(cursor):
    """What stands between a declaration and the one before it, or the last comment."""
    start = offset_of(lib.clang_getRangeStart(lib.clang_getCursorExtent(cursor)))
    contents = pathlib.Path(L.filename(cursor)).read_bytes()[:start].decode("utf-8", "replace")
    return re.sub(r"//[^\n]*", "", re.split(r";|@end\b|\*/", contents)[-1])


def property_text(cursor, macros):
    """The property with the attributes its declaration names; the printer adds the implied ones."""
    text = tidy(pretty(cursor))
    bits = lib.clang_Cursor_getObjCPropertyAttributes(cursor, 0)
    written = []
    for index, name in enumerate(PROPERTY_BITS):
        if bits & (1 << index):
            if name == "getter":
                name += "=" + L.text(lib.clang_Cursor_getObjCPropertyGetterName(cursor))
            elif name == "setter":
                name += "=" + L.text(lib.clang_Cursor_getObjCPropertySetterName(cursor))
            written.append(name)
    match = re.match(r"^(.*?)@property(?:\(([^)]*)\))?\s*(.*)$", text, re.S)
    written += [a.strip() for a in (match.group(2) or "").split(",") if a.strip().startswith(NULLABILITY)]
    rest = without_macros(match.group(3), macros, said(cursor)).rstrip(";")
    canonical = type_text(lib.clang_getCanonicalType(lib.clang_getCursorType(cursor)))
    if canonical.startswith(("struct ", "const struct ")) and canonical.count("*") == 1 and "(" not in canonical and {"strong", "retain", "copy"} & set(written):
        rest = "__attribute__((NSObject)) " + rest
    name = L.spelling(cursor)
    block = re.match(rf"^(.*?\([\^*][^()]*?)\)(\(.*\))\s*{name}\b(.*)$", rest, re.S)
    if block:
        rest = f"{block.group(1)}{'' if block.group(1)[-1] in '^*' else ' '}{name}){block.group(2)}{block.group(3)}"
    # The printer leaves out what is said after a property.
    own = said(cursor)
    rest = re.sub(r"\s*\bAPI_\w+(?:\((?:\"[^\"]*\"|\([^()]*\)|[^()])*\))?", "", rest)
    platforms = platform_attributes(cursor)
    parent = lib.clang_getCursorSemanticParent(cursor)
    unusable = lib.clang_getCursorAvailability(cursor) == D.UNAVAILABLE and not macos_unavailable(cursor)
    if not re.search(r"AVAILAB|DEPRECATED|OBSOLETED", own) and lib.clang_getCursorAvailability(cursor) != 1 and platforms == platform_attributes(parent):
        platforms = []  # Its class's.
    if "anyappleos(" in own:
        # The parser only gives the platform it reads the header for.
        platforms = [p.replace("(macos,", "(anyappleos,") for p in platforms if p.startswith("availability(macos,")]
    swift = re.search(r"\bNS_SWIFT_NAME\s*\(([^)]*(?:\([^)]*\))?)\)", own)
    after = [f'__attribute__((swift_name("{swift.group(1).strip()}")))' if swift and "swift_name" not in rest else "",
             "__attribute__((swift_private))" if "NS_REFINED_FOR_SWIFT" in own and "swift_private" not in rest else "",
             "__attribute__((objc_returns_inner_pointer))" if "NS_RETURNS_INNER_POINTER" in own and "inner_pointer" not in rest else "",
             "__attribute__((unavailable))" if unusable and "((unavailable" not in rest else "",
             availability(platforms)]
    rest = " ".join(filter(None, [rest, *after]))
    return f"@property{' (' + ', '.join(written) + ')' if written else ''} {rest};"


def joined(condition, other):
    """Two conditions as one. A condition is a macro's name, after a "!" if it must not be defined."""
    return f"{condition} {other}" if condition else other


def guard(condition):
    """The line that opens a condition."""
    parts = condition.split(" ")
    if len(parts) == 1:
        return f"#ifndef {condition[1:]}" if condition.startswith("!") else f"#ifdef {condition}"
    return "#if " + " && ".join(f"!defined({p[1:]})" if p.startswith("!") else f"defined({p})" for p in parts)


def opposite(condition):
    return None if " " in condition else condition[1:] if condition.startswith("!") else f"!{condition}"


def unnamed(text):
    """The text without Swift names, which API notes give in Objective-C only."""
    return re.sub(r'\s*__attribute__\(\(swift_name\("[^"]*"\)\)\)', "", text)


def named(type_spelling, name):
    """A declaration of `name` with the spelled type."""
    match = re.match(r"^(.*?\([\^*]+[^()]*)\)(\(.*\).*)$", type_spelling, re.S)
    if match:
        return f"{match.group(1)} {name}){match.group(2)}"
    match = re.match(r"^(.*?)\s*((?:\[[^\]]*\])+)$", type_spelling)
    if match:
        return f"{match.group(1)} {name}{match.group(2)}"
    return f"{type_spelling} {name}"


# -- Writing

class Scaffold:
    def __init__(self, framework):
        self.name = framework
        self.directory = sdk.framework_directory(TARGET, framework)
        if self.directory is None:
            raise SystemExit(f"{framework}: not in the macOS SDK")
        headers = self.directory / "Headers"
        self.headers = D.headers_in(headers) if headers.is_dir() else []
        libraries, self.exports = self.libraries(TARGET)
        self.intel_exports = self.libraries(INTEL)[1]
        if not self.headers:
            raise SystemExit(f"{framework}: no public headers for macOS")
        self.has_library = bool(libraries)
        libraries = libraries or [{"exports": {}, "install_name": "", "reexports": []}]
        self.install_name = libraries[0]["install_name"]
        self.reexports = libraries[0]["reexports"]
        self.objc = Unit(framework, self.directory, self.headers, True)
        self.plain = Unit(framework, self.directory, self.headers, False)
        self.intel = None  # The same two for Intel, where something differs there.
        self.packed, self.packed_intel = {}, {}
        self.inline_functions, self.function_macros = set(), set()
        self.constants, self.tagless = set(), set()

    def libraries(self, target):
        """The library and what it re-exports as its own, and the symbols of all of them."""
        found = manifest.stub_libraries(target, self.name, self.directory)
        found += manifest.inner_libraries(target, self.name, self.directory)
        return found, {symbol for index, library in enumerate(found)
                       if index == 0 or "/usr/lib/swift/" not in library["install_name"] for symbol in library["exports"]}

    # Declarations

    def untagged(self, cursor, text):
        """Whether a record or an enumeration is declared without a tag."""
        head = tidy(text, bare=True).partition("{")[0].partition(":")[0].strip()
        return head in ("struct", "union", "enum")

    def macro(self, cursor):
        name = L.spelling(cursor)
        if lib.clang_Cursor_isMacroFunctionLike(cursor):
            if name == "CFSTR":
                # The only way to write a constant string in C, which the compiler lays out.
                return '#define CFSTR(text) ((CFStringRef)__builtin___CFStringMakeConstantString("" text ""))'
            self.function_macros.add(name)
            return ""
        extent = lib.clang_getCursorExtent(cursor)
        begin, end = offset_of(lib.clang_getRangeStart(extent)), offset_of(lib.clang_getRangeEnd(extent))
        value = self.source(L.filename(cursor))[begin:end].decode("utf-8", "replace")
        value = re.sub(r"/\*.*?\*/|//[^\n]*", " ", value.replace("\\\n", " "), flags=re.S)
        value = re.sub(r"\s+", " ", value).strip()[len(name):].strip()
        bare = re.sub(r'@?"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'', "0", value)
        if "Apple Computer, Inc." in value or "Apple Inc." in value:
            return ""  # A notice, not an interface.
        if not value or not re.search(r"\d", bare) and not re.search(r"[A-Za-z_]", bare):
            return ""
        words = set(re.findall(r"(?<![\w.])[A-Za-z_]\w*", bare))
        known = self.constants | {"CFSTR", "NULL", "INT64_C", "UINT64_C", "INT32_C", "UINT32_C", "int", "unsigned", "long",
                                  "short", "char", "float", "double", "UINT32_MAX", "UINT64_MAX", "INT32_MAX", "INT64_MAX",
                                  "INT32_MIN", "UINT_MAX", "INT_MAX", "SInt32", "UInt32", "OSStatus", "OSType", "uint32_t",
                                  "int32_t", "uint64_t", "int64_t", "uint16_t", "uint8_t", "size_t"}
        if re.search(r"_H_*$", name) or not words <= known or "{" in value or ";" in value:
            return ""
        self.constants.add(name)
        return f"#define {name} {value}"

    sources = {}

    def source(self, file):
        if file not in self.sources:
            self.sources[file] = pathlib.Path(file).read_bytes()
        return self.sources[file]

    def parameters(self, name):
        """The type parameters of a generic class, as its forward declaration has to repeat them."""
        definition = next(iter(self.interfaces(name)), None)
        if definition is None or not any(m.kind == 27 for m in L.children(definition)):
            return ""
        match = re.search(rf"@interface {name}\s*(<[^>]*>)", pretty(definition))
        return match.group(1) if match else ""

    @staticmethod
    def ivar_text(ivar, siblings):
        """An instance variable, with its record type in place where the class defines it there."""
        text = tidy(pretty(ivar), bare=True)
        match = re.match(r"^(struct|union) (\((?:unnamed|anonymous)[^)]*\)|\w+)\s*(.*)$", text, re.S)
        if not match:
            return text
        kind = D.STRUCT if match.group(1) == "struct" else D.UNION
        position = offset_of(lib.clang_getCursorLocation(ivar))
        before = [m for m in siblings if m.kind == kind and offset_of(lib.clang_getCursorLocation(m)) < position]
        unnamed_type = match.group(2).startswith("(")
        before = [m for m in before if unnamed_type or L.spelling(m) == match.group(2)]
        definition = tidy(pretty(before[-1]), bare=True) if before else ""
        return f"{definition} {match.group(3)}" if "{" in definition else text

    def container(self, cursor):
        """A class, category or protocol with its members."""
        kind, name = cursor.kind, L.spelling(cursor)
        children = L.children(cursor)
        head = pretty(cursor)
        start = re.search(r"@(interface|protocol)\b[^\n]*", head)
        attributes = tidy(head[:start.start()]) if start.start() else ""
        if kind == D.PROTOCOL:
            # The printer leaves out what is said about a protocol.
            attributes = availability(platform_attributes(cursor))
            swift = re.search(r"NS_SWIFT_NAME\s*\(([^)]*)\)[^@]*$", said(cursor).partition("@protocol")[0])
            visible = any(m.kind == 417 for m in children)
            attributes = " ".join(filter(None, ['__attribute__((visibility("default")))' if visible else "", attributes,
                                                f'__attribute__((swift_name("{swift.group(1)}")))' if swift else ""]))
        if kind != D.CATEGORY:
            attributes = marked(cursor, attributes, before=True).strip()
        elif re.search(r"AVAILAB|DEPRECATED|OBSOLETED|__attribute__", before(cursor) + said(cursor).partition("@interface")[0]):
            # Only what the category says itself: the rest is its class's.
            attributes = availability(platform_attributes(cursor))
        line = tidy(start.group(0), bare=True)
        body = line.endswith("{")
        line = re.sub(r"\s*\{$", "", line)
        adopted = [L.spelling(m) for m in children if m.kind == D.PROTOCOL_REF]
        # The printer leaves out a protocol only declared ahead, so the list is written again.
        if kind == D.PROTOCOL:
            line = f"@protocol {name}"
        elif kind == D.CATEGORY:
            line = re.sub(r"\)\s*<.*$", ")", line)
        elif adopted and line.endswith(">"):
            line = line[:line.rindex("<")].rstrip()
        if adopted:
            line += f" <{', '.join(adopted)}>"
        lines = [attributes, line] if attributes else [line]
        ivars = [m for m in children if m.kind == D.IVAR]
        if body and ivars:
            lines[-1] += " {"
            access = None
            for ivar in ivars:
                exported = f"_OBJC_IVAR_$_{name}.{L.spelling(ivar)}" in self.exports
                wanted = "@protected" if exported else "@private"
                if wanted != access:
                    lines.append(wanted)
                    access = wanted
                lines.append("    " + self.ivar_text(ivar, children).rstrip(";") + ";")
            lines.append("}")
        section = "@required"
        for member in members(cursor, everything=True):
            if kind == D.PROTOCOL:
                wanted = "@optional" if lib.clang_Cursor_isObjCOptional(member) else "@required"
                if wanted != section:
                    lines.append(wanted)
                    section = wanted
            if member.kind == D.PROPERTY:
                lines.append(marked(member, property_text(member, self.objc.macros)))
            else:
                text = re.sub(r"^@(optional|required)\s*", "", pretty(member))
                lines.append(marked(member, without_macros(tidy(text), self.objc.macros, said(member)).rstrip(";") + ";"))
        return "\n".join(lines + ["@end", ""])

    @staticmethod
    def in_order(items):
        """The cursors of a file in the order to write them: a type declared between the members
        of a class comes before the class, since the printed class has its members only."""
        result, spans = [], []
        for offset, cursor in items:
            if cursor.kind in (D.INTERFACE, D.CATEGORY, D.PROTOCOL):
                extent = lib.clang_getCursorExtent(cursor)
                spans.append((offset_of(lib.clang_getRangeStart(extent)), offset_of(lib.clang_getRangeEnd(extent)), cursor))
        for position, (offset, cursor) in enumerate(items):
            container = cursor.kind in (D.INTERFACE, D.CATEGORY, D.PROTOCOL)
            span = next((s for s in spans if s[0] < offset < s[1]), None) if not container else None
            start = offset
            if container:
                start = next((s[0] for s in spans if s[0] <= offset <= s[1]), offset)
            result.append(((span[0] if span else start), 0 if span else 1, position, offset, cursor))
        result.sort(key=lambda entry: entry[:3])
        ordered = []
        for start, inside, _, _, cursor in result:
            owner = next((s[2] for s in spans if s[0] == start), None) if not inside and cursor.kind < 500 else None
            if owner is not None and owner.kind == D.INTERFACE:
                ordered.append((start, L.spelling(owner)))
            ordered.append((start, cursor))
        return ordered

    def entries(self, unit, relative):
        """[(offset, group, text)] of a header: the group is "include", "macro" or "declaration"."""
        found, items, index = [], self.in_order(unit.files.get(relative, [])), 0
        forward, taken = set(), set()
        while index < len(items):
            offset, cursor = items[index]
            index += 1
            if index - 1 in taken:
                continue
            if isinstance(cursor, str):
                # The class a type was moved out of, which it may name.
                text = f"@class {cursor}{self.parameters(cursor)};"
                if text not in forward:
                    forward.add(text)
                    found.append((offset, "declaration", text))
                continue
            kind, name, text, group = cursor.kind, L.spelling(cursor), "", "declaration"
            if kind == INCLUSION:
                handle = lib.clang_getIncludedFile(cursor)
                included = os.path.realpath(L.text(lib.clang_getFileName(handle))) if handle else ""
                beside = re.search(r"/(\w+)\.framework/(?:Versions/\w+/)?Headers/(.+)$", included)
                if included.startswith(unit.root + os.sep):
                    name = f"{self.name}/{os.path.relpath(included, unit.root)}"
                elif beside and name.startswith("."):
                    name = f"{beside.group(1)}/{beside.group(2)}"
                text, group = f"#include <{name}>", "include"
                if text in forward:
                    continue
                forward.add(text)
                if name == "arm_neon.h":
                    text = f"#ifdef __ARM_NEON\n{text}\n#endif"
            elif kind == MACRO:
                text, group = self.macro(cursor), "macro"
            elif kind > 500:
                continue
            elif kind in (D.CLASS_REF, D.PROTOCOL_REF) or (
                    kind in (D.INTERFACE, D.PROTOCOL) and not any(m.kind != D.CLASS_REF for m in L.children(cursor))
                    and not re.search(r"@end", pretty(cursor))):
                keyword = "@class" if kind in (D.CLASS_REF, D.INTERFACE) else "@protocol"
                text = f"{keyword} {name}{self.parameters(name) if keyword == '@class' else ''};"
                if text in forward:
                    continue
                forward.add(text)
            elif kind in (D.INTERFACE, D.CATEGORY, D.PROTOCOL):
                text = self.container(cursor)
            elif kind == D.FUNCTION:
                if lib.clang_Cursor_isFunctionInlined(cursor) or lib.clang_Cursor_getStorageClass(cursor) == 3:
                    self.inline_functions.add(name)
                    continue
                if name in unit.macros and pretty(cursor).endswith("()"):
                    continue  # A header that is a template, read without the macro that names its functions.
                text = without_macros(tidy(pretty(cursor)), unit.macros, said(cursor)).rstrip(";") + ";"
            elif kind == D.VARIABLE:
                text = without_macros(tidy(pretty(cursor)), unit.macros).rstrip(";") + ";"
                if D._encoding(cursor).startswith("r") and "const" not in text:
                    # The later names of one declaration lose what the first one says.
                    text = re.sub(r"\bextern\s+", "extern const ", text, count=1)
                if "(unnamed" in text or "(anonymous" in text:
                    # `enum { ... } name;`: the names of the enumeration stay, and the variable is only declared.
                    previous = found[-1][2] if found else ""
                    if previous.startswith("enum {"):
                        found[-1] = (found[-1][0], "declaration", f"extern {previous.rstrip(';')} {name};")
                    continue
                if "static" in text and any(re.search(rf"\bstatic\b.*\b{name} =", entry[2]) for entry in found):
                    continue
            elif kind in (D.STRUCT, D.UNION, D.ENUM):
                raw = pretty(cursor)
                text = without_macros(tidy(raw), unit.macros).rstrip(";")
                if self.untagged(cursor, raw):
                    if kind == D.ENUM:
                        self.constants.update(L.spelling(m) for m in L.children(cursor))
                    place = offset_of(lib.clang_getCursorLocation(cursor))
                    owner = next((i for i in range(index, len(items)) if not isinstance(items[i][1], str) and items[i][1].kind == D.TYPEDEF and any(
                        m.kind == kind and offset_of(lib.clang_getCursorLocation(m)) == place
                        for m in L.children(items[i][1]))), None)
                    if owner is not None:
                        taken.add(owner)
                        if not L.children(cursor) and L.spelling(items[owner][1]) in self.tagless:
                            continue
                        following = items[owner][1]
                        name = L.spelling(following)
                        self.tagless.add(name)
                        alias = tidy(pretty(following))
                        tail = alias[alias.rindex(name) + len(name):] if name in alias else ""
                        # `typedef struct {...} *Name;`: the alias is of a pointer.
                        stars = re.search(r"([*\s]*)$", alias[:alias.rindex(name)]).group(1).strip()
                        text = f"typedef {text} {stars}{name}{tail}"
                    elif kind != D.ENUM:
                        continue
                elif kind == D.ENUM:
                    self.constants.update(L.spelling(m) for m in L.children(cursor))
                text += ";"
                pack = (self.packed_intel if self.intel and unit in self.intel else self.packed).get(name)
                if pack:
                    text = f"#pragma pack(push, {pack})\n{text}\n#pragma pack(pop)"
            elif kind == D.TYPEDEF:
                text = without_macros(tidy(pretty(cursor)), unit.macros).rstrip(";") + ";"
                # A pointer to an object pointer needs its ownership said outside a parameter list.
                if "(" not in text.partition("__attribute__")[0].partition("API_")[0]:
                    text = re.sub(r"^(typedef \w+ \*(?: _\w+)?) \*", r"\1 __autoreleasing *", text)
                self.constants.add(name)
            if not text:
                continue
            if kind in (D.FUNCTION, D.VARIABLE):
                text = marked(cursor, text)
            if group == "declaration" and self.tagless:
                text = re.sub(r"\b(?:struct|union|enum) (\w+)\b(?!\s*\{)",
                              lambda m: m.group(1) if m.group(1) in self.tagless else m.group(0), text)
            found.append((offset, group, text))
        return found

    def merged(self, objc, plain, relative):
        """[(offset, group, text, condition)] of a header read as Objective-C and, if it can be, as C."""
        ours = self.entries(objc, relative)
        if plain is None:
            return [(*entry, None) for entry in ours]
        left = {}
        for offset, group, text in self.entries(plain, relative):
            left.setdefault((offset, group), []).append(text)
        shared = []
        for offset, group, text in ours:
            values = left.get((offset, group), [])
            same = next((v for v in values if unnamed(v) == unnamed(text)), None)
            if same is not None:
                values.remove(same)
                shared.append((offset, group, text, None))
            else:
                shared.append((offset, group, text, "__OBJC__"))
        for (offset, group), values in left.items():
            shared += [(offset, group, text, "!__OBJC__") for text in values]
        return sorted(shared, key=lambda entry: entry[0])

    def header(self, relative):
        """The text of one header."""
        parsed_as_c = not self.plain.reaches(relative, "/Foundation.framework/") and relative in self.plain.files
        merged = self.merged(self.objc, self.plain if parsed_as_c else None, relative)
        if self.intel:
            intel = self.merged(self.intel[0], self.intel[1] if parsed_as_c else None, relative)
            both = []
            for entry in merged:
                if entry in intel:
                    intel.remove(entry)
                    both.append(entry)
                else:
                    both.append((*entry[:3], joined(entry[3], "!__x86_64__")))
            merged = both + [(*entry[:3], joined(entry[3], "__x86_64__")) for entry in intel]
            merged.sort(key=lambda entry: entry[0])
        merged = [entry[1:] for entry in merged]
        lines = ["#pragma once", "#include <os/availability.h>"]  # Apple's Objective-C headers have no guards: they are imported.
        condition, linkage, last, turned = None, False, "include", False
        import_word = "#include" if parsed_as_c else "#import"
        for group, text, wanted in merged:
            wants_linkage = group == "declaration" and not text.startswith(("@", "typedef", "#"))
            if group == "include":
                wants_linkage = False
            elif linkage:
                wants_linkage = True
            if wanted != condition or wants_linkage != linkage:
                if condition and wanted == opposite(condition) and wants_linkage == linkage and not turned:
                    lines.append("#else")
                    condition, turned = wanted, True
                elif condition:
                    lines.append("#endif")
                    condition, turned = None, False
                if wants_linkage != linkage:
                    lines += ["", "#ifdef __cplusplus", 'extern "C" {' if wants_linkage else "}", "#endif", ""]
                    linkage = wants_linkage
                if wanted and condition != wanted:
                    lines.append(guard(wanted))
                    condition = wanted
            if group != last or "\n" in text:
                lines.append("")
            last = group
            lines.append(text.replace("#include", import_word, 1) if group == "include" else text)
        if condition:
            lines.append("#endif")
        if linkage:
            lines += ["", "#ifdef __cplusplus", "}", "#endif"]
        body = "\n".join(lines)
        if "NS_SWIFT_UNAVAILABLE" in body and parsed_as_c:
            body = body.replace('NS_SWIFT_UNAVAILABLE("Not available in Swift.")',
                                '__attribute__((availability(swift, unavailable, message="Not available in Swift.")))')
        return re.sub(r"\n{3,}", "\n\n", body).rstrip() + "\n"

    # Bodies

    def collect(self):
        """The documented exports and the classes with their members."""
        self.functions, self.data, self.classes, self.categories, self.undefined = {}, {}, {}, {}, []
        self.defining = set()
        for relative in sorted(self.objc.files):
            for _, cursor in self.objc.files[relative]:
                kind, name = cursor.kind, L.spelling(cursor)
                if kind > 500 or macos_unavailable(cursor):
                    continue
                if kind == D.INTERFACE and any(m.kind != D.CLASS_REF for m in L.children(cursor)):
                    if f"_OBJC_CLASS_$_{name}" in self.exports:
                        self.classes[name] = cursor
                        self.defining.add(relative)
                    else:
                        self.undefined.append(name)
                elif kind == D.CATEGORY:
                    owner = next((L.spelling(m) for m in L.children(cursor) if m.kind == D.CLASS_REF), "")
                    self.categories.setdefault(owner, []).append(cursor)
                elif kind in (D.FUNCTION, D.VARIABLE):
                    if lib.clang_Cursor_getStorageClass(cursor) == 3 or lib.clang_getCursorLinkage(cursor) != 4:
                        continue
                    if kind == D.FUNCTION and lib.clang_Cursor_isFunctionInlined(cursor):
                        continue
                    symbol = L.text(lib.clang_Cursor_getMangling(cursor)) or "_" + name
                    if symbol in self.exports:
                        self.defining.add(relative)
                        if kind == D.VARIABLE and self.objc.errors and L.spelling(cursor) in self.objc.macros:
                            continue  # A function whose name a header read earlier turned into something else.
                        (self.functions if kind == D.FUNCTION else self.data).setdefault(symbol, cursor)
                    else:
                        self.undefined.append(name)
        # The conditions of what only one architecture exports.
        self.only, self.intel_classes, self.intel_categories, self.intel_functions = {}, {}, {}, {}
        if self.intel:
            there = {}
            for relative, entries in self.intel[0].files.items():
                for _, cursor in entries:
                    if cursor.kind == D.INTERFACE and any(m.kind != D.CLASS_REF for m in L.children(cursor)):
                        if not macos_unavailable(cursor) and f"_OBJC_CLASS_$_{L.spelling(cursor)}" in self.intel_exports:
                            self.intel_classes[L.spelling(cursor)] = cursor
                    elif cursor.kind == D.CATEGORY and not macos_unavailable(cursor):
                        owner = next((L.spelling(m) for m in L.children(cursor) if m.kind == D.CLASS_REF), "")
                        self.intel_categories.setdefault(owner, []).append(cursor)
                    if (cursor.kind in (D.FUNCTION, D.VARIABLE) and not macos_unavailable(cursor)
                            and lib.clang_Cursor_getStorageClass(cursor) != 3 and lib.clang_getCursorLinkage(cursor) == 4
                            and not (cursor.kind == D.FUNCTION and lib.clang_Cursor_isFunctionInlined(cursor))):
                        symbol = L.text(lib.clang_Cursor_getMangling(cursor)) or "_" + L.spelling(cursor)
                        if symbol in self.intel_exports:
                            there.setdefault(symbol, cursor)
            here = self.functions | self.data
            self.intel_functions = {symbol: cursor for symbol, cursor in there.items() if cursor.kind == D.FUNCTION}
            self.only = {s: "!__x86_64__" for s in here if s not in there} | {s: "__x86_64__" for s in there if s not in here}
            for symbol in set(there) - set(here):
                (self.functions if there[symbol].kind == D.FUNCTION else self.data)[symbol] = there[symbol]

    def superclasses(self, name):
        while name:
            cursor = next(iter(self.interfaces(name)), None)
            if cursor is None:
                return
            name = next((L.spelling(m) for m in L.children(cursor) if m.kind == D.SUPERCLASS_REF), "")
            if name:
                yield name

    def interfaces(self, name):
        """The definition of a class in any header."""
        if not hasattr(self, "all_interfaces"):
            self.all_interfaces, self.all_protocols = {}, {}

            def walk(cursor):
                for child in L.children(cursor):
                    if child.kind == D.LINKAGE:
                        walk(child)
                    elif child.kind in (D.INTERFACE, D.PROTOCOL) and any(m.kind != D.CLASS_REF for m in L.children(child)):
                        table = self.all_interfaces if child.kind == D.INTERFACE else self.all_protocols
                        table.setdefault(L.spelling(child), child)

            walk(lib.clang_getTranslationUnitCursor(self.objc.unit))
        return [self.all_interfaces[name]] if name in self.all_interfaces else []

    def required(self, cursor, seen):
        """The members that adopting the protocols of a class or protocol requires."""
        for reference in L.children(cursor):
            name = L.spelling(reference)
            if reference.kind != D.PROTOCOL_REF or name in seen or name == "NSObject":
                continue
            seen.add(name)
            protocol = self.all_protocols.get(name)
            if protocol is None:
                continue
            yield from self.required(protocol, seen)
            for member in members(protocol):
                if not lib.clang_Cursor_isObjCOptional(member):
                    yield member

    def member_stubs(self, member, done):
        """The bodies of one member, for the selectors `done` does not have yet."""
        if macos_unavailable(member) or "unavailable" in tidy(pretty(member)).replace("API_UNAVAILABLE", "").replace(
                "NS_SWIFT_UNAVAILABLE", ""):
            return
        if member.kind == D.PROPERTY:
            sign, getter, setter = accessors(member)
            spelled = tidy(type_text(lib.clang_getCursorType(member)), bare=True)
            if (sign, getter) not in done:
                done.add((sign, getter))
                yield sign, getter, f"{sign} ({spelled}){getter}"
            if setter and (sign, setter) not in done:
                done.add((sign, setter))
                yield sign, setter, f"{sign} (void){setter}({spelled})value"
            return
        sign, name = "-" if member.kind == D.INSTANCE_METHOD else "+", L.spelling(member)
        if (sign, name) in done:
            return
        done.add((sign, name))
        text = tidy(re.sub(r"^@(optional|required)\s*", "", pretty(member)), bare=True).rstrip("; ")
        yield sign, name, text

    def erased(self, name, bodies):
        """The bodies without the types an implementation cannot name: the type parameters of a
        generic class, and the classes macOS does not have."""
        if not hasattr(self, "absent"):
            self.interfaces("")
            self.absent = [L.spelling(cursor) for entries in self.objc.files.values() for _, cursor in entries
                           if cursor.kind == D.INTERFACE and macos_unavailable(cursor)]
        if self.absent:
            bodies = [re.sub(rf"\b(?:{'|'.join(self.absent)}) \*", "id ", body).replace("id >", "id>").replace("id )", "id)")
                      for body in bodies]
        definition = next(iter(self.interfaces(name)), None)
        parameters = [L.spelling(m) for m in L.children(definition) if m.kind == 27] if definition is not None else []
        if not parameters:
            return bodies
        return [re.sub(rf"\b(?:__kindof )?(?:{'|'.join(parameters)})\b", "id", body) for body in bodies]

    def undeclared_protocols(self):
        """The protocols a class here adopts though the headers only name them: the class still refers to them."""
        found = set()
        for name, cursor in self.classes.items():
            for source in [cursor, *self.categories.get(name, [])]:
                for reference in L.children(source):
                    if reference.kind == D.PROTOCOL_REF:
                        protocol = lib.clang_getCursorReferenced(reference)
                        if lib.clang_Cursor_isNull(lib.clang_getCursorDefinition(protocol)):
                            found.add(L.spelling(reference))
        return [f"// The headers only name this protocol.\n@protocol {name}\n@end\n" for name in sorted(found)]

    def function_body(self, cursor):
        text = tidy(pretty(cursor), bare=True).rstrip("; ")
        text = re.sub(r"^extern\s+", "", text)
        text = re.sub(r"\s*\basm\(\"[^\"]*\"\)", "", text)
        text = self.name_parameters(cursor, text)
        overloadable = "__attribute__((overloadable)) " if "overloadable" in pretty(cursor) else ""
        return f"{overloadable}{text} {{ Stop(__func__); }}"

    def class_bodies(self, name, classes, categories):
        """The headings of the methods that one architecture's class needs bodies for."""
        if name not in classes:
            return []
        done, bodies, inherited = set(), [], set()
        for parent in self.superclasses(name):
            self.required_names(self.all_interfaces.get(parent), inherited)
        declared = [classes[name], *categories.get(name, [])]
        for source in declared:
            for member in members(source):
                bodies += [text for _, _, text in self.member_stubs(member, done)]
        for source in declared:
            for member in self.required(source, set()):
                bodies += [text for sign, selector, text in self.member_stubs(member, done) if (sign, selector) not in inherited]
        return self.erased(name, bodies)

    def stubs(self):
        """Sources/Placeholders.m."""
        self.interfaces("")
        implementations, foreign = self.undeclared_protocols(), {}
        for name in sorted(set(self.classes) | set(self.intel_classes)):
            here = self.class_bodies(name, self.classes, self.categories)
            there = self.class_bodies(name, self.intel_classes, self.intel_categories) if self.intel else here
            lines = [f"{body} {{ Stop(__func__); }}" if body in there or not there else
                     f"{guard('!__x86_64__')}\n{body} {{ Stop(__func__); }}\n#endif" for body in here]
            lines += [f"{body} {{ Stop(__func__); }}" if not here else
                      f"{guard('__x86_64__')}\n{body} {{ Stop(__func__); }}\n#endif" for body in there if body not in here]
            text = "\n".join([f"@implementation {name}", *lines, "@end"]) + "\n"
            only = None if not self.intel else ("__x86_64__" if name not in self.classes else
                                                "!__x86_64__" if name not in self.intel_classes else None)
            implementations.append(f"{guard(only)}\n{text}#endif\n" if only else text)
        for owner, cursors in sorted(self.categories.items()):
            if owner in self.classes or owner in self.undefined or (
                    owner in self.all_interfaces and macos_unavailable(self.all_interfaces[owner])):
                continue
            done = set()
            for category in cursors:
                for member in members(category):
                    foreign.setdefault(owner, []).extend(self.member_stubs(member, done))
        answered = self.probe_selectors(foreign)
        for owner, entries in foreign.items():
            bodies = [text for sign, selector, text in entries if (owner, sign, selector) in answered]
            self.unanswered += [f"{sign}[{owner} {selector}]" for sign, selector, _ in entries
                                if (owner, sign, selector) not in answered]
            if bodies:
                implementations.append(f"@implementation {owner} ({self.name}Placeholders)\n"
                                       + "".join(f"{b} {{ Stop(__func__); }}\n" for b in self.erased(owner, bodies)) + "@end\n")
        functions, self.separate = [], {}
        for symbol, cursor in sorted(self.functions.items()):
            condition, body = self.only.get(symbol), self.function_body(cursor)
            other = self.function_body(self.intel_functions[symbol]) if symbol in self.intel_functions else body
            if condition:
                body = f"{guard(condition)}\n{body}\n#endif"
            elif other != body:
                body = f"#ifndef __x86_64__\n{body}\n#else\n{other}\n#endif"
            header = os.path.relpath(os.path.realpath(L.filename(cursor)), self.objc.root)
            if self.objc.errors:
                self.separate.setdefault(header, []).append(body)
            else:
                functions.append(body)
        for header, bodies in self.separate.items():
            # A header may need what the one that includes it has included before.
            path = os.path.join(self.objc.root, header)
            above = [h for h in sorted(self.headers, key=lambda h: (h != f"{self.name}.h", h))
                     if h != header and not h.endswith("Macro.h") and self.objc.reaches(h, path)]
            self.separate[header] = self.source_file([f"#import <{self.name}/{(above or [header])[0]}>"], bodies, [])
        return self.source_file(self.prologue(), functions, implementations)

    def source_file(self, prologue, functions, implementations):
        opening = [f"// Placeholder bodies for what {self.name} declares and this repository has not written yet.",
                   "// Written by Scripts/scaffold-framework.py.", *prologue]
        lines = ["#include <stdio.h>", "#include <stdlib.h>", "",
                 "__attribute__((noreturn, unused)) static void Stop(const char *name) {",
                 f'    fprintf(stderr, "{self.name}: %s is not implemented\\n", name);', "    abort();", "}", ""]
        text = "\n".join(lines + functions) + "\n\n" + "\n".join(implementations)
        return "\n".join(opening) + "\n" + without_macros(self.untag(text), self.objc.macros).rstrip() + "\n"

    def untag(self, text):
        return re.sub(r"\b(?:struct|union|enum) (\w+)\b", lambda m: m.group(1) if m.group(1) in self.tagless else m.group(0), text)

    def required_names(self, cursor, into):
        if cursor is None:
            return
        for member in self.required(cursor, set()):
            if member.kind == D.PROPERTY:
                sign, getter, setter = accessors(member)
                into |= {(sign, getter), (sign, setter)}
            else:
                into.add(("-" if member.kind == D.INSTANCE_METHOD else "+", L.spelling(member)))

    def name_parameters(self, cursor, text):
        """A function's heading with a name for every parameter, which a definition needs."""
        count = lib.clang_Cursor_getNumArguments(cursor)
        arguments = [lib.clang_Cursor_getArgument(cursor, index) for index in range(max(count, 0))]
        if all(L.spelling(a) for a in arguments):
            return re.sub(r"\(\)$", "(void)", text)
        parameters = [named(tidy(type_text(lib.clang_getCursorType(a)), bare=True), L.spelling(a) or f"argument{i}")
                      for i, a in enumerate(arguments)]
        if lib.clang_isFunctionTypeVariadic(lib.clang_getCursorType(cursor)):
            parameters.append("...")
        result = tidy(type_text(lib.clang_getCursorResultType(cursor)), bare=True)
        return named(result, f"{L.spelling(cursor)}({', '.join(parameters)})")

    def prologue(self):
        """The imports of a source file, and the libraries its classes and constants come from."""
        used = set()
        for relative in self.objc.files:
            for included in self.objc.includes.get(os.path.join(self.objc.root, relative), []):
                match = re.search(r"/System/Library/Frameworks/(\w+)\.framework/", included)
                if match and match.group(1) != self.name and f"/{self.name}.framework/" not in included:
                    used.add(match.group(1))
        # A superclass, or a class with a category here, may come from a framework the headers only reach through another, or from a neighbour.
        self.interfaces("")
        for name in [*self.classes, *self.categories]:
            for parent_class in [name, *self.superclasses(name)]:
                path = os.path.realpath(L.filename(self.all_interfaces[parent_class])) if parent_class in self.all_interfaces else ""
                chain = re.findall(r"/(\w+)\.framework/", path)
                if chain and chain[-1] != self.name:
                    used.add(chain[-1] if f"/{chain[0]}.framework/" in str(self.directory) else chain[0])
        parent = self.directory.parent.parent.name.partition(".")[0] if self.directory.parent.name == "Frameworks" else ""
        used -= {parent, "Kernel", "DriverKit"}
        used |= {"Foundation"} if self.classes or self.categories else {"CoreFoundation"}
        chosen = [f"{self.name}.h"] if self.umbrella_covers() else sorted(self.headers, key=lambda h: (h != f"{self.name}.h", h))
        if self.objc.errors:
            # The SDK's own headers cannot all be imported together: only those with something to define are.
            chosen = [h for h in sorted(self.headers, key=lambda h: (h != f"{self.name}.h", h)) if h in self.defining]
        imports = [f"#import <{self.name}/{h}>" for h in chosen]
        links = [f'__asm__(".linker_option \\"-framework\\", \\"{name}\\"");' for name in sorted(used)
                 if (TARGET.sdk / f"System/Library/Frameworks/{name}.framework/{name}.tbd").exists()
                 or (self.directory.parent / f"{name}.framework/{name}.tbd").exists()]
        return imports + ["", "// The frameworks the headers build on."] + links + [""]

    def umbrella_covers(self):
        """Whether the umbrella header brings in every other one."""
        if f"{self.name}.h" not in self.headers:
            return False
        return all(self.objc.reaches(f"{self.name}.h", os.path.join(self.objc.root, h)) for h in self.headers)

    # What the installed library answers

    def run_probe(self, lines):
        """Compiles and runs a program that opens the installed library."""
        source = ["#import <Foundation/Foundation.h>", "#import <objc/runtime.h>", "#include <dlfcn.h>", "#include <string.h>",
                  "static void hex(const char *n, NSString *v) { printf(\"%s string \", n);",
                  "  for (const char *p = v.UTF8String; p && *p; p++) printf(\"%02x\", (unsigned char)*p); printf(\"\\n\"); }",
                  "int main(void) { @autoreleasepool { void *p;",
                  f'  void *library = dlopen("{self.install_name}", RTLD_NOW); if (!library) return 0;',
                  *lines, "} return 0; }"]
        with tempfile.TemporaryDirectory(prefix="scaffold-probe-") as scratch:
            path, binary = pathlib.Path(scratch) / "probe.m", pathlib.Path(scratch) / "probe"
            path.write_text("\n".join(source) + "\n")
            subprocess.run(["xcrun", "clang", "-w", "-framework", "Foundation", str(path), "-o", str(binary)], check=True)
            result = subprocess.run([str(binary)], capture_output=True, text=True, timeout=60)
        if result.returncode:
            print(f"{self.name}: the probe of the installed library ended with {result.returncode}", file=sys.stderr)
        return result.stdout.splitlines()

    def probe_selectors(self, foreign):
        """Which of the methods declared on other frameworks' classes the system's class has.
        The rest are informal protocols: programs implement them, and may ask whether an object does."""
        self.unanswered = []
        lines = []
        for owner, entries in foreign.items():
            for sign, selector, _ in entries:
                target = f'objc_getClass("{owner}")' if sign == "-" else f'object_getClass((id)objc_getClass("{owner}"))'
                lines.append(f'  if (class_getInstanceMethod({target}, sel_registerName("{selector}"))) puts("{owner} {sign} {selector}");')
        return {tuple(line.split(" ")) for line in self.run_probe(lines)} if lines else set()

    def leaves(self, type_, path):
        """The scalar parts of a constant, as (path, kind)."""
        canonical = lib.clang_getCanonicalType(type_)
        text = type_text(canonical).replace("const ", "").replace("volatile ", "").strip()
        cursor = lib.clang_getTypeDeclaration(canonical)
        if re.search(r"\b(__CFString|NSString)\b", text) and text.count("*") == 1:
            return [(path, "string")]
        if text in ("float", "double"):
            return [(path, "real")]
        if cursor.kind == D.ENUM or re.fullmatch(r"(unsigned |signed )?(char|short|int|long|long long)|_Bool|bool", text):
            return [(path, "integer")]
        size = lib.clang_getArraySize(canonical)
        if size > 0:
            element = lib.clang_getArrayElementType(canonical)
            return [leaf for i in range(size) for leaf in self.leaves(element, f"{path}[{i}]")]
        if cursor.kind == D.STRUCT and "*" not in text:
            fields = [f for f in L.children(cursor) if f.kind == D.FIELD]
            return [leaf for f in fields for leaf in self.leaves(lib.clang_getCursorType(f), f"{path}.{L.spelling(f)}")]
        return [(path, "other")]

    def offset(self, type_, path):
        """The byte offset and size of a leaf inside a constant."""
        base = 0
        for name, index in re.findall(r"\.(\w+)|\[(\d+)\]", path):
            type_ = lib.clang_getCanonicalType(type_)
            if index:
                type_ = lib.clang_getArrayElementType(type_)
                base += int(index) * lib.clang_Type_getSizeOf(type_)
            else:
                field = next(f for f in L.children(lib.clang_getTypeDeclaration(type_)) if L.spelling(f) == name)
                base += lib.clang_Cursor_getOffsetOfField(field) // 8
                type_ = lib.clang_getCursorType(field)
        return base, lib.clang_Type_getSizeOf(lib.clang_getCanonicalType(type_)), type_text(lib.clang_getCanonicalType(type_))

    def constants_file(self):
        """Sources/PlaceholderData.m."""
        plans, lines = {}, []
        self.unvalued = []
        for symbol, cursor in sorted(self.data.items()):
            type_ = lib.clang_getCursorType(cursor)
            leaves = self.leaves(type_, "")
            plans[symbol] = leaves
            if not leaves or any(kind == "other" for _, kind in leaves):
                continue
            lines.append(f'  p = dlsym(library, "{symbol[1:]}"); if (p) {{')
            for path, kind in leaves:
                base, size, text = self.offset(type_, path)
                at, label = f"((char *)p + {base})", f"{symbol}{path}"
                if kind == "string":
                    lines.append(f'    {{ id v = *(id *){at}; if ([v isKindOfClass:NSString.class]) hex("{label}", v);'
                                 f' else if (!v) puts("{label} nil"); }}')
                elif kind == "real":
                    lines.append(f'    printf("{label} real %.17g\\n", (double)*({"float" if size == 4 else "double"} *){at});')
                else:
                    unsigned = "unsigned" in text or "ool" in text
                    integer = f"{'u' if unsigned else ''}int{size * 8}_t"
                    lines.append(f'    printf("{label} integer %{"llu" if unsigned else "lld"}\\n", '
                                 f'({"unsigned " if unsigned else ""}long long)*({integer} *){at});')
            lines.append("  }")
        values = {}
        for line in self.run_probe(lines) if lines else []:
            label, kind, *rest = line.split(" ")
            values[label] = (kind, rest[0] if rest else "")
        out = [f"// The constants {self.name} exports, with the values the installed library holds.",
               "// Written by Scripts/scaffold-framework.py.", *self.prologue()]
        if "___CFConstantStringClassReference" in self.exports:
            out.append("// Every constant string points here for its class, which there is none of yet.\n"
                       "void *__CFConstantStringClassReference[24];")
        for symbol, cursor in sorted(self.data.items()):
            text = re.sub(r"^\s*extern\s+", "", tidy(pretty(cursor), bare=True)).rstrip("; ")
            text = re.sub(r"\s*\basm\(\"[^\"]*\"\)", "", text)
            type_ = lib.clang_getCursorType(cursor)
            initial = self.initializer(type_, symbol, "", values, "NSString" in type_text(lib.clang_getCanonicalType(type_)))
            if initial is None:
                self.unvalued.append(L.spelling(cursor))
                if plans[symbol] == [("", "string")]:
                    # Newer than this machine's library, or empty there: its own name stands in.
                    literal = json.dumps(L.spelling(cursor))
                    initial = f"@{literal}" if "NSString" in type_text(lib.clang_getCanonicalType(type_)) else f"CFSTR({literal})"
                    if values.get(symbol, ("",))[0] == "nil":
                        initial = "0"
            if D._encoding(cursor).startswith("r") and "const" not in text:
                text = f"const {text}"
            line = f"{text} = {initial};" if initial is not None else f"{text};"
            out.append(f"{guard(self.only[symbol])}\n{line}\n#endif" if symbol in self.only else line)
        return without_macros(self.untag("\n".join(out)), self.objc.macros).rstrip() + "\n"

    def initializer(self, type_, symbol, path, values, objc):
        leaves = self.leaves(type_, path)
        if leaves == [(path, leaves[0][1])] if leaves else False:
            kind, value = values.get(symbol + path, (None, None))
            if kind == "string":
                text = bytes.fromhex(value).decode("utf-8", "replace")
                literal = json.dumps(text, ensure_ascii=False).replace("\\u007f", "\\x7f")
                return f"@{literal}" if objc else f"CFSTR({literal})"
            if kind == "real":
                return {"inf": "__builtin_inf()", "-inf": "-__builtin_inf()"}.get(value, "__builtin_nan(\"\")" if "nan" in value else value)
            if kind == "integer":
                return "(-9223372036854775807LL - 1)" if value == "-9223372036854775808" else value + ("ULL" if int(value) > 2**63 - 1 else "")
            return None
        canonical = lib.clang_getCanonicalType(type_)
        size = lib.clang_getArraySize(canonical)
        if size > 0:
            element = lib.clang_getArrayElementType(canonical)
            parts = [self.initializer(element, symbol, f"{path}[{i}]", values, objc) for i in range(size)]
        else:
            fields = [f for f in L.children(lib.clang_getTypeDeclaration(canonical)) if f.kind == D.FIELD]
            parts = [self.initializer(lib.clang_getCursorType(f), symbol, f"{path}.{L.spelling(f)}", values, objc) for f in fields]
        return None if not parts or None in parts else "{" + ", ".join(parts) + "}"

    # Files

    def write_headers(self, include):
        shutil.rmtree(include, ignore_errors=True)
        self.tagless.clear()
        for relative in self.headers:
            path = include / self.name / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(self.header(relative) if relative in self.objc.files else "#pragma once\n")

    def compare(self, include, target=TARGET):
        """The declarations that differ between the SDK's headers and the ones written."""
        arguments = target.clang_arguments() + ["-F", str(self.directory.parent), "-F", str(self.directory / "Frameworks")]
        theirs, theirs_errors = D.scan(self.name, self.headers, arguments, [self.directory / "Headers"])
        ours, errors = D.scan(self.name, self.headers, ["-I", str(include), *arguments], [include / self.name])
        known = {error.partition("error: ")[2] for error in theirs_errors}
        errors = [error for error in errors if error.partition("error: ")[2] not in known]
        missing = sorted(set(theirs) - set(ours))
        extra = sorted(set(ours) - set(theirs))
        differing = sorted(key for key in set(theirs) & set(ours) if theirs[key] != ours[key])
        return theirs, ours, missing, extra, differing, errors

    def write(self, base):
        include = base / "include"
        self.write_headers(include)
        theirs, ours, missing, extra, differing, errors = self.compare(include)
        packed = {key.split(" ", 1)[1]: theirs[key]["align"] for key in differing if theirs[key]["kind"] in ("struct", "union")}
        if packed:
            self.packed = packed
            self.write_headers(include)
            theirs, ours, missing, extra, differing, errors = self.compare(include)
        there = self.compare(include, INTEL)
        different = {symbol for key, entry in (theirs | there[0]).items() for symbol in D.symbols_of(key, entry)
                     if (key in theirs and symbol in self.exports) != (key in there[0] and symbol in self.intel_exports)}
        if different or any(there[2:]):
            self.packed_intel = dict(self.packed)
            self.intel = [Unit(self.name, self.directory, self.headers, objc, INTEL) for objc in (True, False)]
            self.write_headers(include)
            theirs, ours, missing, extra, differing, errors = self.compare(include)
            there = self.compare(include, INTEL)
            packed = {key.split(" ", 1)[1]: there[0][key]["align"] for key in there[4] if there[0][key]["kind"] in ("struct", "union")}
            if packed:
                self.packed_intel |= packed
                self.write_headers(include)
                there = self.compare(include, INTEL)
        for found, other in zip((missing, extra, differing, errors), there[2:]):
            found += [f"{entry} (x86_64)" for entry in other if entry not in found]
        umbrella = f'umbrella header "{self.name}/{self.name}.h"' if self.umbrella_covers() else f'umbrella "{self.name}"'
        (include / "module.modulemap").write_text(f"module {self.name} {{\n    {umbrella}\n    export *\n    module * {{ export * }}\n}}\n")
        self.collect()
        sources, self.unanswered = base / "Sources", []
        for stale in [*sources.glob("Placeholder*.m"), base / "Reexports"]:
            stale.unlink(missing_ok=True)
        if self.has_library:
            sources.mkdir(parents=True, exist_ok=True)
            text = self.stubs()
            for header, contents in self.separate.items():
                (sources / f"Placeholders-{pathlib.PurePath(header).stem}.m").write_text(contents)
            if self.classes or not self.separate:
                (sources / "Placeholders.m").write_text(text)
        if self.data:
            (sources / "PlaceholderData.m").write_text(self.constants_file())
        else:
            self.unvalued = []
        public = [pathlib.PurePath(name).name for name in self.reexports
                  if "/PrivateFrameworks/" not in name and "/SubFrameworks/" not in name and not name.endswith(".dylib") and ".framework/" in name]
        if public:
            (base / "Reexports").write_text("\n".join(sorted(public)) + "\n")
        (base / "README.md").write_text(self.readme(public))
        return {"framework": self.name, "headers": len(self.headers), "classes": len(self.classes),
                "functions": len(self.functions), "data": len(self.data), "declarations": len(theirs),
                "missing": missing, "extra": extra, "differing": differing, "errors": errors,
                "sdk_errors": self.objc.errors, "unvalued": self.unvalued, "unanswered": self.unanswered,
                "undefined": len(self.undefined)}

    def readme(self, public):
        lines = [f"# {self.name}", "",
                 f"The public C and Objective-C interface of {self.name} for 64-bit macOS. "
                 + ("Nothing in it has behavior yet:\nevery function and method stops the program when it is called."
                    if self.has_library else "It is headers only: the SDK has no library for it."),
                 "", "## What is here", "",
                 f"- {len(self.headers)} header{'s' * (len(self.headers) > 1)}, with the declarations the SDK fixes."]
        if self.has_library:
            lines.append(f"- Placeholders for {len(self.classes)} class{'es' * (len(self.classes) != 1)} and "
                         f"{len(self.functions)} function{'s' * (len(self.functions) != 1)} (`Sources/Placeholders.m`).")
        if self.data:
            lines.append(f"- {len(self.data)} constants, with the values the system's library holds (`Sources/PlaceholderData.m`).")
        if public:
            lines.append(f"- It re-exports {', '.join(sorted(public))}, as the system's does.")
        gaps = []
        if self.inline_functions:
            gaps.append(f"- Inline functions, which compile into the program: {self.listed(self.inline_functions)}.")
        if self.function_macros:
            gaps.append(f"- Function-like macros: {self.listed(self.function_macros)}.")
        if self.unvalued:
            gaps.append(f"- Constants whose value could not be read here: {self.listed(self.unvalued)}.")
        if self.unanswered:
            gaps.append("- Methods declared on other frameworks' classes that the system's classes do not have, since programs "
                        f"implement them, are declared only: {self.listed(self.unanswered)}.")
        if self.undefined:
            gaps.append(f"- Declarations the SDK's stub does not export are declared only: {self.listed(self.undefined)}.")
        gaps.append("- Exports that no public header declares, and any Swift interface.")
        build = [] if not self.has_library else [
                  f"FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh {self.name} .build/scaffolds/{self.name}"]
        lines += ["", "## What is not", "", *gaps, "", "## Checking", "", "```sh", *build,
                  f"Scripts/check-scaffold.py {self.name}", "```"]
        return "\n".join(lines) + "\n"

    @staticmethod
    def listed(names):
        names = sorted(set(names))
        shown = ", ".join(f"`{n}`" for n in names[:12])
        return shown + (f" and {len(names) - 12} more" if len(names) > 12 else "")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("frameworks", nargs="+")
    parser.add_argument("--force", action="store_true", help="write over a framework that has a folder")
    parser.add_argument("--report", type=pathlib.Path, help="a directory for a JSON report of each framework")
    arguments = parser.parse_args()
    failed = False
    for name in arguments.frameworks:
        base = ROOT / "Frameworks" / name
        if base.exists() and not arguments.force:
            raise SystemExit(f"{base.relative_to(ROOT)} exists; --force writes over it")
        report = Scaffold(name).write(base)
        if arguments.report:
            arguments.report.mkdir(parents=True, exist_ok=True)
            (arguments.report / f"{name}.json").write_text(json.dumps(report, indent=1) + "\n")
        problems = {key: len(report[key]) for key in ("missing", "extra", "differing", "errors")}
        failed |= any(problems.values())
        print(f"{name}: {report['headers']} headers, {report['classes']} classes, {report['functions']} functions, "
              f"{report['data']} constants; declarations " + ", ".join(f"{v} {k}" for k, v in problems.items()))
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
