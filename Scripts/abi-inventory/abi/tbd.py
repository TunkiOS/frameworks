"""Reads linker stubs (.tbd, version 4) for their exported symbol names."""

import re

_FLOW = re.compile(r"([A-Za-z][\w-]*):\s*\[((?:'[^']*'|\"[^\"]*\"|[^\]'\"])*)\]")
_ITEM = re.compile(r"'([^']*)'|\"([^\"]*)\"|([^\s,'\"][^,]*?)(?=\s*(?:,|$))")
_SECTION = re.compile(r"^([A-Za-z][\w-]*):", re.MULTILINE)
_INSTALL = re.compile(r"^install-name:\s*(?:'([^']*)'|\"([^\"]*)\"|(\S+))", re.MULTILINE)

# How each list in an export block is spelled in a Mach-O symbol table.
_SYMBOL_LISTS = {
    "symbols": ("symbol", ("{}",)),
    "weak-symbols": ("weak", ("{}",)),
    "thread-local-symbols": ("tls", ("{}",)),
    "objc-classes": ("class", ("_OBJC_CLASS_$_{}", "_OBJC_METACLASS_$_{}")),
    "objc-eh-types": ("ehtype", ("_OBJC_EHTYPE_$_{}",)),
    "objc-ivars": ("ivar", ("_OBJC_IVAR_$_{}",)),
}


def items(text):
    """The entries of the inside of one flow sequence."""
    return [a or b or c for a, b, c in _ITEM.findall(text.replace("\n", " "))]


def _blocks(section):
    """The `- targets: [...]` entries of one section, as dictionaries."""
    for chunk in re.split(r"^\s*- (?=targets:)", section, flags=re.MULTILINE)[1:]:
        yield {key: items(value) for key, value in _FLOW.findall(chunk)}


def _sections(document):
    marks = list(_SECTION.finditer(document))
    for index, mark in enumerate(marks):
        end = marks[index + 1].start() if index + 1 < len(marks) else len(document)
        yield mark.group(1), document[mark.end():end]


def matches(targets, arch, platform):
    """Whether a stub's target list covers an architecture on a platform.
    Stubs name the Apple silicon slice arm64e, which arm64 clients bind to."""
    names = {f"{arch}-{platform}"}
    if arch == "arm64":
        names.add(f"arm64e-{platform}")
    return not names.isdisjoint(targets)


def parse(text, arch, platform):
    """One dictionary per library document in the stub that has this target:
    install_name, exports ({symbol: kind}) and reexports (install names)."""
    libraries = []
    for document in re.split(r"^--- !tapi-tbd.*$", text, flags=re.MULTILINE):
        install = _INSTALL.search(document)
        if not install:
            continue
        sections = dict(_sections(document))
        head = _FLOW.search("targets:" + sections.get("targets", ""))
        if not head or not matches(items(head.group(2)), arch, platform):
            continue
        exports, reexports = {}, []
        for name in ("exports", "reexports"):
            for block in _blocks(sections.get(name, "")):
                if not matches(block.get("targets", []), arch, platform):
                    continue
                for key, (kind, spellings) in _SYMBOL_LISTS.items():
                    for entry in block.get(key, []):
                        if entry.startswith("$ld$"):
                            continue
                        for spelling in spellings:
                            exports[spelling.format(entry)] = kind
        for block in _blocks(sections.get("reexported-libraries", "")):
            if matches(block.get("targets", []), arch, platform):
                reexports.extend(block.get("libraries", []))
        libraries.append({
            "install_name": next(filter(None, install.groups())),
            "exports": exports,
            "reexports": reexports,
        })
    return libraries
