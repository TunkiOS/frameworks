#!/usr/bin/env python3
"""Writes the declaration headers and placeholder implementations for the
parts of UIKit's public interface this repository has no behavior for yet.

Usage: generate-uikit-declarations.py <repository root> [--values <constants.tsv>]

It needs the ABI inventory's scans of the SDK (Scripts/abi-inventory, run
`scan` for arm64-ios and arm64-maccatalyst first). What the SDK declares
and the project's own hand-written headers do not is turned into:

  include/UIKit/UIKitDeclared*.h   classes, categories, protocols, functions
                                   and constants, with names and types built
                                   from the declarations' type encodings;
  Sources/UIKitDeclared*.m         their implementations.

Declarations get the Swift names the SDK's headers and API notes give
them (NS_SWIFT_NAME, NS_REFINED_FOR_SWIFT), so that UIKit's Swift API can be
written over them. A settable property is plain storage. A method or function that has no
behavior yet stops the program with a message that names it. The
constants' values come from `--values`, a table recorded by reading the
exported constants of the system's own library.

Only names, types and layouts are used; nothing is copied from the SDK's
text. Run it again after writing behavior by hand: what the hand-written
headers declare is left out of the output.
"""
import collections
import json
import os
import pathlib
import re
import sys

root = pathlib.Path(sys.argv[1]).resolve()
sys.path.insert(0, str(root / "Scripts" / "abi-inventory"))
from abi import declarations, sdk  # noqa: E402

values_path = None
if "--values" in sys.argv:
    values_path = sys.argv[sys.argv.index("--values") + 1]

include = root / "Frameworks/UIKit/include"
headers_dir = include / "UIKit"
sources_dir = root / "Frameworks/UIKit/Sources"
GENERATED = "UIKitDeclared"


def load(target):
    path = root / ".build/abi-inventory/sdk" / target / "UIKit.json"
    return json.load(open(path))["declarations"]


sdk_ios = load("arm64-ios")
sdk_cat = load("arm64-maccatalyst")
sdk_all = dict(sdk_cat)
sdk_all.update(sdk_ios)

# Hand-written declarations: every header here but the generated ones, which
# are removed first so that they do not count.
for stale in list(headers_dir.glob(GENERATED + "*")) + list(sources_dir.glob(GENERATED + "*")):
    stale.unlink()
_umbrella = (headers_dir / "UIKit.h").read_text()
(headers_dir / "UIKit.h").write_text(
    "".join(l for l in _umbrella.splitlines(keepends=True) if GENERATED not in l))
hand = [h for h in declarations.headers_in(headers_dir)
        if not os.path.basename(h).startswith(GENERATED)]
args = sdk.TARGETS["arm64-ios"].clang_arguments() + ["-I", str(include)]
have, errors = declarations.scan("UIKit", hand, args, [headers_dir])
if errors:
    print("hand-written headers have errors:", errors[:3], file=sys.stderr)
    sys.exit(1)

missing = {k: v for k, v in sdk_all.items() if k not in have}

# ----------------------------------------------------------------------
# typedefs: the named enumerations, option sets, string and block types of
# the SDK's headers, kept as declarations (comments left out)

import ctypes as c  # noqa: E402
import tempfile  # noqa: E402
from abi import libclang  # noqa: E402


class _Range(c.Structure):
    _fields_ = [("data", c.c_void_p * 2), ("begin", c.c_uint), ("end", c.c_uint)]


def _setup_clang():
    lib = libclang.library()
    lib.clang_getCursorExtent.restype = _Range
    lib.clang_getCursorExtent.argtypes = [libclang.Cursor]
    lib.clang_getRangeStart.restype = libclang.Location
    lib.clang_getRangeStart.argtypes = [_Range]
    return lib


def strip_comments(text):
    out = []
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if text.startswith("//", i):
            j = text.find("\n", i)
            i = n if j < 0 else j
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            i = n if j < 0 else j + 2
            out.append(" ")
        elif ch == '"':
            j = i + 1
            while j < n and text[j] != '"':
                j += 2 if text[j] == "\\" else 1
            out.append(text[i:j + 1])
            i = j + 1
        else:
            out.append(ch)
            i += 1
    return "".join(out)


def statements(text):
    """Top-level statements of a header as (start, end) offsets; the text has
    no comments and preprocessor lines are blanked out."""
    lines = []
    for line in text.split("\n"):
        lines.append(" " * len(line) if line.lstrip().startswith("#") else line)
    flat = "\n".join(lines)
    found = []
    depth = 0
    start = None
    i = 0
    n = len(flat)
    while i < n:
        ch = flat[i]
        if start is None and not ch.isspace():
            start = i
        if depth == 0 and ch == "@":
            m = re.match(r"@(interface|implementation|protocol)\b", flat[i:])
            if m:
                semi = flat.find(";", i)
                nxt = flat.find("@end", i)
                brace = [k for k in (flat.find("\n", i),) if k >= 0]
                head_end = min([k for k in (flat.find("\n", i),) if k >= 0] or [n])
                if m.group(1) == "protocol" and re.match(r"@protocol\s+\w+\s*(,\s*\w+\s*)*;", flat[i:]):
                    i = semi + 1
                    start = None
                    continue
                if nxt < 0:
                    break
                i = nxt + 4
                start = None
                continue
        if ch == '"':
            j = i + 1
            while j < n and flat[j] != '"':
                j += 2 if flat[j] == "\\" else 1
            i = j + 1
            continue
        if ch in "({[":
            depth += 1
        elif ch in ")}]":
            depth -= 1
        elif ch == ";" and depth == 0:
            found.append((start, i + 1))
            start = None
        i += 1
    return flat, found


def collect_typedefs():
    lib = _setup_clang()
    arguments = sdk.TARGETS["arm64-ios"].clang_arguments()
    framework = pathlib.Path(arguments[arguments.index("-isysroot") + 1]) / "System/Library/Frameworks/UIKit.framework/Headers"
    headers = [h for h in declarations.headers_in(framework) if h != "UIKit.h"]
    source = "#import <UIKit/UIKit.h>\n" + "".join(f"#import <UIKit/{h}>\n" for h in sorted(headers))
    with tempfile.TemporaryDirectory(prefix="uikit-typedefs-") as directory:
        path = pathlib.Path(directory) / "scan.m"
        path.write_text(source)
        all_arguments = ["-x", "objective-c", "-fobjc-arc", "-fblocks", "-ferror-limit=0", "-w",
                         "-resource-dir", libclang.resource_directory(), *arguments]
        array = (c.c_char_p * len(all_arguments))(*[a.encode() for a in all_arguments])
        index = lib.clang_createIndex(0, 0)
        unit = c.c_void_p()
        if lib.clang_parseTranslationUnit2(index, str(path).encode(), array, len(array), None, 0, 0x40, c.byref(unit)):
            raise RuntimeError("could not parse UIKit")
        marks = collections.defaultdict(list)   # file -> [(offset, typedef name, enumerators)]
        for cursor in libclang.children(lib.clang_getTranslationUnitCursor(unit)):
            if cursor.kind not in (20, 5):
                continue
            file = libclang.filename(cursor)
            if "UIKit.framework/Headers" not in file:
                continue
            handle = c.c_void_p()
            offset = c.c_uint()
            lib.clang_getExpansionLocation(lib.clang_getCursorLocation(cursor), c.byref(handle), None, None, c.byref(offset))
            name = libclang.spelling(cursor)
            enumerators = []
            if cursor.kind == 5:
                enumerators = [libclang.spelling(ch) for ch in libclang.children(cursor) if ch.kind == 7]
            marks[file].append((offset.value, name, cursor.kind, enumerators))
        lib.clang_disposeTranslationUnit(unit)
        lib.clang_disposeIndex(index)
    return marks


