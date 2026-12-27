#!/usr/bin/env python3
"""The names of SwiftUI's symbols that programs bind and Swift does not give them.

usage: swiftui-aliases.py EXPORTS OTHER_EXPORTS [DEMANGLER...]
The first file lists the exports of the library the aliases are for, the
other those of the other of SwiftUI and SwiftUICore; each line written is a
symbol and its alias, as ld's -alias_list takes them.
"""

import re, subprocess, sys
pairs = []
symbols = open(sys.argv[1]).read().split()
# A name either image already defines (the core module declares the member
# too) is not aliased: it would be defined twice.
defined = set(symbols) | set(open(sys.argv[2]).read().split())
for symbol in symbols:
    match = re.match(r"^(_\$s7SwiftUI\d+[A-Za-z_0-9]*?[VCO])AAE(.+)$", symbol)
    if match and match.group(1) + match.group(2) not in defined:
        pairs.append((symbol, match.group(1) + match.group(2)))
def demangled(names):
    output = subprocess.run((sys.argv[3:] or ["xcrun", "swift-demangle"]) + ["--compact"], input="\n".join(names),
                            capture_output=True, text=True).stdout
    return output.split("\n")[:len(names)]
original = demangled([a for a, _ in pairs])
alias = demangled([b for _, b in pairs])
for (a, b), x, y in zip(pairs, original, alias):
    if x.replace("(extension in SwiftUI):", "") == y:
        print(a, b)
# Members that take or return NSImage, declared with CompatNSImage (its
# runtime name is NSImage, but Swift mangles it by its own): each gets the
# name Mac apps bind, where it demangles to the same declaration.
appkit_names = ["_$s7SwiftUI5ImageV02nsC0ACSo7NSImageC_tcfC", "_$s7SwiftUI13ImageRendererC02nsC0So7NSImageCSgvg"]
compat = [s for s in symbols if "CompatNSImage" in s]
wanted = dict(zip(demangled(appkit_names), appkit_names))
for symbol, name in zip(compat, demangled(compat)):
    key = name.replace("(extension in SwiftUI):", "").replace("CompatNSImage", "NSImage")
    if key in wanted and wanted[key] not in defined:
        print(symbol, wanted[key])
