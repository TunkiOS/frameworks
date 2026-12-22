"""Collects the declarations a set of headers makes for one target:
classes, categories, protocols, selectors and their type encodings, C
functions and data, enum values and record layouts."""

import ctypes as c
import os
import pathlib
import tempfile

from . import libclang

STRUCT, UNION, ENUM, FIELD, ENUMERATOR, FUNCTION, VARIABLE = 2, 3, 5, 6, 7, 8, 9
INTERFACE, CATEGORY, PROTOCOL, PROPERTY, IVAR, INSTANCE_METHOD, CLASS_METHOD = range(11, 18)
TYPEDEF, LINKAGE, SUPERCLASS_REF, PROTOCOL_REF, CLASS_REF = 20, 23, 40, 41, 42
UNAVAILABLE = 2
_PROPERTY_ATTRIBUTES = ["readonly", "getter", "assign", "readwrite", "retain", "copy",
                        "nonatomic", "setter", "atomic", "weak", "strong",
                        "unsafe_unretained", "class"]


def _available(cursor):
    return libclang.library().clang_getCursorAvailability(cursor) != UNAVAILABLE


def _encoding(cursor):
    return libclang.text(libclang.library().clang_getDeclObjCTypeEncoding(cursor))


class Collector:
    """Accumulates declarations keyed by kind and qualified name."""

    def __init__(self):
        self.declarations = {}

    def add(self, kind, name, **facts):
        entry = self.declarations.setdefault(f"{kind} {name}", {"kind": kind})
        for key, value in facts.items():
            if isinstance(value, list):
                entry[key] = sorted(set(entry.get(key, [])) | set(value))
            elif value is not None:
                entry[key] = value

    def member(self, owner, cursor):
        """A method or property of a class or protocol."""
        lib = libclang.library()
        if not _available(cursor):
            return
        name = libclang.spelling(cursor)
        if cursor.kind in (INSTANCE_METHOD, CLASS_METHOD):
            sign = "-" if cursor.kind == INSTANCE_METHOD else "+"
            facts = {"encoding": _encoding(cursor)}
            if owner.startswith("<"):
                facts["optional"] = bool(lib.clang_Cursor_isObjCOptional(cursor))
            self.add("method", f"{sign}[{owner} {name}]", **facts)
        elif cursor.kind == PROPERTY:
            bits = lib.clang_Cursor_getObjCPropertyAttributes(cursor, 0)
            attributes = [n for i, n in enumerate(_PROPERTY_ATTRIBUTES) if bits & (1 << i)]
            facts = {"attributes": attributes, "encoding": _encoding(cursor),
                     "getter": libclang.text(lib.clang_Cursor_getObjCPropertyGetterName(cursor))}
            if "readonly" not in attributes:
                facts["setter"] = libclang.text(
                    lib.clang_Cursor_getObjCPropertySetterName(cursor))
            if owner.startswith("<"):
                facts["optional"] = bool(lib.clang_Cursor_isObjCOptional(cursor))
            sign = "+" if "class" in attributes else "-"
            self.add("property", f"{sign}[{owner} {name}]", **facts)

    def record(self, cursor, name):
        lib = libclang.library()
        kind = "struct" if cursor.kind == STRUCT else "union"
        type_ = lib.clang_getCursorType(cursor)
        size = lib.clang_Type_getSizeOf(type_)
        if size < 0:
            return  # opaque or incomplete
        fields = []
        for child in libclang.children(cursor):
            if child.kind != FIELD:
                continue
            field = [libclang.spelling(child), lib.clang_Cursor_getOffsetOfField(child)]
            width = lib.clang_getFieldDeclBitWidth(child)
            if width >= 0:
                field.append(width)
            fields.append(field)
        entry = self.declarations.setdefault(f"{kind} {name}", {"kind": kind})
        entry.update(size=size, align=lib.clang_Type_getAlignOf(type_), fields=fields)

    def top_level(self, cursor):
        lib = libclang.library()
        kind, name = cursor.kind, libclang.spelling(cursor)
        if kind == LINKAGE:
            for child in libclang.children(cursor):
                self.top_level(child)
            return
        if not _available(cursor):
            return
        if kind in (INTERFACE, CATEGORY, PROTOCOL):
            members = libclang.children(cursor)
            references = [libclang.spelling(m) for m in members if m.kind == PROTOCOL_REF]
            if kind == INTERFACE:
                if not any(m.kind != CLASS_REF for m in members):
                    return  # a forward declaration
                parent = next((libclang.spelling(m) for m in members
                               if m.kind == SUPERCLASS_REF), "")
                self.add("class", name, superclass=parent, protocols=references)
                owner = name
            elif kind == CATEGORY:
                owner = next((libclang.spelling(m) for m in members if m.kind == CLASS_REF), "")
                if references:
                    self.add("class", owner, protocols=references)
            else:
                if not members:
                    return  # a forward declaration
                self.add("protocol", name, protocols=references)
                owner = f"<{name}>"
            for member in members:
                if member.kind == IVAR and _available(member):
                    self.add("ivar", f"{owner}.{libclang.spelling(member)}",
                             encoding=_encoding(member))
                else:
                    self.member(owner, member)
        elif kind in (FUNCTION, VARIABLE):
            static = lib.clang_Cursor_getStorageClass(cursor) == 3
            if static or lib.clang_getCursorLinkage(cursor) != 4:
                return
            if kind == FUNCTION and lib.clang_Cursor_isFunctionInlined(cursor):
                return
            symbol = libclang.text(lib.clang_Cursor_getMangling(cursor)) or "_" + name
            self.add("function" if kind == FUNCTION else "data", name,
                     symbol=symbol, encoding=_encoding(cursor))
        elif kind == ENUM:
            size = lib.clang_Type_getSizeOf(lib.clang_getCursorType(cursor))
            for child in libclang.children(cursor):
                if child.kind == ENUMERATOR and _available(child):
                    self.add("enumerator", libclang.spelling(child),
                             value=lib.clang_getEnumConstantDeclValue(child), size=size)
        elif kind in (STRUCT, UNION):
            if name and not name.startswith("("):
                self.record(cursor, name)
        elif kind == TYPEDEF:
            # typedef struct { ... } Name; has its layout under the typedef.
            for child in libclang.children(cursor):
                inner = libclang.spelling(child)
                if child.kind in (STRUCT, UNION) and (not inner or "(" in inner or inner == name):
                    self.record(child, name)


