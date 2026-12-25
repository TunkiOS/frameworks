#!/usr/bin/env python3
"""Write the sysroot's API notes: the Swift names and types the macOS SDK
gives the declarations of Foundation, ObjectiveC, os and XPC.

Swift knows an Objective-C declaration by what its header says (which
Scripts/sysroot-headers.py writes) and by the API notes beside it, a file
that renames it (NSBundle to Bundle), hides it, or gives its types and
nullability. Those names are part of the interface Swift code compiles
against, as the declarations are.

Run on a Mac. The SDK's notes are read as data, entry by entry. An entry is
kept when the sysroot's headers have the declaration, with the keys that
name it or type it (KEYS); every message is ours. Comments are not read,
nor the entries for Swift 4 and older. The entries are written sorted, into
the sysroot Scripts/darwin-sysroot.sh is assembling.

usage: sysroot-apinotes.py SYSROOT_DIRECTORY
"""
import os, re, subprocess, sys

FOUNDATION = 'System/Library/Frameworks/Foundation.framework/Headers'
# Module: the SDK's notes, the sysroot's, and the headers of the module.
MODULES = {
    'Foundation': (FOUNDATION + '/Foundation.apinotes', FOUNDATION + '/Foundation.apinotes', FOUNDATION),
    'ObjectiveC': ('usr/include/ObjectiveC.apinotes', 'usr/include/objc/ObjectiveC.apinotes', 'usr/include/objc'),
    'os': ('usr/include/os.apinotes', 'usr/include/os.apinotes', 'usr/include/os'),
    'XPC': ('usr/include/XPC.apinotes', 'usr/include/XPC.apinotes', 'usr/include/xpc'),
}
SECTIONS = ('Classes', 'Protocols', 'Tags', 'Typedefs', 'Enumerators', 'Globals', 'Functions')
MEMBERS = ('Methods', 'Properties', 'Parameters')
KEYS = ('Name', 'Selector', 'Position', 'MethodKind', 'PropertyKind', 'SwiftName', 'SwiftPrivate',
        'SwiftBridge', 'SwiftWrapper', 'SwiftImportAsNonGeneric', 'SwiftImportAsAccessors',
        'Availability', 'AvailabilityMsg', 'DesignatedInit', 'NoEscape', 'Nullability',
        'NullabilityOfRet', 'Type', 'ResultType')
# Keys whose values are words or lists of the format, not strings.
PLAIN = {'Position', 'MethodKind', 'PropertyKind', 'SwiftPrivate', 'SwiftWrapper', 'Availability',
         'SwiftImportAsNonGeneric', 'SwiftImportAsAccessors', 'DesignatedInit', 'NoEscape',
         'Nullability', 'NullabilityOfRet'}


def read(text):
    """Block YAML of the kind API notes use: mappings, sequences and scalars."""
    lines = []
    for raw in text.split('\n'):
        line = re.sub(r'(^|\s)#.*$', '', raw).rstrip()
        if line.strip() not in ('', '---', '...'):
            lines.append([len(line) - len(line.lstrip()), line.strip()])
    at = 0

    def scalar(value):
        value = value.strip()
        if len(value) > 1 and value[0] == value[-1] and value[0] in '\'"':
            return value[1:-1].replace("''", "'") if value[0] == "'" else value[1:-1].replace('\\"', '"')
        return value

    def block():
        nonlocal at
        indent = lines[at][0]
        if lines[at][1].startswith('-'):
            items = []
            while at < len(lines) and lines[at][0] == indent and lines[at][1].startswith('-'):
                rest = lines[at][1][1:].lstrip()
                lines[at] = [indent + len(lines[at][1]) - len(rest), rest]
                items.append(block())
            return items
        if ':' not in lines[at][1]:
            at += 1
            return scalar(lines[at - 1][1])
        entry = {}
        while at < len(lines) and lines[at][0] == indent and not lines[at][1].startswith('- '):
            key, _, value = lines[at][1].partition(':')
            at += 1
            if value.strip():
                entry[key] = scalar(value)
            elif at < len(lines) and (lines[at][0] > indent or lines[at][0] == indent and lines[at][1].startswith('-')):
                entry[key] = block()
        return entry

    return block()


def kept(entry, words):
    """What is ours to write of an entry; None if the sysroot has no such
    declaration."""
    name = entry.get('Name') or entry.get('Selector', '')
    # OS_NAME is the class of an os object type, which a macro makes from NAME.
    if any(part and part not in words and re.sub('^OS_', '', part) not in words for part in re.split(r'[:.]', name)):
        return None
    out = {}
    for key in KEYS:
        if key in entry:
            out[key] = entry[key]
    if 'AvailabilityMsg' in out:
        other = re.search(r"'([^']+)'", out['AvailabilityMsg'])
        out['AvailabilityMsg'] = 'Not available in Swift' + ("; use '%s'" % other.group(1) if other else '') + '.'
    for member in MEMBERS:
        members = [k for k in (kept(m, words) for m in entry.get(member) or []) if k]
        if members:
            out[member] = sorted(members, key=lambda m: (m.get('Name') or m.get('Selector') or '',
                                                         int(m.get('Position', 0)), m.get('MethodKind', ''),
                                                         m.get('PropertyKind', '')))
    return out


def write(entry, indent):
    lines = []
    for key, value in entry.items():
        if isinstance(value, list) and value and isinstance(value[0], dict):
            lines.append('%s%s:' % (indent, key))
            for item in value:
                inner = write(item, indent + '  ')
                inner[0] = indent + '- ' + inner[0].lstrip()
                lines += inner
        else:
            if isinstance(value, list):
                value = '[%s]' % ', '.join(value)
            lines.append('%s%s: %s' % (indent, key, value if key in PLAIN else "'%s'" % value.replace("'", "''")))
    return lines


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    sysroot = sys.argv[1]
    sdk = subprocess.check_output(['xcrun', '--sdk', 'macosx', '--show-sdk-path'], text=True).strip()
    for module, (source, target, headers) in MODULES.items():
        words = set('0123456789')
        for directory, _, names in os.walk(os.path.join(sysroot, headers)):
            for name in names:
                if name.endswith('.h'):
                    words.update(re.findall(r'\w+', open(os.path.join(directory, name)).read()))
        notes, count, dropped = read(open(os.path.join(sdk, source)).read()), 0, []
        lines = ["# The Swift names of the module's declarations, for the sysroot.",
                 '# Written by Scripts/sysroot-apinotes.py; do not edit.', '---', 'Name: ' + module]
        for section in SECTIONS:
            entries = []
            for entry in notes.get(section) or []:
                mine = kept(entry, words)
                if mine:
                    entries.append(mine)
                else:
                    dropped.append(entry['Name'])
            if entries:
                lines += write({section: sorted(entries, key=lambda e: e['Name'])}, '')
                count += len(entries)
        with open(os.path.join(sysroot, target), 'w') as f:
            f.write('\n'.join(lines) + '\n')
        print('%s: %d entries, %d for what the sysroot lacks%s'
              % (module, count, len(dropped), ': ' + ', '.join(dropped) if dropped else ''))


if __name__ == '__main__':
    main()
