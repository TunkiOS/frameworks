#!/usr/bin/env python3
"""Writes the placeholder declarations of AppKit: what the SDK declares and
the hand-written headers of Frameworks/AppKit/include/AppKit do not yet.

Usage: Scripts/appkit-placeholders.py [--target arm64-macos]

Reads the declarations (never the comments) of the SDK's AppKit headers
through libclang, compares them with what the hand-written headers declare,
and writes

  include/AppKit/AppKitPlaceholders.h   the missing declarations
  Sources/Placeholders.m                bodies that stop the program

A class that is not written yet gets an Objective-C placeholder here;
once its behavior is written in Swift, its declarations move into a
hand-written header and the next run no longer lists them. A protocol the
hand-written headers declare gets its missing members added in place.
The data symbols come from Sources/PlaceholderData.m, which is written by
Scripts/appkit-placeholder-data.py.

The headers serve Mac Catalyst as well, as the SDK's do: a placeholder the SDK
does not declare for Catalyst is marked unavailable there, and one that names
an image or a color names UIKit's on Catalyst. That needs the Catalyst scans of
the SDK's AppKit and UIKit too (abi-inventory.py scan --framework AppKit --target arm64-maccatalyst,
and the same for UIKit): on Catalyst the SDK declares the text system in UIKit.
What UIKit's headers declare for Catalyst and AppKit's do not there (the text
system, Auto Layout, the collection layout classes and the rest the two
frameworks share) is written for macOS only, under #if !TARGET_OS_IPHONE, with
the enumerations named ahead for the declarations that mention them: a Catalyst
program has those types from UIKit's headers, and one declaration of each.
"""
import argparse
import json
import ctypes as c
import os
import pathlib
import re
import shutil
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "Scripts" / "abi-inventory"))
from abi import declarations, libclang as L, sdk  # noqa: E402

lib = L.library()
lib.clang_getCursorPrintingPolicy.restype = c.c_void_p
lib.clang_getCursorPrintingPolicy.argtypes = [L.Cursor]
lib.clang_getCursorPrettyPrinted.restype = L.String
lib.clang_getCursorPrettyPrinted.argtypes = [L.Cursor, c.c_void_p]
lib.clang_getTypeSpelling.restype = L.String
lib.clang_getTypeSpelling.argtypes = [L.Type]
lib.clang_Cursor_getObjCPropertyAttributes.restype = c.c_uint
lib.clang_getCanonicalType.restype = L.Type
lib.clang_getCanonicalType.argtypes = [L.Type]

MARKER = "AppKitPlaceholders.h"
INCLUDE = ROOT / "Frameworks/AppKit/include/AppKit"
HEADER = INCLUDE / MARKER
TYPES = INCLUDE / "AppKitPlaceholderTypes.h"
# What the SDK's AppKit declares for Mac Catalyst (abi-inventory.py scan --target arm64-maccatalyst).
CATALYST = ROOT / ".build/abi-inventory/sdk/arm64-maccatalyst/AppKit.json"
# What the SDK's UIKit declares for Mac Catalyst (abi-inventory.py scan --framework UIKit --target arm64-maccatalyst).
CATALYST_UIKIT = ROOT / ".build/abi-inventory/sdk/arm64-maccatalyst/UIKit.json"
UNAVAILABLE_ON_CATALYST = "API_UNAVAILABLE(macCatalyst)"


def mac_only(text):
    """The declaration for macOS programs only."""
    return "#if !TARGET_OS_IPHONE\n" + text.rstrip("\n") + "\n#endif\n"


def from_uikit(catalyst, key):
    """Whether a Mac Catalyst program has the declaration from UIKit's headers and not from AppKit's."""
    return catalyst is not None and key in CATALYST_UIKIT_DECLARATIONS and key not in catalyst


def class_from_uikit(catalyst, name):
    """Whether UIKit's headers define the class for Mac Catalyst. A class of another framework that
    UIKit only extends has no superclass in its scan."""
    return from_uikit(catalyst, f"class {name}") and "superclass" in CATALYST_UIKIT_DECLARATIONS[f"class {name}"]


ENUM_TAG = re.compile(r"^enum\b[^;{]*\{")
ENUM_NAME = re.compile(r"^(?:typedef )?enum\b[^;{]*?(\w+)(?: :| \w+(?: __attribute__|;))")
STRING_TYPE = re.compile(r"typedef NSString \*(\w+) __attribute__")
# The string types of the shared classes that no declaration of AppKit's names on Mac Catalyst. They are
# UIKit's alone there: Swift makes one structure of two declarations of such a type, and it can be the one
# made from AppKit's, without the availability UIKit's states.
UIKIT_STRING_TYPES = {"NSDataAssetName", "NSTextEffectStyle", "NSTextHighlightColorScheme", "NSTextHighlightStyle",
                      "NSTextLayoutSectionKey", "NSTextListMarkerFormat", "NSTextTabOptionKey"}
MEMBER_NAME = re.compile(r'\s*__attribute__\(\(swift_name\("(\w+)\.\w+"\)\)\)')


def in_class_of_uikit(catalyst, text):
    """Whether Swift finds the type inside a class which on Mac Catalyst UIKit defines or extends,
    and AppKit does not define: NSLayoutConstraint.Orientation, say."""
    member = MEMBER_NAME.search(text)
    owner = f"class {member.group(1)}" if member else None
    return owner in CATALYST_UIKIT_DECLARATIONS and "superclass" not in catalyst.get(owner, {})


def catalyst_types(catalyst, types):
    """The type declarations with those Mac Catalyst has from UIKit's headers left to macOS: their
    enumerations, structures and the constants that take an enumerator's value. An enumeration stays
    named for Catalyst, with its width, by the declaration the printer writes ahead of its typedef,
    and a structure by its typedef, so that the declarations which mention them compile there.

    AppKit's own enumerations that Swift finds inside one of UIKit's classes are there without that
    name. The SDK has none of them for Catalyst, and the Swift compiler does not come to an end of a
    class's members that UIKit and such an enumeration of AppKit's both give: with one of them, the
    symbol graph of a UIKit that imports AppKit, which Scripts/check-framework-abi.sh reads, is never
    written (found by experiment with Swift 6.4.4)."""
    if catalyst is None:
        return types

    def theirs(names):
        return any(from_uikit(catalyst, f"enumerator {n}") for n in names)

    def defines_theirs(text):
        return ENUM_TAG.match(text) and theirs(re.findall(r"^\s*(\w+)\s*(?:=|,|$)", text, re.M))

    own = {ENUM_NAME.match(t).group(1) for t in types if ENUM_TAG.match(t) and ENUM_NAME.match(t) and not defines_theirs(t)}
    result = []
    for text in types:
        structure = re.match(r"struct (\w+)\s*\{", text)
        if defines_theirs(text):
            result.append(mac_only(text))
        elif (string := STRING_TYPE.match(text)) and string.group(1) in UIKIT_STRING_TYPES:
            result.append(mac_only(text))
        elif structure and from_uikit(catalyst, f"struct {structure.group(1)}"):
            result.append(mac_only(text))
        elif text.startswith("static const") and theirs(re.findall(r"\w+", text.partition("=")[2])):
            result.append(mac_only(text))
        elif (name := ENUM_NAME.match(text)) and name.group(1) in own and in_class_of_uikit(catalyst, text):
            plain = MEMBER_NAME.sub("", text)
            result.append("#if !TARGET_OS_IPHONE\n" + text.rstrip("\n") + "\n#else\n" + plain.rstrip("\n") + "\n#endif\n")
        else:
            result.append(text)
    return result