def typedef_statements():
    marks = collect_typedefs()
    prefix_attributes = {}
    result = []
    for file in sorted(marks):
        raw = open(file, encoding="utf-8", errors="replace").read()
        text = strip_comments(raw)
        # offsets from libclang are in the original text; map them through a
        # comment-free copy by keeping the length equal
        keep = []
        i = 0
        n = len(raw)
        out = list(raw)
        # blank comments in place so that offsets stay valid
        while i < n:
            if raw.startswith("//", i):
                j = raw.find("\n", i)
                j = n if j < 0 else j
                for k in range(i, j):
                    out[k] = " "
                i = j
            elif raw.startswith("/*", i):
                j = raw.find("*/", i + 2)
                j = n if j < 0 else j + 2
                for k in range(i, j):
                    if out[k] != "\n":
                        out[k] = " "
                i = j
            elif raw[i] == '"':
                j = i + 1
                while j < n and raw[j] != '"':
                    j += 2 if raw[j] == "\\" else 1
                i = j + 1
            else:
                i += 1
        blank = "".join(out)
        flat, spans = statements(blank)
        for start, end in spans:
            # A header-wide marker such as NS_HEADER_AUDIT_BEGIN(...) has no
            # semicolon, so it opens the statement that follows it.
            lead = re.match(r"(?:\s*\w+_BEGIN\b(?:\s*\([^)]*\))?)+\s*", flat[start:end])
            if lead:
                start += lead.end()
            names = [m for m in marks[file] if start <= m[0] < end]
            if names and not flat[start:end].lstrip().startswith("typedef"):
                # Something without a semicolon (an inline function's body, a
                # macro) runs into the typedef: start at the typedef, keeping
                # availability macros written just before it.
                first = min(m[0] for m in names)
                keywords = [k.start() for k in re.finditer(r"\btypedef\b", flat[start:first])]
                if keywords:
                    cut = start + keywords[-1]
                    before = re.search(r"(?:\bAPI_\w+\s*\((?:[^()]|\([^()]*\))*\)\s*)+$", flat[start:cut])
                    start = cut
                    if before:
                        attributes = re.sub(r"\s+", " ", before.group(0)).strip()
                        prefix_attributes[(file, start)] = attributes
            body = flat[start:end]
            if not names or not body.lstrip().startswith("typedef"):
                continue
            text = re.sub(r"\s+", " ", body).strip()
            if (file, start) in prefix_attributes:
                text = re.sub(r"\s*;$", " " + prefix_attributes[(file, start)] + ";", text)
            result.append({
                "file": file, "start": start,
                "text": text,
                "names": [m[1] for m in names if m[2] == 20],
                "enumerators": [e for m in names for e in m[3]],
            })
    return result


typedefs = typedef_statements()
def visible_names():
    """Typedef, enum and enumerator names the hand-written headers and the
    system frameworks they import already make."""
    lib = _setup_clang()
    arguments = sdk.TARGETS["arm64-ios"].clang_arguments() + ["-I", str(include)]
    source = ("#import <Foundation/Foundation.h>\n#import <CoreGraphics/CoreGraphics.h>\n"
              "#import <QuartzCore/QuartzCore.h>\n#import <CoreText/CoreText.h>\n"
              "#import <UIKit/UIKit.h>\n")
    names = set()
    with tempfile.TemporaryDirectory(prefix="uikit-visible-") as directory:
        path = pathlib.Path(directory) / "scan.m"
        path.write_text(source)
        all_arguments = ["-x", "objective-c", "-fobjc-arc", "-fblocks", "-ferror-limit=0", "-w",
                         "-resource-dir", libclang.resource_directory(), *arguments]
        array = (c.c_char_p * len(all_arguments))(*[a.encode() for a in all_arguments])
        index = lib.clang_createIndex(0, 0)
        unit = c.c_void_p()
        if lib.clang_parseTranslationUnit2(index, str(path).encode(), array, len(array), None, 0, 0x40, c.byref(unit)):
            raise RuntimeError("could not parse the hand-written headers")
        for cursor in libclang.children(lib.clang_getTranslationUnitCursor(unit)):
            if cursor.kind in (20, 5, 2, 3, 11, 13):
                names.add(libclang.spelling(cursor))
            if cursor.kind == 5:
                names.update(libclang.spelling(ch) for ch in libclang.children(cursor) if ch.kind == 7)
        lib.clang_disposeTranslationUnit(unit)
        lib.clang_disposeIndex(index)
    names.discard("")
    return names


_visible = visible_names()
typedefs = [t for t in typedefs
            if not ((set(t["names"]) | set(t["enumerators"])) & _visible)]


def defines_twice(t):
    """A conditional inside the statement that defines an enumerator in both branches."""
    return any(len(re.findall(r"[{,]\s*" + re.escape(e) + r"\b", t["text"])) > 1 for e in t["enumerators"])


typedefs = [t for t in typedefs if not defines_twice(t)]


def in_dependency_order(items):
    """The typedefs with each one after those whose names or enumerators it uses."""
    defined = {}
    for index, t in enumerate(items):
        for n in t["names"] + t["enumerators"]:
            defined.setdefault(n, index)
    order, state = [], {}

    def visit(index):
        if state.get(index):
            return
        state[index] = 1
        own = set(items[index]["names"] + items[index]["enumerators"])
        for word in set(re.findall(r"\b[A-Za-z_]\w*\b", items[index]["text"])) - own:
            if word in defined:
                visit(defined[word])
        order.append(items[index])

    for index in range(len(items)):
        visit(index)
    return order


typedefs = in_dependency_order(typedefs)

# ----------------------------------------------------------------------
# Swift names: the SDK's API notes give many declarations their Swift
# spelling (`UIMenuElementState` is `UIMenuElement.State`) or hide them
# behind a refined Swift API (`swift_private`). The Swift API declared over
# these headers is written in those spellings, so the generated
# declarations carry the same names as attributes. Only names are taken,
# from the entries of the current Swift version.


