#!/usr/bin/env python3
"""Rewrites the iOS and Mac Catalyst availability of a framework's hand-written
headers to match the SDK's declarations.

Usage: Scripts/sync-header-availability.py <Framework> <coverage report>...
           [--reference <target>=<reference scan>]... [--dry-run]

Each coverage report is one written by Scripts/check-framework-abi.sh, with
its reference and candidate scans beside it (reference/<Framework>.json and
candidate/<Framework>.json). Every declaration a report lists with an
availability difference is found in the header the candidate scan names, at
its line, and its availability for `ios` and `macCatalyst` is replaced by the
SDK's, written as API_AVAILABLE, API_DEPRECATED and API_UNAVAILABLE.
Availability for other platforms is kept as it is.

The SDK's availability for both platforms is read from the reference scans
of an iOS and a Mac Catalyst target; give one with --reference when no
report for that target is passed (for example
--reference ios=.build/abi-coverage/arm64-apple-ios18.0/reference/UIKit.json).

Generated headers (named <Framework>Declared*) are left to their generator.
A declaration whose place the script cannot find safely is listed on
standard error, and left for a person to fix.
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
OURS = {"ios", "maccatalyst"}
MACROS = ("API_AVAILABLE", "API_UNAVAILABLE", "API_DEPRECATED_WITH_REPLACEMENT",
          "API_DEPRECATED", "API_OBSOLETED")
MACRO = re.compile(r"\b(" + "|".join(MACROS) + r")\s*\(")
TO_BE_DEPRECATED = "100000"


def platform_of(target):
    return "maccatalyst" if target.endswith("-macabi") else "ios"


def load_reference(path):
    """{usr: availability entry for the scan's own platform, or None}."""
    data = json.load(open(path))
    platform = platform_of(data["target"])
    out = {}
    for d in data["declarations"]:
        entry = None
        for a in d.get("availability") or []:
            if a["domain"].lower() == platform:
                entry = a
        out[d["usr"]] = entry
    return platform, out


# ----------------------------------------------------------------------
# text helpers


def closing(text, i):
    """Index of the parenthesis closing the one at text[i]."""
    depth = 0
    j = i
    while j < len(text):
        ch = text[j]
        if ch == '"':
            j = text.index('"', j + 1)
        elif ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
            if depth == 0:
                return j
        j += 1
    raise ValueError("unbalanced parentheses")


def split_arguments(text):
    parts, depth, cur, j = [], 0, "", 0
    while j < len(text):
        ch = text[j]
        if ch == '"':
            k = text.index('"', j + 1)
            cur += text[j:k + 1]
            j = k + 1
            continue
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        if ch == "," and depth == 0:
            parts.append(cur.strip())
            cur = ""
        else:
            cur += ch
        j += 1
    if cur.strip():
        parts.append(cur.strip())
    return parts


def entry_platform(entry):
    m = re.match(r"(\w+)", entry)
    return m.group(1).lower() if m else ""


def strip_ours(segment):
    """The segment with the ios and macCatalyst entries taken out of its
    availability macros, the message of a deprecation it held, and the
    macros it took out, holding only those entries."""
    out, message, taken, pos = "", None, [], 0
    for m in MACRO.finditer(segment):
        if m.start() < pos:
            continue
        end = closing(segment, m.end() - 1)
        name = m.group(1)
        args = split_arguments(segment[m.end():end])
        lead = []
        if name.startswith("API_DEPRECATED"):
            lead, args = args[:1], args[1:]
            if lead and lead[0] != '""':
                message = (name, lead[0])
        kept = [a for a in args if entry_platform(a) not in OURS]
        ours = [a for a in args if entry_platform(a) in OURS]
        if ours:
            taken.append(f"{name}({', '.join(lead + ours)})")
        out += segment[pos:m.start()]
        if kept:
            out += f"{name}({', '.join(lead + kept)})"
        elif out.endswith(" "):
            out = out[:-1]
        pos = end + 1
    out += segment[pos:]
    return out, message, taken


def version(v):
    if v is None:
        return None
    if v.split(".")[0] == TO_BE_DEPRECATED:
        return "API_TO_BE_DEPRECATED"
    return v


def macros_for(ios, catalyst, message):
    """The availability macros that give these two entries, or raises
    ValueError when they cannot be written."""
    available, deprecated, unavailable = [], [], []
    for name, a in (("ios", ios), ("macCatalyst", catalyst)):
        if a is None:
            continue
        if a.get("obsoleted"):
            raise ValueError("obsoleted")
        if a.get("unavailable"):
            unavailable.append(name)
            continue
        introduced = version(a.get("introduced"))
        if a.get("deprecated"):
            if not introduced:
                raise ValueError("deprecated with no introduction")
            deprecated.append(f"{name}({introduced}, {version(a['deprecated'])})")
        elif introduced:
            available.append(f"{name}({introduced})")
        else:
            raise ValueError("an entry with no version")
    out = []
    if available:
        out.append(f"API_AVAILABLE({', '.join(available)})")
    if deprecated:
        kind, text = message or ("API_DEPRECATED", '""')
        out.append(f"{kind}({text}, {', '.join(deprecated)})")
    if unavailable:
        out.append(f"API_UNAVAILABLE({', '.join(unavailable)})")
    return " ".join(out)


def blank_comments(text):
    """The text with comments and strings blanked out, offsets kept."""
    out = list(text)
    i, n = 0, len(text)
    while i < n:
        if text.startswith("//", i):
            j = text.find("\n", i)
            j = n if j < 0 else j
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            j = n if j < 0 else j + 2
        elif text[i] == '"':
            j = i + 1
            while j < n and text[j] != '"':
                j += 2 if text[j] == "\\" else 1
            # strings stay: macros carry messages, and no string holds a ; here
            i = j + 1
            continue
        else:
            i += 1
            continue
        for k in range(i, j):
            if out[k] != "\n":
                out[k] = " "
        i = j
    return "".join(out)


def statement_end(flat, start):
    """Index of the ; ending the statement from start, or None when a body
    or the end of a container comes first."""
    depth = 0
    i = start
    while i < len(flat):
        ch = flat[i]
        if ch == '"':
            i = flat.index('"', i + 1) + 1
            continue
        if ch in "([":
            depth += 1
        elif ch in ")]":
            depth -= 1
        elif depth == 0 and ch == ";":
            return i
        elif depth == 0 and ch in "{}":
            return None
        elif depth == 0 and flat.startswith("@end", i):
            return None
        i += 1
    return None


PREFIX_LINE = re.compile(r"^\s*((?:(?:API_\w+|NS_\w+|UIKIT_\w+|__\w+)\s*(?:\((?:[^()]|\([^()]*\))*\))?\s*)+)$")


def prefix_lines(lines, index):
    """Indices of the lines just above lines[index] that hold only
    attribute macros, looking past comments."""
    found = []
    k = index - 1
    while k >= 0:
        s = lines[k].strip()
        if not s or s.startswith("//") or s.startswith("/*") or s.startswith("*") or s.endswith("*/"):
            if not s:
                break
            k -= 1
            continue
        if PREFIX_LINE.match(lines[k]) and "_BEGIN" not in s and "_END" not in s:
            found.append(k)
            k -= 1
            continue
        break
    return found


class Unplaced(Exception):
    pass


class Header:
    def __init__(self, path):
        self.path = path
        self.text = path.read_text()
        self.changed = False

    def line_offset(self, line):
        offset = 0
        for _ in range(line - 1):
            offset = self.text.index("\n", offset) + 1
        return offset

    def replace(self, start, end, new):
        self.text = self.text[:start] + new + self.text[end:]
        self.changed = True

    def strip_prefix(self, line_start, keep_lines=False):
        """Takes our platforms out of macro-only lines above the line that
        starts at line_start; returns the deprecation message it found."""
        lines = self.text[:line_start].split("\n")[:-1]
        message = None
        for k in prefix_lines(lines + [""], len(lines)):
            stripped, msg, _ = strip_ours(lines[k])
            message = message or msg
            lines[k] = stripped if stripped.strip() else None
        new = "\n".join(l for l in lines if l is not None)
        new = new + "\n" if lines else ""
        if new != self.text[:line_start]:
            delta = len(new) - line_start
            self.text = new + self.text[line_start:]
            self.changed = True
            return message, delta
        return message, 0

    # -- the kinds

    def statement(self, line, name, ios, catalyst):
        start = self.line_offset(line)
        message, delta = self.strip_prefix(start)
        start += delta
        flat = blank_comments(self.text)
        name_at = re.compile(r"\b" + re.escape(name.split(":")[0]) + r"\b").search(flat, start)
        if not name_at:
            raise Unplaced("name not found on its line")
        end = statement_end(flat, start)
        if end is None:
            raise Unplaced("no ; ends the declaration (a body follows)")
        segment, msg, _ = strip_ours(self.text[start:end])
        message = message or msg
        new = macros_for(ios, catalyst, message)
        segment = segment.rstrip()
        if new:
            segment += " " + new
        self.replace(start, end, segment)

    def enumerator(self, line, name, ios, catalyst):
        start = self.line_offset(line)
        flat = blank_comments(self.text)
        m = re.compile(r"\b" + re.escape(name) + r"\b").search(flat, start)
        if not m or flat.count("\n", start, m.start()) > 0:
            raise Unplaced("enumerator not found on its line")
        j = m.end()
        stop = j
        while stop < len(flat) and flat[stop] not in ",=}":
            if flat[stop] == "(":
                stop = closing(flat, stop)
            stop += 1
        segment, message, _ = strip_ours(self.text[j:stop])
        new = macros_for(ios, catalyst, message)
        tail = segment.strip()
        pieces = [p for p in (new, tail) if p]
        trailing = " " if self.text[stop:stop + 1] == "=" else ""
        self.replace(j, stop, (" " + " ".join(pieces) if pieces else "") + trailing)

    def container(self, line, ios, catalyst, members):
        """A class, protocol or category: macros go on a line of their own
        above the @interface or @protocol line. The members declared in it
        take its availability, so one whose SDK declaration has none (being
        declared in a category there) keeps the container from having any."""
        start = self.line_offset(line)
        end = self.text.find("@end", start)
        last = self.text.count("\n", 0, end) + 1
        if (ios or catalyst) and any(line < m_line <= last and not (r_ios or r_catalyst)
                                     for m_line, r_ios, r_catalyst in members):
            raise Unplaced("members declared in it have no availability in the SDK")
        line_end = self.text.index("\n", start)
        here = self.text[start:line_end]
        at = here.find("@")
        if at < 0:
            raise Unplaced("no @interface or @protocol on its line")
        message, delta = self.strip_prefix(start)
        start += delta
        line_end += delta
        head, msg, _ = strip_ours(self.text[start:start + at])
        message = message or msg
        new = macros_for(ios, catalyst, message)
        head = head.strip()
        indent = re.match(r"\s*", self.text[start:]).group(0)
        prefix = " ".join(p for p in (head, new) if p)
        replacement = (indent + prefix + "\n" if prefix else "") + indent + self.text[start + at:line_end].lstrip()
        self.replace(start, line_end, replacement)

    def braced(self, line, ios, catalyst):
        """An enum or a struct: the macros follow its closing brace."""
        start = self.line_offset(line)
        flat = blank_comments(self.text)
        brace = flat.find("{", start)
        semi = flat.find(";", start)
        if brace < 0 or (0 <= semi < brace):
            raise Unplaced("no body follows")
        depth = 0
        k = brace
        while k < len(flat):
            if flat[k] == "{":
                depth += 1
            elif flat[k] == "}":
                depth -= 1
                if depth == 0:
                    break
            k += 1
        end = flat.find(";", k)
        segment, message, taken = strip_ours(self.text[k + 1:end])
        new = macros_for(ios, catalyst, message)
        tail = segment.strip()
        pieces = [p for p in (tail, new) if p]
        self.replace(k + 1, end, (" " + " ".join(pieces)) if pieces else "")
        if taken and not new and not prefix_lines(self.text[:start].split("\n")[:-1] + [""], self.text[:start].count("\n")):
            # The type keeps the availability it had on the typedef, written
            # before it as the SDK does, where it does not reach the enum.
            indent = re.match(r"[ \t]*", self.text[start:]).group(0)
            self.replace(start, start, indent + " ".join(taken) + "\n")


def main(argv):
    if len(argv) < 3:
        print(__doc__, file=sys.stderr)
        return 2
    framework = argv[1]
    dry = "--dry-run" in argv
    reports, references = [], {}
    rest = [a for a in argv[2:] if a != "--dry-run"]
    i = 0
    while i < len(rest):
        if rest[i] == "--reference":
            key, path = rest[i + 1].split("=", 1)
            references[key.lower().replace("maccatalyst", "maccatalyst")] = load_reference(path)[1]
            i += 2
            continue
        reports.append(pathlib.Path(rest[i]))
        i += 1

    work = {}   # usr -> (candidate declaration)
    candidates = []
    for report_path in reports:
        report = json.load(open(report_path))
        base = report_path.parent
        platform, ref = load_reference(base / "reference" / f"{framework}.json")
        references[platform] = ref
        candidate = {d["usr"]: d for d in json.load(open(base / "candidate" / f"{framework}.json"))["declarations"]}
        candidates.extend(candidate.values())
        for item in report["mismatchedDeclarations"]:
            if "availability" in item["differences"] and item["usr"] in candidate:
                work.setdefault(item["usr"], candidate[item["usr"]])
    for platform in ("ios", "maccatalyst"):
        if platform not in references:
            print(f"no reference scan for {platform}; pass --reference {platform}=<scan>", file=sys.stderr)
            return 2

    headers_dir = ROOT / "Frameworks" / framework / "include" / framework
    headers = {}
    unplaced = []
    # Work from the bottom of each header up, so that the lines of the
    # declarations still to do do not move.
    order = sorted(work.values(), key=lambda d: (pathlib.Path(d["header"]).name, -d["line"]))
    done = 0
    for d in order:
        name = pathlib.Path(d["header"]).name
        label = f"{name}:{d['line']} {d.get('container', '') + '.' if d.get('container') else ''}{d['name']} ({d['kind']})"
        if name.startswith(framework + "Declared"):
            continue
        path = headers_dir / name
        if not path.exists():
            unplaced.append(f"{label}: no header {name}")
            continue
        header = headers.setdefault(name, Header(path))
        ios = references["ios"].get(d["usr"])
        catalyst = references["maccatalyst"].get(d["usr"])
        before = header.text
        try:
            kind = d["kind"]
            if kind == "enum.case":
                header.enumerator(d["line"], d["name"], ios, catalyst)
            elif kind in ("class", "protocol"):
                members = [(m["line"], references["ios"].get(m["usr"]), references["maccatalyst"].get(m["usr"]))
                           for m in candidates if m.get("container") == d["name"]
                           and pathlib.Path(m["header"]).name == name and m["usr"] in references["maccatalyst"]]
                header.container(d["line"], ios, catalyst, members)
            elif kind in ("enum", "struct", "union"):
                header.braced(d["line"], ios, catalyst)
            elif kind in ("method", "type.method", "property", "type.property", "func", "var", "typealias"):
                header.statement(d["line"], d["name"], ios, catalyst)
            else:
                raise Unplaced(f"kind {kind}")
            done += 1
        except (Unplaced, ValueError) as exc:
            header.text = before
            unplaced.append(f"{label}: {exc}")
    for header in headers.values():
        if header.changed and not dry:
            header.path.write_text(header.text)
    print(f"{done} declarations rewritten in {sum(h.changed for h in headers.values())} headers; "
          f"{len(unplaced)} left by hand", file=sys.stderr)
    for line in unplaced:
        print("  " + line, file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