def catalyst_view(catalyst, key, text):
    """The declaration as Mac Catalyst programs see it. What Catalyst has from UIKit's headers is
    for macOS only; what else the SDK does not declare for Catalyst is unavailable there; what it
    does, and that names an image or a color, names UIKit's on Catalyst, as the SDK's headers do."""
    body = text[:-1].rstrip() if text.endswith(";") else text
    if catalyst is None:
        return f"{body};"
    if from_uikit(catalyst, key):
        return f"#if !TARGET_OS_IPHONE\n{body};\n#endif"
    if key not in catalyst:
        return f"{body} {UNAVAILABLE_ON_CATALYST};"
    if re.search(r"\bNS(Image|Color)\b", body):
        uikit = re.sub(r"\bNS(Image|Color)\b", r"UI\1", body)
        return f"#if !TARGET_OS_IPHONE\n{body};\n#else\n{uikit};\n#endif"
    return f"{body};"


# AppKit's own protocols on macOS, by name; filled in from the macOS scan.
MAC_PROTOCOLS = set()
# What the SDK's UIKit declares for Mac Catalyst; filled in from its scan. The text system's classes and
# protocols are there on Catalyst, not in AppKit, and a Catalyst program has them all the same.
CATALYST_UIKIT_DECLARATIONS = {}


def catalyst_protocols(catalyst, name, adopted):
    """The protocols of the list that the class adopts on Mac Catalyst too, and the others.
    A class the SDK's AppKit does not declare for Catalyst keeps the protocols Catalyst has, in AppKit
    or in UIKit; the others are AppKit's own that Catalyst lacks, and some are marked unavailable there."""
    if catalyst is None:
        return adopted, []
    if f"class {name}" not in catalyst:
        shared = CATALYST_UIKIT_DECLARATIONS
        there = set(shared.get(f"class {name}", {}).get("protocols", []))
        gone = [p for p in adopted if p in MAC_PROTOCOLS and p not in there
                and f"protocol {p}" not in catalyst and f"protocol {p}" not in shared]
        return [p for p in adopted if p not in gone], gone
    there = set(catalyst[f"class {name}"].get("protocols", []))
    return [p for p in adopted if p in there], [p for p in adopted if p not in there]
STUBS = ROOT / "Frameworks/AppKit/Sources/Placeholders.m"

(STRUCT, UNION, ENUM, FIELD, ENUMERATOR, FUNCTION, VARIABLE) = 2, 3, 5, 6, 7, 8, 9
(INTERFACE, CATEGORY, PROTOCOL, PROPERTY, IVAR, IMETHOD, CMETHOD) = range(11, 18)
TYPEDEF, LINKAGE, SUPERCLASS_REF, PROTOCOL_REF, CLASS_REF = 20, 23, 40, 41, 42
TYPE_PARAM = 27
ATTRIBUTE_KEEP = ("enum_extensibility", "flag_enum", "swift_wrapper", "swift_newtype", "swift_name",
                  "swift_bridged_typedef")


def api_notes(target):
    """The Swift names the SDK's API notes give to types and constants:
    {section: {name: {SwiftName, SwiftWrapper, SwiftImportAsNonGeneric}}}.
    Only the entries of the top level count, not those of a Swift version or those of members."""
    path = sdk.framework_directory(target, "AppKit") / "Headers" / "AppKit.apinotes"
    notes, section, current = {}, None, None
    for line in path.read_text().splitlines():
        m = re.match(r"^([A-Za-z]+):\s*$", line)
        if m:
            section, current = m.group(1), None
            continue
        if section not in ("Classes", "Protocols", "Tags", "Typedefs", "Globals"):
            continue
        m = re.match(r"^- Name:\s*(\S+)\s*$", line)
        if m:
            current = notes.setdefault(section, {}).setdefault(m.group(1), {})
            continue
        m = re.match(r"^  (SwiftName|SwiftWrapper|SwiftImportAsNonGeneric):\s*(\S+)\s*$", line)
        if m and current is not None:
            current[m.group(1)] = m.group(2).strip("'\"")
    return notes


def swift_named_types(types, notes):
    """The type declarations with the Swift names the API notes give them."""
    tags, typedefs = notes.get("Tags", {}), notes.get("Typedefs", {})
    result = []
    for text in types:
        first, _, rest = text.partition("\n")
        name = re.search(r"\b(\w+)(?:\s+__attribute__\(\(.*\)\))*\s*;$", first.strip()) if first.startswith("typedef") else None
        tag = re.match(r"^(?:enum|struct|union)\b.*?\b(\w+)\s*(?::\s*\w+\s*)?(?:\{|;)?\s*$", first)
        entry = {**tags, **typedefs}.get(name.group(1)) if name else (tags.get(tag.group(1)) if tag else None)
        if entry:
            if entry.get("SwiftWrapper") == "none":
                text = re.sub(r"__attribute__\(\((?:swift_wrapper|swift_newtype)\(\w+\)\)\)\s*", "", text)
            swift = entry.get("SwiftName")
            if swift and swift != (name or tag).group(1) and "swift_name" not in first:
                attribute = f'__attribute__((swift_name("{swift}")))'
                if name:
                    first = re.sub(r"\s*;$", f" {attribute};", first.rstrip())
                else:
                    first = re.sub(rf"\b{tag.group(1)}\b", f"{attribute} {tag.group(1)}", first, count=1)
                text = first + ("\n" + rest if rest else "")
        result.append(text)
    return result


# The enumerator of a type written here whose Swift name isn't the one Swift makes of it ("srgb").
ENUMERATOR_SWIFT_NAMES = {"NSDisplayGamutSRGB": "sRGB"}


def swift_named_enumerators(types):
    """The enumerations with the names of ENUMERATOR_SWIFT_NAMES on their enumerators."""
    pattern = re.compile(r"^(\s+(" + "|".join(ENUMERATOR_SWIFT_NAMES) + r"))(?=\s*(?:=|,|$))", re.M)
    return [pattern.sub(lambda m: f'{m.group(1)} __attribute__((swift_name("{ENUMERATOR_SWIFT_NAMES[m.group(2)]}")))', t)
            if ENUM_TAG.match(t) else t for t in types]


ENUM_WITH_SWIFT_NAME = re.compile(r'^enum\b[^;{]*?__attribute__\(\(swift_name\("[^"]*"\)\)\)[^;{]*?(\w+) :', re.M)
ENUM_TYPEDEF = re.compile(r'^(typedef enum (\w+) \2) __attribute__\(\(swift_name\("[^"]*"\)\)\);', re.M)