def read_api_notes():
    """{"types": {name: keys}, "members": {(owner, sign, selector or property): keys},
    "globals": {name: keys}}, where keys holds SwiftName and SwiftPrivate."""
    arguments = sdk.TARGETS["arm64-ios"].clang_arguments()
    path = (pathlib.Path(arguments[arguments.index("-isysroot") + 1])
            / "System/Library/Frameworks/UIKit.framework/Headers/UIKit.apinotes")
    notes = {"types": {}, "members": {}, "globals": {}}
    section = owner = current = None
    for line in path.read_text().splitlines():
        # A comment runs from a "#" outside quotes to the end of the line.
        line = re.sub(r"\s+#[^'\"]*$", "", line)
        if line.startswith("SwiftVersions:"):
            break
        m = re.match(r"^([A-Za-z]+):\s*$", line)
        if m:
            section, owner, current = m.group(1), None, None
            continue
        m = re.match(r"^- Name:\s*(\S+)\s*$", line)
        if m:
            owner = m.group(1)
            if section in ("Classes", "Protocols", "Tags", "Typedefs"):
                current = notes["types"].setdefault(owner, {})
            elif section in ("Globals", "Functions", "Enumerators"):
                current = notes["globals"].setdefault(owner, {})
            else:
                current = None
            continue
        m = re.match(r"^  - (Selector|Name):\s*['\"]?([^'\"]+?)['\"]?\s*$", line)
        if m and owner:
            current = {"_name": m.group(2)}
            notes["members"].setdefault((section, owner), []).append(current)
            continue
        m = re.match(r"^ {2,4}(SwiftName|SwiftPrivate|MethodKind|PropertyKind):\s*['\"]?([^'\"]+?)['\"]?\s*$", line)
        if m and current is not None:
            current[m.group(1)] = m.group(2)
    members_ = {}
    for (section_, owner_), items in notes["members"].items():
        prefix = f"<{owner_}>" if section_ == "Protocols" else owner_
        for item in items:
            kind = item.get("MethodKind") or item.get("PropertyKind") or "Instance"
            sign = "+" if kind == "Class" else "-"
            members_[(prefix, sign, item["_name"])] = item
    notes["members"] = members_
    return notes


def read_header_swift_names():
    """The same, from the attributes the SDK's headers write on their
    declarations (NS_SWIFT_NAME, NS_REFINED_FOR_SWIFT), read from the
    compiler's dump of the parsed headers."""
    import subprocess
    arguments = sdk.TARGETS["arm64-ios"].clang_arguments()
    with tempfile.TemporaryDirectory(prefix="uikit-swift-names-") as directory:
        path = pathlib.Path(directory) / "names.m"
        path.write_text("#import <UIKit/UIKit.h>\n")
        dump = subprocess.run(["xcrun", "clang", "-x", "objective-c", "-fsyntax-only", "-fobjc-arc", "-w",
                               *arguments, "-Xclang", "-ast-dump", "-fno-color-diagnostics", str(path)],
                              capture_output=True, text=True).stdout
    notes = {"types": {}, "members": {}, "globals": {}}
    stack = []   # (depth, record or None, owner for members)
    for line in dump.splitlines():
        m = re.match(r"^([| `]*)[|`]-(\w+) ", line)
        if not m:
            continue
        depth = len(m.group(1)) // 2
        kind = m.group(2)
        while stack and stack[-1][0] >= depth:
            stack.pop()
        parent = stack[-1] if stack else None
        if kind in ("SwiftNameAttr", "SwiftPrivateAttr"):
            if parent and parent[1] is not None:
                if kind == "SwiftPrivateAttr":
                    parent[1]["SwiftPrivate"] = "true"
                else:
                    name = re.search(r'"([^"]*)"\s*$', line)
                    if name:
                        parent[1]["SwiftName"] = name.group(1)
            continue
        if kind == "ObjCInterface" and parent and parent[2] == "?":
            owner = re.search(r"'(\w+)'\s*$", line)
            stack[-1] = (parent[0], parent[1], owner.group(1) if owner else None)
            continue
        record, owner = None, None
        head = re.sub(r"<[^<>]*(?:<[^<>]*>[^<>]*)*>", "", line[m.end():])
        if kind in ("ObjCInterfaceDecl", "ObjCProtocolDecl", "TypedefDecl", "EnumDecl", "RecordDecl"):
            name = re.search(r"\b(\w+)(?:\s+'.*')?\s*$", head.split("'")[0].rstrip())
            if name:
                record = notes["types"].setdefault(name.group(1), {})
            if kind == "ObjCInterfaceDecl" and name:
                owner = name.group(1)
            elif kind == "ObjCProtocolDecl" and name:
                owner = f"<{name.group(1)}>"
        elif kind == "ObjCCategoryDecl":
            owner = "?"
        elif kind in ("ObjCMethodDecl", "ObjCPropertyDecl") and parent and parent[2] not in (None, "?"):
            if kind == "ObjCMethodDecl":
                selector = re.search(r"\s([+-]) (\S+) '", head)
                if selector and " implicit " not in head:
                    record = notes["members"].setdefault((parent[2], selector.group(1), selector.group(2)), {})
            else:
                prop = re.search(r"\s(\w+) '", head)
                if prop:
                    sign = "+" if " class " in head.split("'")[-1] + " " else "-"
                    record = notes["members"].setdefault((parent[2], sign, prop.group(1)), {})
        elif kind in ("FunctionDecl", "VarDecl", "EnumConstantDecl") and depth <= 1 + (kind == "EnumConstantDecl"):
            name = re.search(r"\s(\w+) '", head)
            if name:
                record = notes["globals"].setdefault(name.group(1), {})
        stack.append((depth, record, owner))
    return notes


def merged_swift_names():
    """The header attributes, with the API notes over them, as the compiler applies them."""
    merged = read_header_swift_names()
    notes = read_api_notes()
    for section in merged:
        for key, keys in notes[section].items():
            merged[section].setdefault(key, {}).update(
                {k: v for k, v in keys.items() if k in ("SwiftName", "SwiftPrivate")})
    return merged


api_notes = merged_swift_names()


def swift_attributes(keys, existing=""):
    """The attributes that give a declaration the Swift spelling of the API notes."""
    if not keys:
        return ""
    out = ""
    name = keys.get("SwiftName")
    if name and "NS_SWIFT_NAME" not in existing and "swift_name" not in existing:
        out += f" NS_SWIFT_NAME({name})"
    if keys.get("SwiftPrivate") == "true" and "NS_REFINED_FOR_SWIFT" not in existing and "swift_private" not in existing:
        out += " NS_REFINED_FOR_SWIFT"
    return out


def swift_named_typedef(t):
    """A typedef statement with the attributes its API notes ask for."""
    text = t["text"]
    tag = re.match(r"typedef\s+(?:NS_ENUM|NS_OPTIONS|NS_CLOSED_ENUM|NS_ERROR_ENUM)\s*\(\s*\w+\s*,\s*(\w+)\s*\)", text)
    names = [tag.group(1)] if tag else t["names"]
    for name in names:
        extra = swift_attributes(api_notes["types"].get(name), text)
        if extra:
            text = re.sub(r"\s*;\s*$", extra + ";", text)
    return text


# A typedef the hand-written headers have under its name but with fewer
# enumerators leaves the others to be declared on their own.
typed_enumerators = {e for t in typedefs for e in t["enumerators"]}
missing = {k: v for k, v in missing.items() if not (k.startswith("enumerator ") and k.split(" ", 1)[1] in typed_enumerators)}

# ----------------------------------------------------------------------
# type encodings