def headers_in(directory):
    """Every header below a Headers directory, relative to it."""
    found = []
    for root, _, files in os.walk(directory, followlinks=True):
        for file in sorted(files):
            if file.endswith(".h"):
                found.append(os.path.relpath(os.path.join(root, file), directory))
    return sorted(found)


def scan(framework, headers, arguments, roots):
    """Parses `#import <framework/header>` for each header and returns the
    declarations located under one of `roots`, with the error count."""
    lib = libclang.library()
    umbrella = f"{framework}.h"
    # OpenGL's CGLMacro.h and its like turn function names into macros, which spoils the headers after them.
    ordered = sorted(headers, key=lambda header: (header != umbrella, header.endswith("Macro.h"), header))
    source = "".join(f"#import <{framework}/{header}>\n" for header in ordered)
    prefixes = tuple(os.path.realpath(root) + os.sep for root in roots)
    with tempfile.TemporaryDirectory(prefix="abi-scan-") as directory:
        path = pathlib.Path(directory) / "scan.m"
        path.write_text(source)
        all_arguments = ["-x", "objective-c", "-fobjc-arc", "-fblocks", "-ferror-limit=0", "-w",
                         "-resource-dir", libclang.resource_directory(), *arguments]
        array = (c.c_char_p * len(all_arguments))(*[a.encode() for a in all_arguments])
        index = lib.clang_createIndex(0, 0)
        unit = c.c_void_p()
        # 0x40: skip function bodies.
        status = lib.clang_parseTranslationUnit2(index, str(path).encode(), array, len(array),
                                                 None, 0, 0x40, c.byref(unit))
        if status != 0:
            lib.clang_disposeIndex(index)
            raise RuntimeError(f"libclang could not parse {framework} (status {status})")
        errors = []
        for number in range(lib.clang_getNumDiagnostics(unit)):
            diagnostic = lib.clang_getDiagnostic(unit, number)
            if lib.clang_getDiagnosticSeverity(diagnostic) >= 3:
                errors.append(libclang.text(lib.clang_formatDiagnostic(diagnostic, 1)))
            lib.clang_disposeDiagnostic(diagnostic)
        collector = Collector()
        cache = {}
        for cursor in libclang.children(lib.clang_getTranslationUnitCursor(unit)):
            file = libclang.filename(cursor)
            if file not in cache:
                cache[file] = bool(file) and os.path.realpath(file).startswith(prefixes)
            if cache[file]:
                collector.top_level(cursor)
        lib.clang_disposeTranslationUnit(unit)
        lib.clang_disposeIndex(index)
    return collector.declarations, errors


def symbols_of(key, entry):
    """The Mach-O symbols a declaration can stand for."""
    name = key.split(" ", 1)[1]
    kind = entry["kind"]
    if kind == "class":
        return [f"_OBJC_CLASS_$_{name}", f"_OBJC_METACLASS_$_{name}", f"_OBJC_EHTYPE_$_{name}"]
    if kind == "ivar":
        return [f"_OBJC_IVAR_$_{name}"]
    if kind in ("function", "data"):
        return [entry["symbol"]]
    return []