def once_named(types):
    """The declarations with a Swift name on an enumeration and not again on the typedef of the same name.
    Given both, the Swift compiler does not come to an end of the members of the class the name is in
    (found by experiment with Swift 6.4.4 and Xcode 27.3's)."""
    named = {n for t in types for n in ENUM_WITH_SWIFT_NAME.findall(t)}
    return [ENUM_TYPEDEF.sub(lambda m: f"{m.group(1)};" if m.group(2) in named else m.group(0), t) for t in types]


TYPED_CONSTANT = re.compile(r"^(static const (\w+) \w+ = )(\w+);", re.M)


def cast_constants(types, unnamed):
    """The constants with a cast to their type, for the types that have one whose value is an enumerator of an
    unnamed enumeration: C++ does not turn that into the type."""
    needed = {m.group(2) for t in types for m in TYPED_CONSTANT.finditer(t) if m.group(3) in unnamed}
    return [TYPED_CONSTANT.sub(lambda m: f"{m.group(1)}({m.group(2)}){m.group(3)};" if m.group(2) in needed else m.group(0), t)
            for t in types]


def plain_numbers(text):
    """The declaration with its numbers as a person writes them: the printer gives a floating-point value all the
    digits of its binary form, and spells out the names of the limits."""
    def number(match):
        value = float(match.group(1))
        if match.group(2):
            return "FLT_MAX" if value == 3.40282347e38 else match.group(0)
        return "DBL_MAX" if value == sys.float_info.max else repr(value)

    # The largest NSUInteger, which is the one integer written as a sum.
    text = re.sub(r"\(\d+L \* 2UL \+ 1UL\)", "NSUIntegerMax", text)
    return re.sub(r"(?<=[= ])(\d+\.\d+(?:E[-+]?\d+)?)(F?)\b", number, text)


def declaration_head(text):
    """The line that opens an interface or a protocol, with the attributes the printer puts above it."""
    lines = text.split("\n")
    index = next((i for i, l in enumerate(lines) if l.lstrip().startswith(("@interface", "@protocol"))), 0)
    return " ".join(l.strip() for l in lines[:index + 1])


def pretty(cursor):
    return L.text(lib.clang_getCursorPrettyPrinted(cursor, lib.clang_getCursorPrintingPolicy(cursor)))


def strip_attributes(text):
    """The declaration without its attributes and availability macros,
    keeping the ones that give an enum its kind."""
    out, i = [], 0
    while i < len(text):
        if text.startswith("__attribute__((", i):
            depth, j = 2, i + len("__attribute__((")
            while depth and j < len(text):
                depth += (text[j] == "(") - (text[j] == ")")
                j += 1
            body = text[i + len("__attribute__(("):j - 2]
            if body.startswith(ATTRIBUTE_KEEP):
                out.append(text[i:j])
            i = j
        else:
            out.append(text[i])
            i += 1
    text = re.sub(r'(enum_extensibility|swift_wrapper|swift_newtype)\("(\w+)"\)', r"\1(\2)", "".join(out))
    text = re.sub(r"\b(API_[A-Z_]+|NS_[A-Z_]+|APPKIT_EXTERN|APPKIT_[A-Z_]+)\b(\([^()]*(\([^()]*\))*[^()]*\))?", "", text)
    text = re.sub(r"^\s*@(required|optional)\s*", "", text)
    text = re.sub(r"\s*_Nonnull(\s+\w+\[)", r"\1", text)
    text = re.sub(r"[ \t]+\n", "\n", text)
    return re.sub(r" {2,}", " ", text)


def declared_in(cursor, prefixes, cache):
    file = L.filename(cursor)
    if file not in cache:
        cache[file] = bool(file) and os.path.realpath(file).startswith(prefixes)
    return cache[file]


def parse(source, arguments):
    index = lib.clang_createIndex(0, 0)
    unit = c.c_void_p()
    with tempfile.TemporaryDirectory(prefix="appkit-placeholders-") as directory:
        path = pathlib.Path(directory) / "scan.m"
        path.write_text(source)
        full = ["-x", "objective-c", "-fobjc-arc", "-fblocks", "-ferror-limit=0", "-w",
                "-resource-dir", L.resource_directory(), *arguments]
        array = (c.c_char_p * len(full))(*[a.encode() for a in full])
        status = lib.clang_parseTranslationUnit2(index, str(path).encode(), array, len(array),
                                                 None, 0, 0x40, c.byref(unit))
        assert status == 0, status
    return unit


def top_cursors(unit, prefixes):
    cache = {}

    def walk(cursor):
        for child in L.children(cursor):
            if child.kind == LINKAGE:
                yield from walk(child)
            elif declared_in(child, prefixes, cache):
                yield child

    yield from walk(lib.clang_getTranslationUnitCursor(unit))


def defined_names(unit, prefixes):
    """Every name the hand-written headers define at file scope."""
    names = set()
    for cursor in top_cursors(unit, prefixes):
        if cursor.kind == ENUM:
            for child in L.children(cursor):
                if child.kind == ENUMERATOR:
                    names.add(L.spelling(child))
        name = L.spelling(cursor)
        if name and cursor.kind in (TYPEDEF, STRUCT, UNION, ENUM, FUNCTION, VARIABLE, INTERFACE, PROTOCOL):
            names.add(name)
    return names


def type_text(type_):
    return L.text(lib.clang_getTypeSpelling(type_))


def named(type_spelling, name):
    """A declaration of `name` with the spelled type, for block and function pointers."""
    match = re.match(r"^(.*\(\^[^)]*?)\)(\(.*\).*)$", type_spelling)
    if match:
        return f"{match.group(1)}{name}){match.group(2)}"
    return f"{type_spelling} {name}"


def member_key(owner, cursor):
    name = L.spelling(cursor)
    if cursor.kind in (IMETHOD, CMETHOD):
        return f"method {'-' if cursor.kind == IMETHOD else '+'}[{owner} {name}]"
    bits = lib.clang_Cursor_getObjCPropertyAttributes(cursor, 0)
    sign = "+" if bits & (1 << 12) else "-"
    return f"property {sign}[{owner} {name}]"


PROPERTY_BITS = ["readonly", "getter", "assign", "readwrite", "retain", "copy", "nonatomic", "setter",
                 "atomic", "weak", "strong", "unsafe_unretained", "class"]
NULLABILITY = ("nullable", "nonnull", "null_resettable", "null_unspecified")