STRUCTS = {
    "CGPoint": "CGPoint", "CGSize": "CGSize", "CGRect": "CGRect", "CGVector": "CGVector",
    "CGAffineTransform": "CGAffineTransform", "_NSRange": "NSRange", "NSRange": "NSRange",
    "UIEdgeInsets": "UIEdgeInsets", "UIOffset": "UIOffset",
    "NSDirectionalEdgeInsets": "NSDirectionalEdgeInsets", "?": "UIFloatRange",
    "CATransform3D": "CATransform3D", "CAFrameRateRange": "CAFrameRateRange",
}
SCALARS = {
    "c": "BOOL", "B": "BOOL", "C": "unsigned char", "s": "short", "S": "unsigned short",
    "i": "int", "I": "unsigned int", "l": "int", "L": "unsigned int", "q": "NSInteger",
    "Q": "NSUInteger", "f": "float", "d": "double", "v": "void", "*": "char *",
    ":": "SEL", "#": "Class", "D": "long double", "t": "__int128",
}
referenced_classes = set()
referenced_protocols = set()
referenced_tags = set()


class Unsupported(Exception):
    pass


def skip_qualifiers(e, i):
    while i < len(e) and e[i] in "rnNoORV":
        i += 1
    return i


def matching(e, i, open_, close):
    depth = 0
    for j in range(i, len(e)):
        if e[j] == open_:
            depth += 1
        elif e[j] == close:
            depth -= 1
            if depth == 0:
                return j
    raise Unsupported(e)


def parse_type(e, i):
    """The type at e[i:] as (C declarator with % for the name, next index)."""
    start = i
    i = skip_qualifiers(e, i)
    quals = e[start:i]
    c = e[i]
    if c == "^" and e.startswith("{CGContext=}", i + 1):
        return "CGContextRef %", i + 1 + len("{CGContext=}")
    if c == "@":
        if i + 1 < len(e) and e[i + 1] == '"':
            j = e.index('"', i + 2)
            name = e[i + 2:j]
            if name.startswith("<"):
                protocols = name[1:-1].split("><")
                referenced_protocols.update(protocols)
                return f"id<{', '.join(protocols)}> %", j + 1
            m = re.match(r"([A-Za-z_]\w*)(?:<(.*)>)?$", name)
            if not m:
                raise Unsupported(name)
            referenced_classes.add(m.group(1))
            if m.group(2):
                protocols = m.group(2).split("><")
                referenced_protocols.update(protocols)
                return f"{m.group(1)}<{', '.join(protocols)}> *%", j + 1
            return f"{m.group(1)} *%", j + 1
        if i + 1 < len(e) and e[i + 1] == "?":
            if i + 2 < len(e) and e[i + 2] == '"':
                j = e.index('"', i + 3)
                return "void (^%)(void)", j + 1
            return "void (^%)(void)", i + 2
        return "id %", i + 1
    if c == "^":
        if i + 1 < len(e) and e[i + 1] == "?":
            return "void (*%)(void)", i + 2
        inner, j = parse_type_nofail(e, i + 1)
        if inner is None:
            return "void *%", skip_any(e, i + 1)
        if "(^" in inner or "(*" in inner:
            return "void *%", j
        pointer = inner.replace("%", "*%")
        if "r" in quals:
            pointer = "const " + pointer
        if "N" in quals:
            pointer = "inout " + pointer
        return pointer, j
    if c == "{":
        end = matching(e, i, "{", "}")
        body = e[i + 1:end]
        name = body.split("=")[0]
        if "=" not in body:
            referenced_tags.add(name)
            return f"struct {name} %", end + 1
        if name in STRUCTS and STRUCTS[name]:
            return f"{STRUCTS[name]} %", end + 1
        raise Unsupported(f"struct {name}")
    if c in "([b":
        raise Unsupported(e[i:])
    if c in SCALARS:
        t = SCALARS[c]
        return f"{t} %", i + 1
    raise Unsupported(e[i:])


def skip_any(e, i):
    """Index after any type, including ones with no C spelling."""
    i = skip_qualifiers(e, i)
    c = e[i]
    if c in "{":
        return matching(e, i, "{", "}") + 1
    if c == "(":
        return matching(e, i, "(", ")") + 1
    if c == "[":
        return matching(e, i, "[", "]") + 1
    if c == "^":
        return skip_any(e, i + 1)
    if c == "@":
        if i + 1 < len(e) and e[i + 1] == '"':
            return e.index('"', i + 2) + 1
        if i + 1 < len(e) and e[i + 1] == "?":
            return i + 2
        return i + 1
    if c == "b":
        j = i + 1
        while j < len(e) and e[j].isdigit():
            j += 1
        return j
    return i + 1


def parse_type_nofail(e, i):
    try:
        return parse_type(e, i)
    except Unsupported:
        return None, skip_any(e, i)


def bare(t):
    return t.replace("%", "").strip()


def named(t, n):
    return t.replace("%", n) if "%" in t else f"{t} {n}"


def parse_signature(e):
    """Return type and argument types of a method or function encoding."""
    i = 0
    ret, i = parse_type(e, i)
    while i < len(e) and (e[i].isdigit() or e[i] == "-"):
        i += 1
    args = []
    while i < len(e):
        t, i = parse_type(e, i)
        args.append(t)
        while i < len(e) and (e[i].isdigit() or e[i] == "-"):
            i += 1
    return ret, args


def parse_property(e):
    parts = []
    depth = 0
    cur = ""
    for ch in e:
        if ch in "{(" and True:
            depth += 1
        if ch in "})":
            depth -= 1
        if ch == "," and depth == 0:
            parts.append(cur)
            cur = ""
        else:
            cur += ch
    parts.append(cur)
    t, _ = parse_type(parts[0][1:], 0)
    flags = {"nonatomic": "N" in parts[1:], "strong": "&" in parts[1:], "copy": "C" in parts[1:],
             "weak": "W" in parts[1:], "readonly": "R" in parts[1:]}
    return t, flags


# ----------------------------------------------------------------------
# collect

def split_key(key):
    kind, rest = key.split(" ", 1)
    return kind, rest


members = collections.defaultdict(lambda: {"methods": {}, "props": {}})
classes = {}
protocols = {}
enumerators = []
data = {}
functions = {}
skipped = []

for key, entry in sorted(missing.items()):
    kind, rest = split_key(key)
    if kind == "class":
        classes[rest] = entry
    elif kind == "protocol":
        protocols[rest] = entry
    elif kind == "enumerator":
        enumerators.append((rest, entry))
    elif kind == "data":
        data[rest] = entry
    elif kind == "function":
        functions[rest] = entry
    elif kind in ("method", "property"):
        m = re.match(r"([+-])\[(.*?) (.*)\]$", rest)
        sign, owner, name = m.groups()
        members[owner]["methods" if kind == "method" else "props"][(sign, name)] = entry

# Classes the hand-written headers have but that gained members here.
for owner in list(members):
    if owner.startswith("<"):
        continue
    if owner not in classes:
        classes[owner] = {"kind": "class", "protocols": [], "category": True}
    # prefer the SDK's superclass fact for new classes
for name, entry in classes.items():
    full = sdk_all.get(f"class {name}", {})
    if "category" in entry:
        pass
    entry.setdefault("superclass", full.get("superclass"))
    entry["existing"] = f"class {name}" in have

# A UIKit protocol that neither the SDK scan nor the hand-written headers
# have a definition of cannot be adopted.
known_protocols = set(protocols) | {k.split(" ", 1)[1] for k in have if k.startswith("protocol ")}


def usable_protocol(p):
    return not p.startswith("UI") or p in known_protocols


