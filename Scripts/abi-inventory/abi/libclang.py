"""The part of libclang's C interface the scanner uses, through ctypes."""

import ctypes as c
import functools
import pathlib

from . import sdk


class String(c.Structure):
    _fields_ = [("data", c.c_void_p), ("flags", c.c_uint)]


class Cursor(c.Structure):
    _fields_ = [("kind", c.c_int), ("xdata", c.c_int), ("data", c.c_void_p * 3)]


class Type(c.Structure):
    _fields_ = [("kind", c.c_int), ("data", c.c_void_p * 2)]


class Location(c.Structure):
    _fields_ = [("data", c.c_void_p * 2), ("offset", c.c_uint)]


Visitor = c.CFUNCTYPE(c.c_int, Cursor, Cursor, c.c_void_p)

_PROTOTYPES = {
    "createIndex": (c.c_void_p, [c.c_int, c.c_int]),
    "disposeIndex": (None, [c.c_void_p]),
    "parseTranslationUnit2": (c.c_int, [c.c_void_p, c.c_char_p, c.POINTER(c.c_char_p), c.c_int,
                                        c.c_void_p, c.c_uint, c.c_uint, c.POINTER(c.c_void_p)]),
    "disposeTranslationUnit": (None, [c.c_void_p]),
    "getTranslationUnitCursor": (Cursor, [c.c_void_p]),
    "visitChildren": (c.c_uint, [Cursor, Visitor, c.c_void_p]),
    "getCString": (c.c_char_p, [String]),
    "disposeString": (None, [String]),
    "getCursorSpelling": (String, [Cursor]),
    "getCursorLocation": (Location, [Cursor]),
    "getExpansionLocation": (None, [Location, c.POINTER(c.c_void_p), c.POINTER(c.c_uint),
                                    c.POINTER(c.c_uint), c.POINTER(c.c_uint)]),
    "getFileName": (String, [c.c_void_p]),
    "getCursorSemanticParent": (Cursor, [Cursor]),
    "getCursorReferenced": (Cursor, [Cursor]),
    "getCursorDefinition": (Cursor, [Cursor]),
    "Cursor_isNull": (c.c_int, [Cursor]),
    "getCursorAvailability": (c.c_int, [Cursor]),
    "getCursorLinkage": (c.c_int, [Cursor]),
    "getDeclObjCTypeEncoding": (String, [Cursor]),
    "Cursor_getMangling": (String, [Cursor]),
    "Cursor_isObjCOptional": (c.c_uint, [Cursor]),
    "Cursor_isFunctionInlined": (c.c_uint, [Cursor]),
    "Cursor_getStorageClass": (c.c_int, [Cursor]),
    "Cursor_getObjCPropertyAttributes": (c.c_uint, [Cursor, c.c_uint]),
    "Cursor_getObjCPropertyGetterName": (String, [Cursor]),
    "Cursor_getObjCPropertySetterName": (String, [Cursor]),
    "getEnumConstantDeclValue": (c.c_longlong, [Cursor]),
    "getCursorType": (Type, [Cursor]),
    "Type_getSizeOf": (c.c_longlong, [Type]),
    "Type_getAlignOf": (c.c_longlong, [Type]),
    "Cursor_getOffsetOfField": (c.c_longlong, [Cursor]),
    "getFieldDeclBitWidth": (c.c_int, [Cursor]),
    "getNumDiagnostics": (c.c_uint, [c.c_void_p]),
    "getDiagnostic": (c.c_void_p, [c.c_void_p, c.c_uint]),
    "getDiagnosticSeverity": (c.c_int, [c.c_void_p]),
    "formatDiagnostic": (String, [c.c_void_p, c.c_uint]),
    "disposeDiagnostic": (None, [c.c_void_p]),
}


@functools.lru_cache(maxsize=None)
def library():
    clang = pathlib.Path(sdk.xcrun("--find", "clang"))
    loaded = c.CDLL(str(clang.parent.parent / "lib/libclang.dylib"))
    for name, (result, arguments) in _PROTOTYPES.items():
        function = getattr(loaded, "clang_" + name)
        function.restype, function.argtypes = result, arguments
    return loaded


@functools.lru_cache(maxsize=None)
def resource_directory():
    return sdk.xcrun("clang", "-print-resource-dir")


def text(value):
    """A CXString's contents, releasing it."""
    lib = library()
    result = lib.clang_getCString(value)
    lib.clang_disposeString(value)
    return result.decode("utf-8", "replace") if result else ""


def children(cursor):
    found = []

    def visit(child, _parent, _data):
        copy = Cursor()
        c.pointer(copy)[0] = child
        found.append(copy)
        return 1  # continue

    library().clang_visitChildren(cursor, Visitor(visit), None)
    return found


def spelling(cursor):
    return text(library().clang_getCursorSpelling(cursor))


def filename(cursor):
    lib = library()
    handle = c.c_void_p()
    lib.clang_getExpansionLocation(lib.clang_getCursorLocation(cursor), c.byref(handle),
                                   None, None, None)
    return text(lib.clang_getFileName(handle)) if handle else ""