def clean_property(text, cursor):
    """The property as written: the attributes the declaration names, which the
    printer pads with the ones it implies, and a block type with its name inside."""
    bits = lib.clang_Cursor_getObjCPropertyAttributes(cursor, 0)
    written = []
    for index, name in enumerate(PROPERTY_BITS):
        if not bits & (1 << index):
            continue
        if name == "getter":
            name = "getter=" + L.text(lib.clang_Cursor_getObjCPropertyGetterName(cursor))
        elif name == "setter":
            name = "setter=" + L.text(lib.clang_Cursor_getObjCPropertySetterName(cursor))
        written.append(name)
    m = re.match(r"^@property(?:\(([^)]*)\))?\s*(.*)$", text, re.S)
    assert m, text
    given = [a.strip() for a in (m.group(1) or "").split(",")]
    written += [a for a in given if a.startswith(NULLABILITY)]
    rest = m.group(2)
    # A block property is printed with its name after the whole type.
    block = re.match(r"^(.*?\(\^[^()]*?)\)(\(.*\))\s+(\w+);?$", rest, re.S)
    if block:
        rest = f"{block.group(1)}{block.group(3)}){block.group(2)};"
    return f"@property({', '.join(written)}) {rest}" if written else f"@property {rest}"


class Output:
    def __init__(self, missing_keys, defined):
        self.missing, self.defined = missing_keys, defined
        self.header, self.stubs, self.types = [], [], []
        self.type_params = set()
        self.unnamed, self.options = set(), set()
        self.declared_classes = set()
        self.protocol_additions = {}
        self.forward_classes, self.forward_protocols = [], []
        self.catalyst = None

    # -- members

    def method_stub(self, text):
        body = strip_attributes(text).strip()
        body = body.rstrip(";").rstrip()
        return f"{body} {{ AppKitPlaceholder(__func__); }}\n"

    def property_stub(self, cursor, owner_class):
        """Accessors for a property that has no storage of its own."""
        bits = lib.clang_Cursor_getObjCPropertyAttributes(cursor, 0)
        readonly = bits & (1 << 0)
        is_class = bits & (1 << 12)
        getter = L.text(lib.clang_Cursor_getObjCPropertyGetterName(cursor))
        setter = L.text(lib.clang_Cursor_getObjCPropertySetterName(cursor))
        type_ = type_text(lib.clang_getCursorType(cursor))
        sign = "+" if is_class else "-"
        out = f"{sign} ({type_}){getter} {{ AppKitPlaceholder(__func__); }}\n"
        if not readonly:
            out += f"{sign} (void){setter}({type_})value {{ AppKitPlaceholder(__func__); }}\n"
        return out

    def selectors(self, member):
        if member.kind == PROPERTY:
            bits = lib.clang_Cursor_getObjCPropertyAttributes(member, 0)
            sign = "+" if bits & (1 << 12) else "-"
            names = [L.text(lib.clang_Cursor_getObjCPropertyGetterName(member))]
            if not bits & 1:
                names.append(L.text(lib.clang_Cursor_getObjCPropertySetterName(member)))
        else:
            sign = "-" if member.kind == IMETHOD else "+"
            names = [L.spelling(member)]
        return sign, names

    def inherited(self, owner, member):
        """Whether a hand-written superclass already declares the selector, so that the
        class gets an implementation from it."""
        sign, names = self.selectors(member)
        parent = self.superclasses.get(owner)
        while parent:
            if any((sign, parent, n) in self.taken for n in names):
                return True
            parent = self.superclasses.get(parent)
        return False

    def is_taken(self, owner, member):
        """Whether the hand-written headers declare one of the selectors, as a method or a property."""
        if owner.startswith("<"):
            return False
        if member.kind == PROPERTY:
            bits = lib.clang_Cursor_getObjCPropertyAttributes(member, 0)
            sign = "+" if bits & (1 << 12) else "-"
            names = [L.text(lib.clang_Cursor_getObjCPropertyGetterName(member))]
            if not bits & 1:
                names.append(L.text(lib.clang_Cursor_getObjCPropertySetterName(member)))
        else:
            sign = "-" if member.kind == IMETHOD else "+"
            names = [L.spelling(member)]
        return any((sign, owner, n) in self.taken for n in names)

    def accessors(self, children):
        """The accessor methods of the properties among the children: the property declares them."""
        names = set()
        for member in children:
            if member.kind == PROPERTY:
                bits = lib.clang_Cursor_getObjCPropertyAttributes(member, 0)
                kind = CMETHOD if bits & (1 << 12) else IMETHOD
                names.add((kind, L.text(lib.clang_Cursor_getObjCPropertyGetterName(member))))
                if not bits & 1:
                    names.add((kind, L.text(lib.clang_Cursor_getObjCPropertySetterName(member))))
        return names

    def members(self, cursor, owner, new_class):
        header, stubs = [], []
        children = L.children(cursor)
        implicit = self.accessors(children)
        for member in children:
            if member.kind not in (IMETHOD, CMETHOD, PROPERTY):
                continue
            if member.kind != PROPERTY and (member.kind, L.spelling(member)) in implicit:
                continue
            if lib.clang_getCursorAvailability(member) == 2:
                continue
            if member_key(owner, member) not in self.missing or self.is_taken(owner, member):
                continue
            text = strip_attributes(pretty(member)).strip()
            inherited = self.inherited(owner, member)
            if member.kind == PROPERTY:
                text = clean_property(text, member)
                bits = lib.clang_Cursor_getObjCPropertyAttributes(cursor_of(member), 0)
                is_class = bool(bits & (1 << 12))
                if inherited and new_class and not is_class:
                    stubs.append(f"@dynamic {L.spelling(member)};\n")
                if not inherited and (not new_class or is_class):
                    stubs.append(self.property_stub(member, owner))
            elif not inherited:
                stubs.append(self.method_stub(pretty(member)))
            # A class Catalyst has from UIKit is for macOS only as a whole, with its members as they are.
            view = None if class_from_uikit(self.catalyst, owner) else self.catalyst
            header.append(catalyst_view(view, member_key(owner, member), text))
        return header, stubs

    # -- entities

    def interface(self, cursor):
        name = L.spelling(cursor)
        children = L.children(cursor)
        if not any(m.kind != CLASS_REF for m in children):
            return
        self.type_params.update(L.spelling(m) for m in children if m.kind == TYPE_PARAM)
        if f"class {name}" in self.missing:
            first = declaration_head(strip_attributes(pretty(cursor)).strip())
            # The printer leaves out a protocol that is only declared ahead at that point.
            adopted, elsewhere = catalyst_protocols(self.catalyst, name, self.class_protocols.get(name, []))
            first = re.sub(r"<[^>]*>\s*$", "", first).rstrip()
            if adopted:
                first += "<" + ", ".join(adopted) + ">"
            shared = class_from_uikit(self.catalyst, name)
            if self.catalyst is not None and f"class {name}" not in self.catalyst and not shared:
                first = f"{UNAVAILABLE_ON_CATALYST} " + first
            entry = self.notes.get("Classes", {}).get(name, {})
            swift = entry.get("SwiftName")
            if swift and swift != name and "swift_name" not in first:
                first = f'__attribute__((swift_name("{swift}"))) ' + first
            header, stubs = self.members(cursor, name, True)
            self.forward_classes.append(name)
            self.declared_classes.add(name)
            text = first + "\n" + "\n".join(header) + ("\n" if header else "") + "@end\n"
            self.header.append(mac_only(text) if shared else text)
            if elsewhere:
                self.header.append(f"#if !TARGET_OS_IPHONE\n@interface {name} (AppKitMacProtocols) <{', '.join(elsewhere)}>\n@end\n#endif\n")
            self.stubs.append(f"@implementation {name}\n" + "".join(stubs) + "@end\n")
        else:
            self.category_members(cursor, name)

    def category(self, cursor):
        owner = next((L.spelling(m) for m in L.children(cursor) if m.kind == CLASS_REF), "")
        self.category_members(cursor, owner)

    def category_members(self, cursor, owner):
        header, stubs = self.members(cursor, owner, False)
        if not header:
            return
        entry = self.categories.setdefault(owner, ([], []))
        entry[0].extend(header)
        entry[1].extend(stubs)

    def protocol(self, cursor):
        name = L.spelling(cursor)
        children = L.children(cursor)
        if not children:
            return
        owner = f"<{name}>"
        lines, last = [], None
        implicit = self.accessors(children)
        for member in children:
            if member.kind not in (IMETHOD, CMETHOD, PROPERTY):
                continue
            if member.kind != PROPERTY and (member.kind, L.spelling(member)) in implicit:
                continue
            if lib.clang_getCursorAvailability(member) == 2 or member_key(owner, member) not in self.missing:
                continue
            optional = bool(lib.clang_Cursor_isObjCOptional(member))
            text = strip_attributes(pretty(member)).strip()
            if member.kind == PROPERTY:
                text = clean_property(text, member)
            if optional != last:
                lines.append("@optional" if optional else "@required")
                last = optional
            view = None if from_uikit(self.catalyst, f"protocol {name}") else self.catalyst
            lines.append(catalyst_view(view, member_key(owner, member), text))
        if f"protocol {name}" in self.missing:
            first = declaration_head(strip_attributes(pretty(cursor)).strip())
            swift = self.notes.get("Protocols", {}).get(name, {}).get("SwiftName")
            if swift and swift != name:
                first = f'__attribute__((swift_name("{swift}"))) ' + first
            self.forward_protocols.append(name)
            text = first + "\n" + "\n".join(lines) + ("\n" if lines else "") + "@end\n"
            self.header.append(mac_only(text) if from_uikit(self.catalyst, f"protocol {name}") else text)
        elif lines:
            self.protocol_additions[name] = lines

    def record(self, cursor):
        kind, name = cursor.kind, L.spelling(cursor)
        if kind in (FUNCTION,):
            if name in self.defined or f"function {name}" not in self.missing:
                return
            if lib.clang_Cursor_isFunctionInlined(cursor) or lib.clang_Cursor_getStorageClass(cursor) == 3:
                return
            text = strip_attributes(pretty(cursor)).strip()
            text = re.sub(r"^extern\s+", "", text)
            self.header.append(catalyst_view(self.catalyst, f"function {name}", "extern " + text) + "\n")
            self.function_stub(cursor, text)
        elif kind == VARIABLE and lib.clang_Cursor_getStorageClass(cursor) == 3:
            # A static constant: every includer has its own copy.
            if name not in self.defined:
                self.types.append(strip_attributes(pretty(cursor)).strip() + ";\n")
        elif kind == VARIABLE:
            if name in self.defined or f"data {name}" not in self.missing:
                return
            text = strip_attributes(pretty(cursor)).strip()
            text = re.sub(r"^extern\s+", "", text)
            # The name programs written in Swift know the constant by goes on the declaration only.
            swift = self.notes.get("Globals", {}).get(name, {}).get("SwiftName")
            named = f'{text.rstrip(";").rstrip()} __attribute__((swift_name("{swift}")))' if swift else text
            self.header.append(catalyst_view(self.catalyst, f"data {name}", "extern " + named) + "\n")
            canonical = type_text(lib.clang_getCanonicalType(lib.clang_getCursorType(cursor)))
            self.data.append((name, text, canonical))
        elif kind == ENUM:
            constants = [(L.spelling(ch), lib.clang_getEnumConstantDeclValue(ch))
                         for ch in L.children(cursor) if ch.kind == ENUMERATOR
                         and lib.clang_getCursorAvailability(ch) != 2]
            text = strip_attributes(pretty(cursor)).strip()
            if not text:
                return
            if "flag_enum" in text:
                self.options.add(name)
            absent = [(n, v) for n, v in constants if n not in self.defined]
            if (name and name in self.defined) or len(absent) != len(constants):
                # The type or some of its constants are written already: the rest
                # become constants of an unnamed enumeration of the same width.
                if "{" not in text or not absent:
                    return
                under = re.search(r":\s*([A-Za-z_]\w*)\s*\{", text)
                width = f" : {under.group(1)}" if under else ""
                body = ",\n".join(f" {n} = {v}" for n, v in absent)
                self.types.append(f"enum{width} {{\n{body}\n}};\n")
                if name not in self.options:  # In C++ a type of options is its integer type.
                    self.unnamed.update(n for n, _ in absent)
                return
            self.types.append(text + ";\n")
        elif kind == TYPEDEF:
            if name in self.defined:
                return
            text = strip_attributes(pretty(cursor)).strip()
            self.types.append(text + ";\n")
        elif kind in (STRUCT, UNION):
            if not name or name.startswith("(") or name in self.defined:
                return
            text = strip_attributes(pretty(cursor)).strip()
            if text:
                self.types.append(text + ";\n")

    @staticmethod
    def type_names(text):
        """The names a type declaration introduces: its tag, typedef name and constants."""
        text = re.sub(r"\s*__attribute__\(\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)\)", "", text)
        names = set(re.findall(r"\btypedef\b.*?\b(\w+)\s*;?$", text.split("\n")[0]))
        names.update(re.findall(r"^\s*(\w+)\s*(?:=|,|$)", text, re.M))
        names.update(re.findall(r"\b(?:enum|struct|union)\s+(?:__attribute__\(\(\w+(?:\(\w+\))?\)\)\s*)*(\w+)", text))
        names.update(re.findall(r"\bconst\s+\w+\s*\*?\s*(\w+)\s*=", text))
        names.update(re.findall(r"\(\^(\w+)\)", text))
        names.update(re.findall(r"(\w+)\s*;$", text.strip()))
        return names

    def function_stub(self, cursor, text):
        self.function_stubs.append(text + " { AppKitPlaceholder(__func__); }\n")