for _d in list(classes.values()) + list(protocols.values()):
    _d["protocols"] = [p for p in _d.get("protocols", []) if usable_protocol(p)]

# ----------------------------------------------------------------------
# protocols the SDK's classes adopt that the hand-written headers leave out
#
# A class that says it conforms must answer the protocol's required methods,
# so each one that nothing in the class or its superclasses declares gets a
# stub that stops with a message naming it. The two protocols below belong to
# CoreLocation and CoreMotion, and UICoordinateSpace has no definition in the
# scan; they are left out.
ADOPTING_FOUNDATION_CLASSES = {"NSAttributedString", "NSUserActivity"}
NOT_ADOPTED = {"CLBodyIdentifiable", "CMBodyIdentifiable", "UICoordinateSpace", "NSObject"}

# Required members of the Foundation protocols the scan has no entries for.
FOUNDATION_REQUIRED = {
    "NSCoding": [("-", "encodeWithCoder:", 'v24@0:8@"NSCoder"16'),
                  ("-", "initWithCoder:", '@24@0:8@"NSCoder"16')],
    "NSSecureCoding": [("+", "supportsSecureCoding", "B16@0:8")],
    "NSItemProviderReading": [("+", "readableTypeIdentifiersForItemProvider", "@16@0:8"),
                              ("+", "objectWithItemProviderData:typeIdentifier:error:", "@40@0:8@16@24^@32")],
    "NSItemProviderWriting": [("-", "writableTypeIdentifiersForItemProvider", "@16@0:8"),
                              ("-", "loadDataWithTypeIdentifier:forItemProviderCompletionHandler:",
                               "@32@0:8@16@?24")],
}
FOUNDATION_PARENTS = {"NSSecureCoding": ["NSCoding"]}


def protocol_closure(p):
    out = [p]
    for parent in FOUNDATION_PARENTS.get(p, []) + sdk_all.get(f"protocol {p}", {}).get("protocols", []):
        if parent not in NOT_ADOPTED:
            out.extend(protocol_closure(parent))
    return out


def ancestors(n):
    seen = []
    while n and n not in seen:
        seen.append(n)
        n = (sdk_all.get(f"class {n}") or have.get(f"class {n}") or {}).get("superclass")
    return seen


def declared_in_chain(n, sign, sel):
    return any(f"method {sign}[{a} {sel}]" in have or f"method {sign}[{a} {sel}]" in sdk_all
               for a in ancestors(n))


def answered_by(conformed, sign, name):
    """Whether a protocol a class already conforms to has this member."""
    return any(f"{kind} {sign}[<{q}> {name}]" in sdk_all or f"{kind} {sign}[<{q}> {name}]" in have
               for q in conformed for kind in ("method", "property"))


for key, sdk_entry in sorted(sdk_all.items()):
    cname = key.split(" ", 1)[1] if key.startswith("class ") else ""
    # Foundation's classes are adopted into too, though no header here declares them.
    if not cname or (key not in have and cname not in ADOPTING_FOUNDATION_CLASSES):
        continue
    adopted = [p for p in sdk_entry.get("protocols", [])
               if p not in have.get(key, {}).get("protocols", []) and p not in NOT_ADOPTED and usable_protocol(p)]
    if not adopted:
        continue
    entry = classes.setdefault(cname, {"kind": "class", "protocols": [], "category": True})
    entry["adopted"] = adopted
    entry["existing"] = True
    entry.setdefault("superclass", sdk_entry.get("superclass"))
    ms = members[cname]
    # A protocol the hand-written header already adopts is answered by the
    # class's own implementation, wherever else it is reached from.
    conformed = {q for p in have.get(key, {}).get("protocols", []) for q in protocol_closure(p)}
    for p in adopted:
        for q in protocol_closure(p):
            if q in conformed:
                continue
            if q in FOUNDATION_REQUIRED:
                found = [(sign, sel, {"encoding": enc}) for sign, sel, enc in FOUNDATION_REQUIRED[q]]
            else:
                found = []
                for k, v in sdk_all.items():
                    m = re.match(r"(method|property) ([+-])\[<%s> (.*)\]$" % re.escape(q), k)
                    if m and not v.get("optional"):
                        found.append((m.group(2), m.group(3), v, m.group(1)))
                found = [(f[0], f[1], f[2]) if len(f) == 3 else f for f in found]
            for item in found:
                sign, name, v = item[0], item[1], item[2]
                is_prop = len(item) == 4 and item[3] == "property"
                getter = v.get("getter", name) if is_prop else name
                if declared_in_chain(cname, sign, getter) or answered_by(conformed, sign, name):
                    continue
                ms["props" if is_prop else "methods"][(sign, name)] = v

# ----------------------------------------------------------------------
# emit helpers


def selector_decl(sign, sel, ret, args):
    """Objective-C method declaration text, or raises Unsupported."""
    pieces = sel.split(":")
    r = bare(ret)
    if ":" not in sel:
        return f"{sign} ({r}){sel}"
    out = []
    for n, piece in enumerate(pieces[:-1]):
        a = bare(args[n + 2])
        if sel in ("initWithCoder:", "encodeWithCoder:"):
            a = "NSCoder *"
        out.append(f"{piece}:({a})a{n}")
    return f"{sign} ({r})" + " ".join(out)


def method_parts(sign, sel, entry):
    ret, args = parse_signature(entry["encoding"])
    if len(args) != sel.count(":") + 2:
        raise Unsupported(f"{sel} arity")
    return ret, args


class Out:
    def __init__(self):
        self.lines = []

    def add(self, s=""):
        self.lines.append(s)


STUB = "UIKitDeclaredUnimplemented"
decl_classes = {}   # name -> (interface text, implementation text)
proto_text = {}
impl_extra = []

prop_assoc_counter = [0]


def prop_ctype(t):
    return bare(t)


def emit_property(owner, name, entry, is_proto, is_category):
    sign = "+" if "class" in entry.get("attributes", []) else "-"
    t, flags = parse_property(entry["encoding"])
    attrs = [a for a in entry.get("attributes", []) if a not in ("getter", "setter", "class")]
    if sign == "+":
        attrs.insert(0, "class")
    if "readonly" in attrs and "readwrite" in attrs:
        attrs.remove("readonly" if not flags["readonly"] else "readwrite")
    if "strong" in attrs and flags["weak"]:
        attrs.remove("strong")
    if flags["weak"] and "weak" not in attrs:
        attrs.append("weak")
    getter = entry["getter"]
    if getter != name or f",G{getter}" in entry["encoding"]:
        attrs.append(f"getter={getter}")
    setter = entry.get("setter")
    default_setter = "set" + name[0].upper() + name[1:] + ":"
    if setter and (setter != default_setter or f",S{setter}" in entry["encoding"]):
        attrs.append(f"setter={setter}")
    decl = f"@property ({', '.join(attrs)}) {named(t, name)}" if attrs else f"@property {named(t, name)}"
    keys = api_notes["members"].get((f"<{owner}>" if is_proto else owner, sign, name))
    decl += swift_attributes(keys)
    if t.startswith("id<") and "NS_SWIFT_NAME" not in decl:
        # keeps Swift from dropping the type's name from the end of the property's
        decl += f" NS_SWIFT_NAME({name})"
    decl += ";"
    return decl, sign, t, flags, getter, setter


