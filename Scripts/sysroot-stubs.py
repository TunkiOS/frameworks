#!/usr/bin/env python3
"""Write link stubs (.tbd files) into a sysroot from the symbol lists in
Sysroot/exports.

Each list names a library, the libraries it re-exports, and their symbols
(Scripts/sysroot-exports.py writes them). A list becomes one stub, at the
place its first library's install name gives: usr/lib/libSystem.B.tbd for
/usr/lib/libSystem.B.dylib, with the unversioned name (libSystem.tbd) as a
link to it, and <Name>.framework/<Name>.tbd for a framework. A re-exported
library that can also be linked by name (one without an umbrella) gets a
stub of its own beside it. The stubs are TBD version 5 (JSON), for
arm64 and x86_64 macOS.

A list's "reexport" lines name libraries of other lists that its first
library re-exports. The stub holds a copy of each, and of what they
re-export in turn, so that linking to it needs no other file.

usage: sysroot-stubs.py EXPORTS_DIRECTORY SYSROOT
"""
import json, os, re, sys

TARGETS = {'arm64': 'arm64-macos', 'x86_64': 'x86_64-macos'}


def read(path):
    libraries, symbols, reexports = [], {}, []
    for line in open(path):
        fields = line.split('#', 1)[0].split()
        if not fields:
            continue
        if fields[0] == 'library':
            libraries.append({'name': fields[1], 'current': fields[2], 'compatibility': fields[3],
                              'umbrella': fields[4] if len(fields) > 4 else None})
        elif fields[0] == 'reexport':
            reexports.append(fields[1])
        else:
            arch = fields[3] if len(fields) > 3 else None
            symbols.setdefault(fields[0], {}).setdefault(arch, {}).setdefault(fields[1], []).append(fields[2])
    return libraries, symbols, reexports


def document(library, symbols, reexports):
    entry = {'target_info': [{'target': t} for t in TARGETS.values()],
             'install_names': [{'name': library['name']}],
             'current_versions': [{'version': library['current']}]}
    if library['compatibility'] != '1':
        entry['compatibility_versions'] = [{'version': library['compatibility']}]
    if library['umbrella']:
        entry['parent_umbrellas'] = [{'umbrella': library['umbrella']}]
    if reexports:
        entry['reexported_libraries'] = [{'names': reexports}]
    exported = []
    for arch, kinds in sorted(symbols.get(library['name'], {}).items(), key=lambda item: item[0] or ''):
        group = {'data': {kind: sorted(names) for kind, names in sorted(kinds.items())}}
        if arch:
            group = dict(targets=[TARGETS[arch]], **group)
        exported.append(group)
    if exported:
        entry['exported_symbols'] = exported
    return entry


def place(root, install_name):
    m = re.match(r'/(System/Library/(?:Private)?Frameworks/([^/]+)\.framework)/', install_name)
    if m:
        return os.path.join(root, m.group(1), m.group(2) + '.tbd'), None
    stub = os.path.join(root, os.path.splitext(install_name)[0].lstrip('/') + '.tbd')
    plain = re.sub(r'(\.[A-Z0-9]+)+\.tbd$', '.tbd', stub)
    return stub, plain if plain != stub else None


def write(path, link, tbd):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    for old in (path, link):
        if old and os.path.lexists(old):
            os.remove(old)
    with open(path, 'w') as f:
        json.dump(tbd, f, indent=1)
        f.write('\n')
    if link:
        os.symlink(os.path.basename(path), link)


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    exports, root = sys.argv[1:]
    lists = {}  # by the install name of each list's first library
    for name in sorted(os.listdir(exports)):
        if name == 'extra.txt' or not name.endswith('.txt'):
            continue
        libraries, symbols, reexports = read(os.path.join(exports, name))
        if libraries:
            lists[libraries[0]['name']] = (libraries, symbols, reexports)
    for libraries, symbols, reexports in lists.values():
        main_library, others = libraries[0], libraries[1:]
        tbd = {'tapi_tbd_version': 5,
               'main_library': document(main_library, symbols, [l['name'] for l in others] + reexports)}
        documents = [document(l, symbols, []) for l in others]
        pending, seen = list(reexports), set()
        while pending:
            name = pending.pop(0)
            if name in seen:
                continue
            seen.add(name)
            if name not in lists:
                sys.exit('%s re-exports %s, which has no list' % (main_library['name'], name))
            theirs, their_symbols, their_reexports = lists[name]
            documents.append(document(theirs[0], their_symbols, their_reexports))
            pending += their_reexports
        if documents:
            tbd['libraries'] = documents
        path, link = place(root, main_library['name'])
        write(path, link, tbd)
        for library in others:
            if not library['umbrella']:
                path, link = place(root, library['name'])
                write(path, link, {'tapi_tbd_version': 5, 'main_library': document(library, symbols, [])})


if __name__ == '__main__':
    main()