def cursor_of(cursor):
    return cursor


SPECIAL = {
    "NSApp": "__kindof NSApplication *NSApp = nil;",
    "NSFontIdentityMatrix": "static const CGFloat AppKitIdentityMatrix[6] = {1, 0, 0, 1, 0, 0};\n"
                            "const CGFloat * _Nonnull NSFontIdentityMatrix = AppKitIdentityMatrix;",
    "NSDirectionalEdgeInsetsZero": "const NSDirectionalEdgeInsets NSDirectionalEdgeInsetsZero = {0, 0, 0, 0};",
}
# Constants AppKit re-exports from UIFoundation, which defines them.
LOWER_FRAMEWORK_DATA = {"NSAdaptiveImageGlyphAttributeName"}
DATA_STUBS = ROOT / "Frameworks/AppKit/Sources/PlaceholderData.m"


def write_data(data, target):
    """The constants of the SDK's AppKit with the values the installed library holds.
    Reading an exported constant is observing the library through its public interface."""
    data = [each for each in data if each[0] not in LOWER_FRAMEWORK_DATA]
    kinds = {}
    for name, text, canonical in data:
        if name in SPECIAL:
            continue
        if "double" in canonical or "float" in canonical:
            kinds[name] = "d"
        elif "unsigned" in canonical:
            kinds[name] = "u"
        else:
            kinds[name] = "s"
    probe = ["#import <Foundation/Foundation.h>", "#import <dlfcn.h>",
             "int main(void) {",
             "  void *h = dlopen(\"/System/Library/Frameworks/AppKit.framework/AppKit\", RTLD_NOW);",
             "  NSMutableDictionary *out = [NSMutableDictionary new]; void *p;"]
    for name, kind in sorted(kinds.items()):
        probe.append(f'  p = dlsym(h, "{name}"); fprintf(stderr, "{name}\\n");')
        read = {"s": "*(NSString *__unsafe_unretained *)p", "d": "@(*(double *)p)", "u": "@(*(unsigned long *)p)"}[kind]
        check = "[v isKindOfClass:[NSString class]] || [v isKindOfClass:[NSNumber class]]"
        probe.append(f'  if (p) {{ id v = {read}; if ({check}) out[@"{name}"] = v; }}')
    probe += ["  NSData *j = [NSJSONSerialization dataWithJSONObject:out options:NSJSONWritingSortedKeys error:nil];",
              "  fwrite(j.bytes, 1, j.length, stdout); return 0; }"]
    with tempfile.TemporaryDirectory(prefix="appkit-probe-") as directory:
        source = pathlib.Path(directory) / "probe.m"
        source.write_text("\n".join(probe))
        binary = pathlib.Path(directory) / "probe"
        import subprocess
        subprocess.run(["xcrun", "clang", "-fobjc-arc", "-framework", "Foundation", str(source), "-o", str(binary)], check=True)
        result = subprocess.run([binary], capture_output=True)
        assert result.returncode == 0, result.stderr.decode().splitlines()[-3:]
        values = json.loads(result.stdout)
    lines = ["// Exported constants of AppKit, with the values the installed library holds.",
             "// Written by Scripts/appkit-placeholders.py.",
             "#import <TargetConditionals.h>", "#if TARGET_OS_OSX", "#import <AppKit/AppKit.h>", ""]
    unknown = []
    for name, text, _canonical in data:
        text = re.sub(r"^(extern\s+)", "", text)
        if name in SPECIAL:
            lines.append(SPECIAL[name])
        elif name not in values:
            # Not exported by the installed library under this name: its own name stands in.
            unknown.append(name)
            lines.append(f'{text} = @"{name}";')
        elif kinds[name] == "s":
            escaped = json.dumps(values[name], ensure_ascii=False)
            lines.append(f"{text} = @{escaped};")
        elif kinds[name] == "d":
            lines.append(f"{text} = {values[name]!r};")
        else:
            lines.append(f"{text} = {values[name]};")
    lines.append("\n#endif")
    DATA_STUBS.write_text("\n".join(lines) + "\n")
    print(f"{len(data)} constants, {len(unknown)} not found in the installed library: {unknown[:5]}")