def getter_setter_impl(owner, sign, name, t, flags, getter, setter):
    """Associated-object storage for a property on a category."""
    ct = bare(t)
    key = f"UIKitDeclaredKey_{owner}_{sign == '+' and 'c' or 'i'}_{name}"
    target = "self" if sign == "-" else "self"
    out = [f"static const char {key};"]
    is_obj = "*" in ct and "(" not in ct and "struct" not in ct or ct.startswith("id") or ct in ("Class",)
    is_block = "(^" in t
    if flags["weak"]:
        pol = "weak"
    elif flags["copy"]:
        pol = "OBJC_ASSOCIATION_COPY_NONATOMIC"
    else:
        pol = "OBJC_ASSOCIATION_RETAIN_NONATOMIC"
    s_sign = sign
    if is_obj or is_block:
        if flags["weak"]:
            out.append(f"{s_sign} ({ct}){getter} {{ return (({'UIKitDeclaredWeakBox'} *)objc_getAssociatedObject({target}, &{key})).object; }}")
            if setter:
                out.append(f"{s_sign} (void){setter}({ct})v {{ objc_setAssociatedObject({target}, &{key}, [UIKitDeclaredWeakBox boxFor:v], OBJC_ASSOCIATION_RETAIN_NONATOMIC); }}")
        else:
            out.append(f"{s_sign} ({ct}){getter} {{ return objc_getAssociatedObject({target}, &{key}); }}")
            if setter:
                out.append(f"{s_sign} (void){setter}({ct})v {{ objc_setAssociatedObject({target}, &{key}, v, {pol}); }}")
    else:
        out.append(f"{s_sign} ({ct}){getter} {{ {ct} v; memset(&v, 0, sizeof v); NSValue *b = objc_getAssociatedObject({target}, &{key}); if (b) [b getValue:&v size:sizeof v]; return v; }}")
        if setter:
            out.append(f"{s_sign} (void){setter}({ct})v {{ objc_setAssociatedObject({target}, &{key}, [NSValue valueWithBytes:&v objCType:@encode({ct})], OBJC_ASSOCIATION_RETAIN_NONATOMIC); }}")
    return out


def fix_setter(line):
    return re.sub(r"\(void\)(\w+:?)\(\(", r"(void)\1(", line)


class_text = {}
class_impl = {}
proto_decl = {}
unsupported = []


def inherited_by_hand(n, sign, sel):
    """Whether a hand-written class above this one declares the method. The
    SDK often declares a member again on a subclass; a stub there would hide
    the behavior the subclass inherits."""
    return any(f"method {sign}[{a} {sel}]" in have for a in ancestors(n)[1:])


def build_class(name, entry):
    ms = members.get(name, {"methods": {}, "props": {}})
    iface = []
    impl = []
    covered = set()
    existing = entry["existing"]
    category = existing or entry.get("superclass") is None
    for (sign, pname), p in sorted(ms["props"].items()):
        if f"method {sign}[{name} {p['getter']}]" in have:
            skipped.append(f"property {sign}[{name} {pname}] (the hand-written header has the method)")
            continue
        setter = p.get("setter")
        if inherited_by_hand(name, sign, p["getter"]) and (
                "readonly" in p.get("attributes", []) or not setter or inherited_by_hand(name, sign, setter)):
            skipped.append(f"property {sign}[{name} {pname}] (a hand-written superclass has it)")
            covered.add((sign, p["getter"]))
            if setter:
                covered.add((sign, setter))
            continue
        try:
            decl, sign2, t, flags, getter, setter = emit_property(name, pname, p, False, category)
        except Unsupported as exc:
            unsupported.append(f"property {sign}[{name} {pname}] {exc}")
            continue
        iface.append(decl)
        covered.add((sign, getter))
        if setter:
            covered.add((sign, setter))
        if category or sign == "+" or flags["readonly"] and False:
            if flags["readonly"]:
                impl.append(f"{sign} ({bare(t)}){getter} {{ {bare(t)} v; memset(&v, 0, sizeof v); return v; }}")
            else:
                impl.extend(l for l in getter_setter_impl(name, sign, pname, t, flags, getter, setter))
        # a new class's properties synthesize their own storage
    for (sign, sel), m in sorted(ms["methods"].items()):
        if (sign, sel) in covered:
            continue
        if inherited_by_hand(name, sign, sel):
            skipped.append(f"method {sign}[{name} {sel}] (a hand-written superclass has it)")
            continue
        try:
            ret, args = method_parts(sign, sel, m)
            decl = selector_decl(sign, sel, ret, args)
        except Unsupported as exc:
            unsupported.append(f"method {sign}[{name} {sel}] {exc}")
            continue
        iface.append(decl + swift_attributes(api_notes["members"].get((name, sign, sel))) + ";")
        impl.append(decl + f" {{ {STUB}(self, _cmd); }}")
    return iface, impl


# Classes of frameworks this one does not own, and their subclasses here.
FOREIGN = {"CIColor", "CIImage", "UNNotificationResponse", "NSToolbarItem", "NSMenuToolbarItem",
           "NSSharingServicePickerToolbarItem", "NSSharingServicePickerTouchBarItem"}


def is_foreign(n):
    while n:
        if n in FOREIGN:
            return True
        n = classes.get(n, {}).get("superclass")
    return False


for n in [n for n in classes if is_foreign(n)]:
    skipped.append(f"class {n} (another framework's)")
    del classes[n]

order = []
seen = set()


def visit(n):
    if n in seen:
        return
    seen.add(n)
    sup = classes.get(n, {}).get("superclass")
    if sup and sup in classes and not classes[sup]["existing"]:
        visit(sup)
    order.append(n)


for n in sorted(classes):
    visit(n)

# ----------------------------------------------------------------------
# protocols


def build_protocol(name, entry):
    ms = members.get(f"<{name}>", {"methods": {}, "props": {}})
    lines = []
    covered = set()
    optional_state = False
    items = []
    for (sign, pname), p in ms["props"].items():
        try:
            decl, sign2, t, flags, getter, setter = emit_property(name, pname, p, True, False)
        except Unsupported as exc:
            unsupported.append(f"property {sign}[<{name}> {pname}] {exc}")
            continue
        covered.add((sign, getter))
        if setter:
            covered.add((sign, setter))
        items.append((p.get("optional", False), decl))
    for (sign, sel), m in ms["methods"].items():
        if (sign, sel) in covered:
            continue
        try:
            ret, args = method_parts(sign, sel, m)
            decl = selector_decl(sign, sel, ret, args) + swift_attributes(api_notes["members"].get((f"<{name}>", sign, sel))) + ";"
        except Unsupported as exc:
            unsupported.append(f"method {sign}[<{name}> {sel}] {exc}")
            continue
        items.append((m.get("optional", False), decl))
    items.sort(key=lambda x: (x[0], x[1]))
    state = False
    out = []
    for opt, decl in items:
        if opt and not state:
            out.append("@optional")
            state = True
        out.append(decl)
    return out


protocol_order = []
pseen = set()


def pvisit(n):
    if n in pseen:
        return
    pseen.add(n)
    for p in protocols.get(n, {}).get("protocols", []):
        if p in protocols:
            pvisit(p)
    protocol_order.append(n)


for n in sorted(protocols):
    pvisit(n)

