#!/usr/bin/env python3
"""Writes UIKitPrivate's table of strongly directional characters.

The table holds the Bidi_Class property of the Unicode Character Database,
reduced to what the first-strong rule of the Bidirectional Algorithm (UAX #9,
P2 and P3) asks: left to right (class L), right to left (classes R and AL),
or neither. The classes are read from Python's unicodedata module, which
carries the database; the version it carries is written into the table.
A code point with no character has the class the database gives it by
default (R or AL in the right-to-left blocks, L in most others), which
needs a Python whose unicodedata reports those defaults (3.15 does); with
an older one the script stops.

Usage: Scripts/generate-uikit-strong-directions.py [output.swift]
  The default output is
  Frameworks/UIKit/Private/Sources/UIKitPrivate/StrongDirectionTable.swift.
"""
import os
import sys
import unicodedata

NEITHER, LEFT_TO_RIGHT, RIGHT_TO_LEFT = 0, 1, 2


def strength(code_point):
    bidi_class = unicodedata.bidirectional(chr(code_point))
    if bidi_class == "L":
        return LEFT_TO_RIGHT
    if bidi_class in ("R", "AL"):
        return RIGHT_TO_LEFT
    return NEITHER


def changes():
    """The code points at which the strength changes, each with the strength from there on."""
    found = []
    current = NEITHER
    for code_point in range(0x110000):
        value = strength(code_point)
        if value != current:
            found.append((code_point, value))
            current = value
    return found


def render(found):
    lines = [
        "// Written by Scripts/generate-uikit-strong-directions.py; do not edit by hand.",
        "// Source: the Bidi_Class property of the Unicode Character Database %s" % unicodedata.unidata_version,
        "// (DerivedBidiClass.txt, with its defaults for code points that have no character), which is under",
        "// the Unicode License v3.",
        "",
        "/// Where the strong direction of characters changes, in code point order.",
        "enum StrongDirectionTable {",
        "    /// The version of the Unicode Character Database the table was made from.",
        '    static let unicodeVersion = "%s"' % unicodedata.unidata_version,
        "",
        "    /// One entry for each code point at which the direction changes: the code point times four, plus",
        "    /// 1 where characters run left to right from there on (class L), 2 where they run right to left",
        "    /// (classes R and AL), 0 where they have no strong direction. Before the first entry there is none.",
        "    static let changes: [UInt32] = [",
    ]
    entries = ["0x%X" % (code_point << 2 | value) for code_point, value in found]
    for start in range(0, len(entries), 10):
        lines.append("        " + ", ".join(entries[start:start + 10]) + ",")
    lines += ["    ]", "}", ""]
    return "\n".join(lines)


def main(arguments):
    if len(arguments) > 1:
        sys.exit(__doc__)
    # U+0378 and U+05FF have no character; their default classes are L and R.
    if unicodedata.bidirectional("\u0378") != "L" or unicodedata.bidirectional("\u05FF") != "R":
        sys.exit("this Python's unicodedata gives no default Bidi_Class to unassigned code points; use Python 3.15 or later")
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    default = os.path.join(root, "Frameworks/UIKit/Private/Sources/UIKitPrivate/StrongDirectionTable.swift")
    with open(arguments[0] if arguments else default, "w") as output:
        output.write(render(changes()))


if __name__ == "__main__":
    main(sys.argv[1:])