def protocol_cursors(unit):
    """Every protocol the SDK declares, by name."""
    found = {}

    def walk(cursor):
        for child in L.children(cursor):
            if child.kind == LINKAGE:
                walk(child)
            elif child.kind == PROTOCOL and L.children(child):
                found.setdefault(L.spelling(child), child)

    walk(lib.clang_getTranslationUnitCursor(unit))
    return found


def required_members(name, protocols, seen):
    """The members a class that adopts the protocol must answer: its required ones and those of the protocols it adopts."""
    if name in seen or name == "NSObject" or name not in protocols:
        return []
    seen.add(name)
    members = []
    cursor = protocols[name]
    for child in L.children(cursor):
        if child.kind == PROTOCOL_REF:
            members += required_members(L.spelling(child), protocols, seen)
    children = L.children(cursor)
    accessor = set()
    for child in children:
        if child.kind == PROPERTY:
            bits = lib.clang_Cursor_getObjCPropertyAttributes(child, 0)
            kind = CMETHOD if bits & (1 << 12) else IMETHOD
            accessor.add((kind, L.text(lib.clang_Cursor_getObjCPropertyGetterName(child))))
            if not bits & 1:
                accessor.add((kind, L.text(lib.clang_Cursor_getObjCPropertySetterName(child))))
    for child in children:
        if child.kind not in (IMETHOD, CMETHOD, PROPERTY):
            continue
        if child.kind != PROPERTY and (child.kind, L.spelling(child)) in accessor:
            continue
        if lib.clang_getCursorAvailability(child) == 2 or lib.clang_Cursor_isObjCOptional(child):
            continue
        members.append(child)
    return members


def lower_framework_classes():
    """The classes AppKit shares with UIKit, which the frameworks under both implement with all
    their members: AppKit has no body to give for them (Scripts/check-shared-class-headers.py
    checks that the lower framework declares what AppKit's headers do)."""
    found = set()
    for framework in ("UIFoundation", "CollectionViewCore", "CoreAutoLayout"):
        for header in (ROOT / "Frameworks" / framework / "include").rglob("*.h"):
            found.update(re.findall(r"^@interface (\w+)(?:<[^>]*>)? *:", header.read_text(), re.M))
    return found