# protocols that existing hand-written protocols lack members for
# Their members are written to .build/uikit-existing-protocols/<name>.txt, to
# be added to the hand-written protocol's header.
(root / ".build/uikit-existing-protocols").mkdir(parents=True, exist_ok=True)
for owner in members:
    if owner.startswith("<") and owner[1:-1] not in protocols:
        pname = owner[1:-1]
        text = "\n".join(build_protocol(pname, {}))
        (root / ".build/uikit-existing-protocols" / f"{pname}.txt").write_text(text + "\n")

# ----------------------------------------------------------------------
# write class headers in chunks

class_blocks = []
for n in order:
    entry = classes[n]
    iface, impl = build_class(n, entry)
    if entry["existing"] or entry.get("superclass") is None:
        if not iface and not entry.get("protocols") and not entry.get("adopted"):
            continue
        conf = [p for p in entry.get("protocols", []) if p in protocols or True]
        adopted = entry.get("adopted", [])
        referenced_protocols.update(adopted)
        protos = f" <{', '.join(sorted(adopted))}>" if adopted else ""
        head = f"@interface {n} (UIKitDeclared)" + protos
        if entry["existing"] and "category" not in entry:
            pass
        tail_impl = f"@implementation {n} (UIKitDeclared)"
    else:
        sup = entry["superclass"] or "NSObject"
        conf = entry.get("protocols", [])
        referenced_protocols.update(conf)
        pl = f" <{', '.join(sorted(conf))}>" if conf else ""
        head = f"{swift_attributes(api_notes['types'].get(n)).strip()} @interface {n} : {sup}{pl}".lstrip()
        ivars = []
        for ikey, ivalue in sorted(sdk_all.items()):
            if ikey.startswith(f"ivar {n}."):
                try:
                    ivars.append("    " + named(parse_type(ivalue["encoding"], 0)[0], ikey.split(".", 1)[1]) + ";")
                except Unsupported:
                    unsupported.append(ikey)
        if ivars:
            head += " {\n" + "\n".join(ivars) + "\n}"
        tail_impl = f"@implementation {n}"
        referenced_classes.add(sup)
    class_blocks.append((n, head, iface, tail_impl, impl))
    referenced_classes.add(n)

# data constants
values = {}
if values_path:
    for line in open(values_path):
        f = line.rstrip("\n").split("\t")
        if len(f) >= 3 and f[1] != "MISSING":
            values[f[0]] = (f[1], f[2])


def c_str(s):
    s = s.replace("\\n", "\n")
    return '@"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


data_decl = []
data_impl = []
array_inits = []
SPECIAL = {
    "UIEdgeInsetsZero": ("UIEdgeInsets", "{0, 0, 0, 0}"),
    "UIOffsetZero": ("UIOffset", "{0, 0}"),
    "NSDirectionalEdgeInsetsZero": ("NSDirectionalEdgeInsets", "{0, 0, 0, 0}"),
    "UIFloatRangeZero": ("UIFloatRange", "{0, 0}"),
    "UIFloatRangeInfinite": ("UIFloatRange", "{-INFINITY, INFINITY}"),
    "UILayoutFittingCompressedSize": ("CGSize", "{0, 0}"),
    "UILayoutFittingExpandedSize": ("CGSize", "{10000, 10000}"),
    "UICollectionViewFlowLayoutAutomaticSize": ("CGSize", "{CGFLOAT_MAX, CGFLOAT_MAX}"),
    "UIListSeparatorAutomaticInsets": ("NSDirectionalEdgeInsets", "{0, CGFLOAT_MAX, 0, CGFLOAT_MAX}"),
}
for pos, ang in (("Top", "0"), ("TopRight", "M_PI_4"), ("Right", "M_PI_2"), ("BottomRight", "3 * M_PI_4"),
                 ("Bottom", "M_PI"), ("BottomLeft", "5 * M_PI_4"), ("Left", "3 * M_PI_2"),
                 ("TopLeft", "7 * M_PI_4")):
    SPECIAL[f"UIPointerAccessoryPosition{pos}"] = ("UIPointerAccessoryPosition", "{14, %s}" % ang)
ARRAYS = {
    "UIPasteboardTypeListColor": ["com.apple.uikit.color"],
    "UIPasteboardTypeListImage": ["public.png", "public.jpeg", "com.compuserve.gif", "com.apple.uikit.image"],
    "UIPasteboardTypeListString": ["public.utf8-plain-text", "public.text"],
    "UIPasteboardTypeListURL": ["public.url"],
}
for n, e in sorted(data.items()):
    enc = e["encoding"]
    v = values.get(n)
    if n in SPECIAL:
        t, init = SPECIAL[n]
        data_decl.append(f"extern const {t} {n};")
        data_impl.append(f"const {t} {n} = {init};")
    elif n in ARRAYS:
        # Not a compile-time constant for every compiler, so the array is made
        # when the library loads; the SDK declares these variables writable.
        data_decl.append(f"extern NSArray<NSString *> *{n};")
        data_impl.append(f"NSArray<NSString *> *{n};")
        array_inits.append(f"    {n} = @[{', '.join(c_str(s) for s in ARRAYS[n])}];")
    elif enc == "@?":
        data_decl.append(f"extern UIColor *(^const {n})(UIColor *);")
        data_impl.append(f"UIColor *(^const {n})(UIColor *) = ^UIColor *(UIColor *c) {{ {STUB}(nil, @selector({n})); }};")
    elif enc == "@" and v and v[0] == "S":
        st = "NSAttributedStringKey" if n.endswith("AttributeName") else (
            "NSNotificationName" if n.endswith("Notification") else "NSString *")
        sp = "" if st.endswith("*") else " "
        data_decl.append(f"extern {st}{sp}const {n};")
        data_impl.append(f"{st}{sp}const {n} = {c_str(v[1])};")
    elif enc == "d" and v:
        dt = "UIFontWeight" if n.startswith("UIFontWeight") else "CGFloat"
        data_decl.append(f"extern const {dt} {n};")
        val = v[1]
        if val.startswith("1.797"):
            val = "CGFLOAT_MAX"
        elif val.startswith("-1.797"):
            val = "-CGFLOAT_MAX"
        elif val.startswith("-3.402"):
            val = "-FLT_MAX"
        else:
            val = repr(float(val))
        data_decl.append("")
        data_impl.append(f"const {dt} {n} = {val};")
    elif enc in ("q", "Q", "I") and v:
        t = {"q": "NSInteger", "Q": "NSUInteger", "I": "unsigned int"}[enc]
        data_decl.append(f"extern const {t} {n};")
        data_impl.append(f"const {t} {n} = {v[1]};")
    else:
        skipped.append(f"data {n} {enc}")



def global_swift_attributes(name):
    """A constant's Swift name, when it names its place in full. A name
    relative to a typed enumeration (`announcement`) needs the constant
    declared with that type, which these declarations are not."""
    keys = dict(api_notes["globals"].get(name) or {})
    if "." not in keys.get("SwiftName", "."):
        del keys["SwiftName"]
    return swift_attributes(keys)


data_decl = [re.sub(r"\b(\w+);$", lambda m: m.group(1) + global_swift_attributes(m.group(1)) + ";", l)
             for l in data_decl]

# ----------------------------------------------------------------------
# functions

