#!/usr/bin/env python3
"""Turn a module's .swiftinterface into compilable declarations.

Usage: stub-interface.py <Module.swiftinterface> > Declarations.swift

Only declarations are kept. An interface lists members without bodies, and
lists a few with inlinable bodies; those bodies are dropped. Every
function, initializer, accessor and stored property gets a placeholder body
that stops the program, so the output compiles into a library that exports
the module's symbols. The bodies are then written by hand, from a spec.
"""
import re
import sys

PLACEHOLDER = "fatalError(\"not implemented\")"
HELPER = ""

KIND = re.compile(
    r"\b(protocol|class|struct|enum|extension|actor)\b|\bfunc\b|\binit\b|\bsubscript\b|\bvar\b|\blet\b|\bdeinit\b"
)


def strip_attrs(s):
    """The line without its attributes, `@name` and `@name(...)`."""
    out = []
    i = 0
    while i < len(s):
        if s[i] == "@":
            j = i + 1
            while j < len(s) and (s[j].isalnum() or s[j] in "_:."):
                j += 1
            if j < len(s) and s[j] == "(":
                depth = 0
                in_str = False
                while j < len(s):
                    c = s[j]
                    if c == "\\" and in_str:
                        j += 1
                    elif c == '"':
                        in_str = not in_str
                    elif not in_str and c == "(":
                        depth += 1
                    elif not in_str and c == ")":
                        depth -= 1
                        if depth == 0:
                            j += 1
                            break
                    j += 1
            i = j
            continue
        out.append(s[i])
        i += 1
    return re.sub(r"\s+", " ", "".join(out)).strip()


def opener(line):
    """The kind of scope a line opens, or None."""
    s = strip_attrs(line)
    if not s.endswith("{"):
        return None
    m = re.search(r"\b(protocol|class|struct|enum|extension|actor)\b", s)
    if m and not re.search(r"\b(func|init|subscript|var|let)\b", s[: m.start()]):
        return m.group(1)
    return "other"


def placeholder_for(line):
    """A body for a declaration, which is a stop unless the result type is an
    opaque async sequence; an empty stream is a value of such a type."""
    m = re.search(r"-> some _Concurrency::AsyncSequence<(.+), Swift::Never>|: some _Concurrency::AsyncSequence<(.+), Swift::Never>", line)
    if m:
        element = (m.group(1) or m.group(2)).rstrip()
        # strip a trailing where clause
        element = re.split(r"> where ", element)[0] if "> where " in element else element
        return "AsyncStream<%s> { _ in }" % element
    return PLACEHOLDER


def main(path):
    lines = open(path, encoding="utf-8").read().split("\n")
    # An `@abi(...)` spelling is wrapped in a conditional whose other branch
    # is the declaration itself; keep that branch.
    kept = []
    k = 0
    while k < len(lines):
        if "$ABIAttributeSE0479" in lines[k] and lines[k].strip().startswith("#if"):
            k += 1
            while lines[k].strip() != "#else":
                k += 1
            k += 1
            while lines[k].strip() != "#endif":
                kept.append(lines[k])
                k += 1
            k += 1
            continue
        kept.append(lines[k])
        k += 1
    lines = kept
    out = []
    # A stack of scope kinds; the top says whether bodies are wanted.
    stack = []
    i = 0
    n = len(lines)
    while i < n:
        line = lines[i]
        s = line.strip()
        if s.startswith("//") or s == "":
            if s.startswith("//"):
                i += 1
                continue
            out.append(line)
            i += 1
            continue
        if s.startswith("import "):
            out.append(line)
            i += 1
            continue
        if s == "}":
            if stack:
                stack.pop()
            out.append(line)
            i += 1
            continue
        s_nodeinit = re.sub(r"@_hasMissingDesignatedInitializers\s*", "", line)
        if "deinit" in s and s.endswith("deinit"):
            i += 1
            continue
        line = s_nodeinit
        ph = placeholder_for(line)
        s = line.strip()
        top = stack[-1] if stack else None
        kind = opener(line)
        in_protocol = top == "protocol"
        bare = strip_attrs(s)
        is_member = bool(re.match(
            r"^((public|open|package|internal|private|fileprivate|final|static|class|override|required|convenience|mutating|nonmutating|dynamic|indirect|prefix|postfix|infix|nonisolated|isolated|distributed|consuming|borrowing|__consuming|__owned|__shared|nonisolated(?:\(\w+\))?)\s+)*(func|init|subscript)\b", bare))
        # A type or extension header.
        if kind in ("protocol", "class", "struct", "enum", "extension", "actor"):
            stack.append(kind)
            out.append(line)
            i += 1
            continue
        # A property with an accessor block: get/set lines follow.
        if kind == "other" and re.search(r"\b(var|subscript)\b", s) and not re.search(r"\bfunc\b|\binit\b", s):
            j = i + 1
            depth = 1
            accessors = []
            while j < n and depth > 0:
                t = lines[j].strip()
                if depth == 1 and t != "}":
                    m = re.match(r"^((?:@\w+(?:\([^)]*\))?\s+)*(?:mutating\s+|nonmutating\s+)?(?:get|set|_read|_modify|unsafeAddress|unsafeMutableAddress)(?:\s+(?:async|throws|async throws))?)\b", t)
                    if m:
                        accessors.append(m.group(1))
                depth += lines[j].count("{") - lines[j].count("}")
                j += 1
            if accessors:
                out.append(line)
                kept = [a for a in accessors if not re.search(r"\b(_modify|_read|unsafeAddress|unsafeMutableAddress)\b", a)]
                if kept and not any(re.search(r"\bget\b", a) for a in kept) and not in_protocol:
                    accessors = ["get"] + accessors
                for a in accessors:
                    if re.search(r"\b(_modify|_read|unsafeAddress|unsafeMutableAddress)\b", a):
                        continue
                    if in_protocol:
                        out.append("    " + a)
                    else:
                        out.append("    " + re.sub(r"(?<!non)mutating ", "", a) + " { " + ph + " }")
                out.append("  }")
                i = j
                continue
            j = i + 1
            # A property with an inlinable body: skip it, keep a stub.
            depth = 1
            j = i + 1
            while j < n and depth > 0:
                depth += lines[j].count("{") - lines[j].count("}")
                j += 1
            out.append(line.rstrip("{").rstrip() + " { " + ph + " }")
            i = j
            continue
        # A function, initializer or subscript with an inlinable body.
        if kind == "other":
            depth = 1
            j = i + 1
            while j < n and depth > 0:
                depth += lines[j].count("{") - lines[j].count("}")
                j += 1
            head = line.rstrip()[:-1].rstrip()
            out.append(head + " { " + ph + " }")
            i = j
            continue
        # A member with no body: give it one outside protocols.
        if is_member and not in_protocol:
            out.append(line + " { " + ph + " }")
            i += 1
            continue
        # A stored property: becomes a computed one outside protocols.
        if re.search(r"\b(var|let)\b\s+[\w`]+\s*:", s) and not in_protocol and top in ("class", "struct", "enum", "extension", "actor", None):
            if "=" in s.split(":", 1)[1] and not re.search(r"\bsome\b", s):
                line = line.split(" = ")[0]
            if re.search(r"\blet\b", s):
                out.append(re.sub(r"\blet\b", "var", line) + " { " + ph + " }")
            else:
                out.append(line + " {\n    get { " + ph + " }\n    set { " + ph + " }\n  }")
            i += 1
            continue
        out.append(line)
        i += 1
    sys.stdout.write("\n".join(out) + "\n" + HELPER)


if __name__ == "__main__":
    main(sys.argv[1])