def conformance_stubs(out, manifest, ours, missing, unit):
    """Bodies for the members of the protocols the classes adopt, so that a class which
    says it conforms answers every required message. A message the class, or a class
    above it, already answers is left alone."""
    protocols = protocol_cursors(unit)
    declared = {}
    for key, entry in manifest["declarations"].items():
        if entry["kind"] == "method":
            m = re.match(r"method ([-+])\[(\S+) (.*)\]$", key)
            declared[(m.group(1), m.group(2), m.group(3))] = True
        elif entry["kind"] == "property":
            m = re.match(r"property ([-+])\[(\S+) (.*)\]$", key)
            for name in (entry.get("getter"), entry.get("setter")):
                if name:
                    declared.setdefault((m.group(1), m.group(2), name), True)
    classes = {k.split(" ", 1)[1]: v for k, v in manifest["declarations"].items() if v["kind"] == "class"}

    def chain(name):
        while name:
            yield name
            name = classes.get(name, {}).get("superclass")

    def depth(name):
        return len(list(chain(name)))

    adopted_cache = {}

    def answered_by_adoption(owner):
        """The selectors of the required members of the protocols a hand-written class
        says it adopts, which that class answers itself."""
        if owner not in adopted_cache:
            answered = set()
            for protocol in ours.get(f"class {owner}", {}).get("protocols", []):
                for member in required_members(protocol, protocols, set()):
                    sign, names = out.selectors(member)
                    answered.update((sign, n) for n in names)
            adopted_cache[owner] = answered
        return adopted_cache[owner]

    emitted = set()
    result = []
    lower = lower_framework_classes()
    for name in sorted(classes, key=lambda n: (depth(n), n)):
        if name in lower:
            continue
        entry = classes[name]
        hand = f"class {name}" in ours
        if not hand and name not in out.declared_classes:
            continue
        have = set(ours.get(f"class {name}", {}).get("protocols", []))
        adopted = [p for p in entry.get("protocols", []) if p not in have]
        if not adopted:
            continue
        body = ""
        for protocol in adopted:
            for member in required_members(protocol, protocols, set()):
                sign, names = out.selectors(member)
                if any((sign, owner, n) in declared or (sign, owner, n) in out.taken or (sign, owner, n) in emitted
                       for owner in chain(name) for n in names):
                    continue
                if any((sign, n) in answered_by_adoption(owner) for owner in chain(name) if owner != name for n in names):
                    continue
                for n in names:
                    emitted.add((sign, name, n))
                if member.kind == PROPERTY:
                    body += out.property_stub(member, name)
                else:
                    body += out.method_stub(pretty(member))
        body = body.replace("null_unspecified ", "")
        own = next((i for i, t in enumerate(out.stubs) if t.startswith(f"@implementation {name}\n")), None)
        if body and own is not None:
            out.stubs[own] = out.stubs[own][:-len("@end\n")] + body + "@end\n"
        elif body:
            result.append(f"@implementation {name} (AppKitProtocolStubs)\n{body}@end\n")
    return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--target", default="arm64-macos")
    options = parser.parse_args()
    target = sdk.TARGETS[options.target]
    arguments = target.clang_arguments()

    # What the hand-written headers declare: the umbrella without the placeholders.
    with tempfile.TemporaryDirectory(prefix="appkit-ours-") as temp:
        shutil.copytree(INCLUDE, pathlib.Path(temp) / "AppKit")
        for name in (MARKER, TYPES.name):
            (pathlib.Path(temp) / "AppKit" / name).unlink(missing_ok=True)
        umbrella = pathlib.Path(temp) / "AppKit" / "AppKit.h"
        umbrella.write_text("".join(l for l in umbrella.read_text().splitlines(True) if MARKER not in l and TYPES.name not in l))
        headers = declarations.headers_in(pathlib.Path(temp) / "AppKit")
        ours, _errors = declarations.scan("AppKit", headers, arguments + ["-I", temp],
                                          [pathlib.Path(temp) / "AppKit"])
        source = "".join(f"#import <AppKit/{h}>\n" for h in headers)
        unit = parse(source, arguments + ["-I", temp])
        prefix = (os.path.realpath(temp) + os.sep,)
        defined = defined_names(unit, prefix)

    taken = set()
    for key, entry in ours.items():
        if entry["kind"] == "method":
            m = re.match(r"method ([-+])\[(\S+) (.*)\]$", key)
            taken.add((m.group(1), m.group(2), m.group(3)))
        elif entry["kind"] == "property":
            m = re.match(r"property ([-+])\[(\S+) (.*)\]$", key)
            for name in (entry.get("getter"), entry.get("setter")):
                if name:
                    taken.add((m.group(1), m.group(2), name))
    sdk_dir = sdk.framework_directory(target, "AppKit") / "Headers"
    import json
    manifest = json.load(open(ROOT / ".build/abi-inventory/sdk" / options.target / "AppKit.json"))
    missing = {key for key in manifest["declarations"] if key not in ours}
    names = sorted(h for h in declarations.headers_in(sdk_dir) if h != "AppKit.h")
    sdk_unit = parse("#import <AppKit/AppKit.h>\n" + "".join(f"#import <AppKit/{h}>\n" for h in names), arguments)
    prefixes = (os.path.realpath(sdk_dir) + os.sep,)

    out = Output(missing, defined)
    out.taken = taken
    if not CATALYST.exists():
        sys.exit(f"{CATALYST} is missing: run Scripts/abi-inventory/abi-inventory.py scan --framework AppKit --target arm64-maccatalyst")
    out.catalyst = json.load(open(CATALYST))["declarations"]
    if not CATALYST_UIKIT.exists():
        sys.exit(f"{CATALYST_UIKIT} is missing: run Scripts/abi-inventory/abi-inventory.py scan --framework UIKit --target arm64-maccatalyst")
    CATALYST_UIKIT_DECLARATIONS.update(json.load(open(CATALYST_UIKIT))["declarations"])
    MAC_PROTOCOLS.update(k.split(" ", 1)[1] for k, v in manifest["declarations"].items() if v["kind"] == "protocol")
    out.notes = api_notes(target)
    out.class_protocols = {k.split(" ", 1)[1]: v.get("protocols", []) for k, v in manifest["declarations"].items()
                           if v["kind"] == "class"}
    out.superclasses = {k.split(" ", 1)[1]: v.get("superclass") for k, v in manifest["declarations"].items()
                        if v["kind"] == "class"}
    out.categories, out.data, out.function_stubs = {}, [], []
    categories_after = []
    for cursor in top_cursors(sdk_unit, prefixes):
        kind = cursor.kind
        if kind == INTERFACE:
            out.interface(cursor)
        elif kind == CATEGORY:
            out.category(cursor)
        elif kind == PROTOCOL:
            out.protocol(cursor)
        elif kind == CLASS_REF:
            out.forward_classes.append(L.spelling(cursor))
        elif kind == PROTOCOL_REF:
            out.forward_protocols.append(L.spelling(cursor))
        else:
            out.record(cursor)

    imports = set()
    for path in sorted(pathlib.Path(sdk_dir).glob("*.h")):
        for line in path.read_text(errors="ignore").splitlines():
            m = re.match(r"#\s*(?:import|include)\s+<((?!AppKit/)[A-Za-z]+/[^>]+)>", line)
            if m and not m.group(1).startswith(("os/", "mach/", "limits")):
                imports.add(m.group(1))
    frameworks = sorted(i for i in imports if i.split("/")[0] not in ("Foundation", "UIFoundation") and i != "ApplicationServices/ApplicationServices.h")

    # Protocols the SDK's classes adopt that the hand-written headers do not state.
    new_classes = set(out.forward_classes)
    for key, entry in sorted(manifest["declarations"].items()):
        if entry["kind"] != "class":
            continue
        name = key.split(" ", 1)[1]
        have = set(ours.get(key, {}).get("protocols", []))
        adopted = [p for p in entry.get("protocols", []) if p not in have]
        if adopted and (key in ours or key in missing) and not (key in missing and name in out.declared_classes):
            everywhere, elsewhere = catalyst_protocols(out.catalyst, name, adopted)
            if class_from_uikit(out.catalyst, name):
                # UIKit's headers state what the class adopts on Catalyst.
                everywhere, elsewhere = [], everywhere + elsewhere
            if everywhere:
                out.header.append(f"@interface {name} (AppKitProtocols) <{', '.join(everywhere)}>\n@end\n")
            if elsewhere:
                out.header.append(f"#if !TARGET_OS_IPHONE\n@interface {name} (AppKitMacProtocols) <{', '.join(elsewhere)}>\n@end\n#endif\n")
    protocol_stubs = conformance_stubs(out, manifest, ours, missing, sdk_unit)
    for owner, (header, _stubs) in sorted(out.categories.items()):
        text = f"@interface {owner} (AppKitPlaceholders)\n" + "\n".join(header) + "\n@end\n"
        # Informal protocols of every object stay out of Swift, where they would
        # clash with the methods of Swift classes that adopt the delegate protocols.
        if class_from_uikit(out.catalyst, owner):
            text = mac_only(text)
        out.header.append(f"#ifndef __swift__\n{text}#endif\n" if owner == "NSObject" else text)
    for owner, (_header, stubs) in sorted(out.categories.items()):
        if owner == "NSObject":
            continue  # Informal protocols: an object must not answer to what it does not implement.
        out.stubs.append(f"@implementation {owner} (AppKitPlaceholders)\n" + "".join(stubs) + "@end\n")

    out.stubs.extend(protocol_stubs)

    generic = set(out.type_params)
    if generic:
        pattern = re.compile(r"\b(" + "|".join(sorted(generic)) + r")\b")
        out.types = [pattern.sub("id", t) for t in out.types]
    # Types that name nothing the hand-written headers define come first, in a header the
    # hand-written ones may import; the others follow the hand-written headers.
    words = re.compile(r"[A-Za-z_]\w*")
    late_names, early, late = set(), [], []
    for text in out.types:
        used = set(words.findall(text))
        if used & defined or used & late_names:
            late.append(text)
            late_names.update(out.type_names(text))
        else:
            early.append(text)
    early, late = swift_named_types(early, out.notes), swift_named_types(late, out.notes)
    early, late = catalyst_types(out.catalyst, early), catalyst_types(out.catalyst, late)
    early, late = (cast_constants(once_named(swift_named_enumerators(t)), out.unnamed) for t in (early, late))
    early, late = [plain_numbers(t) for t in early], [plain_numbers(t) for t in late]
    # The only enumeration the SDK numbers by target; the printer shows the values of this one.
    target_values = ("{\n NSImageResizingModeTile = 0,\n NSImageResizingModeStretch = 1\n}",
                     "{\n#if TARGET_ABI_USES_IOS_VALUES\n NSImageResizingModeTile = 0,\n NSImageResizingModeStretch = 1\n"
                     "#else\n NSImageResizingModeStretch = 0,\n NSImageResizingModeTile = 1\n#endif\n}")
    early = [t.replace(*target_values) for t in early]
    late = [t.replace(*target_values) for t in late]
    prologue = ("#include <float.h>\n#import <Foundation/Foundation.h>\n#import <ApplicationServices/ApplicationServices.h>\n"
                + "".join(f"#import <{f}>\n" for f in frameworks))
    note = ("// Written by Scripts/appkit-placeholders.py from the SDK's declarations.\n")
    TYPES.write_text(
        note + "// The types that the placeholders, and the hand-written headers that name them, need.\n"
        + prologue + "\nNS_ASSUME_NONNULL_BEGIN\n\n"
        + "".join(f"@class {n};\n" for n in sorted(set(out.forward_classes)))
        + ("#if TARGET_OS_IPHONE\n@class UIImage, UIColor;\n#endif\n" if out.catalyst is not None else "")
        + "".join(f"@protocol {n};\n" for n in sorted(set(out.forward_protocols))) + "\n"
        + "\n".join(early) + "\nNS_ASSUME_NONNULL_END\n")
    # The printer decays an array parameter to a pointer; the SDK spells the array.
    out.header = [t.replace("NSRect * _Nonnull)exposedRects", "NSRect[_Nonnull 4])exposedRects") for t in out.header]
    HEADER.write_text(
        note + "// Declarations of the SDK that have no hand-written header yet; each is a placeholder\n"
        "// that stops the program when it is called.\n"
        "#import <AppKit/AppKitPlaceholderTypes.h>\n\nNS_ASSUME_NONNULL_BEGIN\n\n"
        + "\n".join(late) + "\n" + "\n".join(out.header) + "\nNS_ASSUME_NONNULL_END\n")
    out.stubs = [t.replace("NSRect * _Nonnull)exposedRects", "NSRect[_Nonnull 4])exposedRects") for t in out.stubs]
    if generic:
        out.stubs = [pattern.sub("id", t) for t in out.stubs]
        out.function_stubs = [pattern.sub("id", t) for t in out.function_stubs]
    STUBS.write_text(
        "// Placeholder bodies for AppKitPlaceholders.h. Written by Scripts/appkit-placeholders.py.\n"
        "#import <TargetConditionals.h>\n#if TARGET_OS_OSX\n#import <AppKit/AppKit.h>\n"
        "#import <AppKit/AppKitPlaceholders.h>\n\n"
        "__attribute__((noreturn)) static void AppKitPlaceholder(const char *name) {\n"
        "    fprintf(stderr, \"AppKit: %s is not implemented\\n\", name);\n    abort();\n}\n\n"
        + "".join(out.function_stubs) + "\n" + "\n".join(out.stubs) + "\n#endif\n")

    # Protocol members go into the hand-written headers, where the protocol is.
    for name, lines in out.protocol_additions.items():
        for path in sorted(INCLUDE.glob("*.h")):
            if path.name in (MARKER, TYPES.name):
                continue
            text = path.read_text()
            m = re.search(rf"^@protocol {name}\b[^;\n]*\n", text, re.M)
            if not m:
                continue
            end = text.index("\n@end", m.end() - 1)
            text = text[:end] + "\n" + "\n".join(lines) + text[end:]
            if "AppKitPlaceholderTypes.h" not in text:
                text = text.replace("\n#import", "\n#import <AppKit/AppKitPlaceholderTypes.h>\n#import", 1)
            path.write_text(text)
            break
    # What Swift cannot be told in a header: generic classes it imports without their parameters,
    # whether a placeholder or a hand-written header declares them.
    plain = sorted(n for n, e in out.notes.get("Classes", {}).items()
                   if e.get("SwiftImportAsNonGeneric") == "true" and (n in out.declared_classes or f"class {n}" in ours))
    (INCLUDE / "AppKit.apinotes").write_text(
        "# Written by Scripts/appkit-placeholders.py.\nName: AppKit\nClasses:\n"
        + "".join(f"- Name: {n}\n  SwiftImportAsNonGeneric: true\n" for n in plain))
    write_data(out.data, target)
    print(f"{len(missing)} missing; {len(out.header)} header entities; {len(out.data)} data")


if __name__ == "__main__":
    main()