func_decl = []
func_impl = []
for n, e in sorted(functions.items()):
    try:
        ret, args = parse_signature(e["encoding"])
    except Unsupported as exc:
        unsupported.append(f"function {n} {exc}")
        continue
    params = ", ".join(named(a, f"a{i}") for i, a in enumerate(args)) or "void"
    rt = "UIKitDeclaredBlock" if "(^" in ret else bare(ret)
    sig = f"{rt} {n}({params})"
    func_decl.append(f"extern {sig}{swift_attributes(api_notes['globals'].get(n))};")
    func_impl.append(f"{sig} {{ {STUB}(nil, @selector({n})); }}")

# ----------------------------------------------------------------------
# enumerators


def enum_type(size, values_):
    if size == 8:
        if any(v < 0 for v in values_):
            return "enum : long long"
        return "enum : unsigned long long" if any(v > 2**63 - 1 for v in values_) else "enum : long long"
    if size == 4:
        return "enum"
    if size == 2:
        return "enum : short" if any(v < 0 for v in values_) else "enum : unsigned short"
    return "enum : signed char" if any(v < 0 for v in values_) else "enum : unsigned char"


groups = collections.defaultdict(list)
for n, e in enumerators:
    groups[e["size"]].append((n, e["value"]))
enum_blocks = []
for size, items in sorted(groups.items()):
    for k in range(0, len(items), 50):
        chunk = items[k:k + 50]
        t = enum_type(size, [v for _, v in chunk])
        body = ",\n".join(f"    {n} = {v}{'ULL' if v > 2**63 - 1 else ''}" if size != 4 or True else "" for n, v in chunk)
        # a 4-byte enum with a value beyond 32 bits cannot be expressed; those stay out
        enum_blocks.append(f"{t} {{\n{body}\n}};")

# ----------------------------------------------------------------------
# write files

PREAMBLE = "// Generated by Scripts/generate-uikit-declarations.py; do not edit.\n"
tag_lines = "\n".join(f"struct {t};" for t in sorted(referenced_tags))
cls_fwd = "\n".join(f"@class {c};" for c in sorted(referenced_classes))
proto_fwd = "\n".join(f"@protocol {p};" for p in sorted(referenced_protocols | set(protocols)))

# 1: types
h = [PREAMBLE, "#import <Foundation/Foundation.h>", "typedef void (^UIKitDeclaredBlock)(void);", "#define UIKIT_AVAILABLE_TVOS_ONLY(...)", "#import <CoreGraphics/CoreGraphics.h>",
     "#import <QuartzCore/QuartzCore.h>", "#import <CoreText/CoreText.h>", "#import <UIKit/UIGeometry.h>", "#import <UIKit/UIEdgeInsets.h>", "",
     tag_lines, "", cls_fwd, "", proto_fwd, "",
     # The constants and the typedefs copied from the SDK sit, there, where
     # pointers are non-null unless marked; the generated functions and
     # protocols type every object as `id` with no nullability, so the warning
     # that a file marks some pointers but not all is turned off for them.
     "#pragma clang diagnostic push",
     '#pragma clang diagnostic ignored "-Wnullability-completeness"',
     "NS_ASSUME_NONNULL_BEGIN", ""]
h.extend(l for l in data_decl if l)
h.append("")
h.extend(enum_blocks)
h.append("")
h.append("// typedefs")
seen_text = set()
for t in typedefs:
    if t["text"] in seen_text:
        continue
    seen_text.add(t["text"])
    h.append(swift_named_typedef(t))
# Swift sees accessibility's constants and functions as members of a
# UIAccessibility type, which only Swift may see.
if "UIAccessibility" not in _visible:
    h.extend(["#ifdef __swift__", "typedef struct UIAccessibility { void *_unused; } UIAccessibility;", "#endif"])
h.append("")
h.append("NS_ASSUME_NONNULL_END")
h.append("")
h.extend(func_decl)
h.append("")
for n in protocol_order:
    entry = protocols[n]
    parents = [p for p in entry.get("protocols", [])]
    pl = f" <{', '.join(sorted(parents))}>" if parents else ""
    h.append(f"{swift_attributes(api_notes['types'].get(n)).strip()} @protocol {n}{pl}".lstrip())
    h.extend(build_protocol(n, entry))
    h.append("@end\n")
h.append("#pragma clang diagnostic pop")
(headers_dir / f"{GENERATED}Types.h").write_text("\n".join(h) + "\n")

CHUNK = 60
chunks = [class_blocks[i:i + CHUNK] for i in range(0, len(class_blocks), CHUNK)]
umbrella = [PREAMBLE, f"#import <UIKit/{GENERATED}Types.h>"]
for ci, chunk in enumerate(chunks, 1):
    name = f"{GENERATED}Classes{ci}"
    lines = [PREAMBLE, "#import <UIKit/UIKit.h>", ""]
    for n, head, iface, tail_impl, impl in chunk:
        lines.append(head)
        lines.extend(iface)
        lines.append("@end\n")
    (headers_dir / f"{name}.h").write_text("\n".join(lines))
    umbrella.append(f"#import <UIKit/{name}.h>")
(headers_dir / f"{GENERATED}.h").write_text("\n".join(umbrella) + "\n")

# implementation
m = [PREAMBLE, "#import <UIKit/UIKit.h>", "#import <objc/runtime.h>", "#import <float.h>", "",
     "__attribute__((noreturn)) void UIKitDeclaredUnimplemented(id receiver, SEL selector) {",
     '    NSLog(@"UIKit: %@ %@ is declared but has no implementation yet", receiver ? NSStringFromClass(object_getClass(receiver)) : @"", selector ? NSStringFromSelector(selector) : @"");',
     "    abort();", "}", "",
     "@interface UIKitDeclaredWeakBox : NSObject", "@property (nonatomic, weak) id object;",
     "+ (instancetype)boxFor:(id)object;", "@end", "@implementation UIKitDeclaredWeakBox",
     "+ (instancetype)boxFor:(id)object { UIKitDeclaredWeakBox *b = [self new]; b.object = object; return b; }",
     "@end", ""]
m.extend(data_impl)
m.append("")
if array_inits:
    m.append("__attribute__((constructor)) static void UIKitDeclaredMakeArrays(void) {")
    m.extend(array_inits)
    m.append("}")
    m.append("")
m.extend(func_impl)
m.append("")
for n, head, iface, tail_impl, impl in class_blocks:
    m.append(tail_impl)
    m.extend(impl)
    m.append("@end\n")
(sources_dir / f"{GENERATED}.m").write_text("\n".join(m))

# make sure the umbrella header imports the generated headers
uk = (headers_dir / "UIKit.h").read_text()
line = f"#import <UIKit/{GENERATED}.h>"
if line not in uk:
    (headers_dir / "UIKit.h").write_text(uk.rstrip("\n") + "\n" + line + "\n")

print(f"classes {len(class_blocks)} protocols {len(protocol_order)} enum blocks {len(enum_blocks)}"
      f" data {len(data_decl)} functions {len(func_decl)}")
print(f"unsupported {len(unsupported)}, skipped {len(skipped)}")
with open(root / ".build/uikit-declared-unsupported.txt", "w") as f:
    f.write("\n".join(unsupported + skipped))
