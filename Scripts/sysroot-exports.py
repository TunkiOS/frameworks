#!/usr/bin/env python3
"""Write the sysroot's symbol lists (Sysroot/exports) for the system
libraries that everything links to: libSystem and the libraries it
re-exports, libobjc, libc++ with libc++abi, zlib, bzip2, CUPS, SQLite,
libcompression, ICU, CoreFoundation and Foundation.

Run on a Mac. A library's list holds the symbols that code built against
the sysroot can bind to:

- what the sysroot's own headers declare (each function and variable by its
  linker symbol, each Objective-C class by name), for arm64 and x86_64, as
  C, as Objective-C and as Swift's importer reads Objective-C;
- what Sysroot/exports/extra.txt names: symbols that compilers and this
  repository's code refer to without a header;
- for the libraries in WHOLE, which have no headers of their own or are
  reached mostly from compiled code (the compiler's runtime, blocks, the
  unwinder, the Objective-C runtime, the C++ library), every export.

Each is listed only if the macOS SDK's stub of that library exports it, and
under the library that exports it there, so that what links to it binds as
it does against Xcode's SDK. From the SDK's stubs come names, the library
each belongs to and the libraries' versions, nothing else.

usage: sysroot-exports.py SYSROOT_DIRECTORY ASSEMBLED
       sysroot-exports.py --undefined SYSROOT_DIRECTORY BINARY...
SYSROOT_DIRECTORY is Sysroot, whose exports/ is written; every header is read
from ASSEMBLED, the sysroot Scripts/darwin-sysroot.sh made (MacOSX.sdk).
The second form lists the symbols a Mach-O binds to these libraries that
the lists lack, as lines for extra.txt.
"""
import json, os, re, subprocess, sys, tempfile

UMBRELLAS = {
    'libSystem.B': 'usr/lib/libSystem.B.tbd',
    'libobjc.A': 'usr/lib/libobjc.A.tbd',
    'libc++.1': 'usr/lib/libc++.1.tbd',
    'libz.1': 'usr/lib/libz.1.tbd',
    'libbz2.1.0': 'usr/lib/libbz2.1.0.tbd',
    'libcups.2': 'usr/lib/libcups.2.tbd',
    'libsqlite3': 'usr/lib/libsqlite3.tbd',
    'libcompression': 'usr/lib/libcompression.tbd',
    'libicucore.A': 'usr/lib/libicucore.A.tbd',
    'CoreFoundation': 'System/Library/Frameworks/CoreFoundation.framework/CoreFoundation.tbd',
    'Foundation': 'System/Library/Frameworks/Foundation.framework/Foundation.tbd',
}
WHOLE = {
    '/usr/lib/system/libcompiler_rt.dylib',
    '/usr/lib/system/libsystem_blocks.dylib',
    '/usr/lib/system/libunwind.dylib',
    '/usr/lib/libobjc.A.dylib',
    '/usr/lib/libc++.1.dylib',
    '/usr/lib/libc++abi.dylib',
}
ARCHES = {'arm64': 'arm64e-macos', 'x86_64': 'x86_64-macos'}


def sdk_path():
    return subprocess.check_output(['xcrun', '--sdk', 'macosx', '--show-sdk-path'], text=True).strip()


def stub(sdk, path):
    """A stub of the SDK's as (libraries in order, {install name: {(kind, symbol): {arches}}})."""
    with tempfile.NamedTemporaryFile(suffix='.json') as converted:
        subprocess.check_call(['xcrun', 'llvm-readtapi', '--filetype=tbd-v5', os.path.join(sdk, path), '-o', converted.name])
        tbd = json.load(open(converted.name))
    libraries, symbols = [], {}
    main = tbd['main_library']
    for library in [main] + tbd.get('libraries', []):
        name = library['install_names'][0]['name']
        every = set(t['target'] for t in library['target_info'])
        info = {'name': name,
                'current': library.get('current_versions', [{'version': '1'}])[0]['version'],
                'compatibility': library.get('compatibility_versions', [{'version': '1'}])[0]['version'],
                'umbrella': library.get('parent_umbrellas', [{}])[0].get('umbrella'),
                'reexports': [n for e in library.get('reexported_libraries', []) for n in e['names']]}
        libraries.append(info)
        table = symbols.setdefault(name, {})
        # A library that passes on some of another's symbols (libc++ those of
        # libc++abi, libsystem_c those of libsystem_platform) has them as its
        # own to whoever links to it.
        for entry in library.get('exported_symbols', []) + library.get('reexported_symbols', []):
            targets = set(entry.get('targets', every))
            arches = set(arch for arch, target in ARCHES.items() if target in targets)
            for section in ('text', 'data'):
                for kind, names in entry.get(section, {}).items():
                    for symbol in names:
                        table.setdefault((kind, symbol), set()).update(arches)
    return libraries, symbols


def headers(sysroot):
    """Every header of the sysroot, and whether it is only for Objective-C."""
    include, found = os.path.join(sysroot, 'usr/include'), []
    for at, directories, names in os.walk(include):
        if at == include:
            directories[:] = [d for d in directories if d not in ('c++', 'SwiftShims', '_darwin', '_DarwinModules')]
        for name in names:
            if name.endswith('.h'):
                path = os.path.relpath(os.path.join(at, name), include)
                found.append((path, path.startswith('objc/')))
    found.sort()
    return found + [('CoreFoundation/CoreFoundation.h', False), ('Foundation/Foundation.h', True)]


def declared(sysroot, roots):
    """{arch: (linker symbols, class names)} of what the sysroot's headers declare."""
    found = {}
    for arch in ARCHES:
        symbols, classes = set(), set()
        for mode in ('c', 'objc', 'swift'):
            source = ''.join('#include <%s>\n' % name for name, objc in roots if mode != 'c' or not objc)
            command = ['xcrun', 'clang', '-x', 'c' if mode == 'c' else 'objective-c', '-target', arch + '-apple-macos15.0',
                       '-isysroot', sysroot, '-w', '-fsyntax-only', '-Xclang', '-ast-dump=json', '-']
            if mode == 'swift':
                command[-1:-1] = ['-D__swift__=60400']
            done = subprocess.run(command, input=source, text=True, capture_output=True)
            if done.returncode:
                sys.exit('the headers do not compile (%s %s):\n%s' % (arch, mode, done.stderr[-2000:]))
            for node in json.loads(done.stdout).get('inner', []):
                if node['kind'] in ('FunctionDecl', 'VarDecl') and node.get('mangledName'):
                    symbols.add(node['mangledName'])
                elif node['kind'] == 'ObjCInterfaceDecl':
                    classes.add(node['name'])
        found[arch] = (symbols, classes)
    return found


def read_lists(directory):
    have = set()
    for name in UMBRELLAS:
        path = os.path.join(directory, name + '.txt')
        if os.path.exists(path):
            for line in open(path):
                fields = line.split('#', 1)[0].split()
                if len(fields) >= 3 and fields[0] != 'library':
                    have.add(fields[2] if fields[1] not in ('objc_class',) else '_OBJC_CLASS_$_' + fields[2])
    return have


def undefined(arguments):
    sysroot, binaries = arguments[0], arguments[1:]
    have = read_lists(os.path.join(sysroot, 'exports'))
    wanted = set()
    for binary in binaries:
        out = subprocess.run(['xcrun', 'nm', '-um', binary], text=True, capture_output=True).stdout
        for line in out.split('\n'):
            m = re.match(r'\s*\(undefined\) (?:weak )?external (\S+) \(from (libSystem|libobjc|libc\+\+|libc\+\+abi|CoreFoundation|Foundation)\)', line)
            if m and m.group(1) not in have and not m.group(1).startswith('_OBJC_METACLASS_$_'):
                wanted.add(m.group(1))
    print('\n'.join(sorted(wanted)))


def main():
    arguments = sys.argv[1:]
    if arguments[:1] == ['--undefined']:
        return undefined(arguments[1:])
    if len(arguments) != 2:
        sys.exit(__doc__)
    sysroot = os.path.abspath(arguments[1])
    roots = headers(sysroot)
    directory = os.path.join(arguments[0], 'exports')
    os.makedirs(directory, exist_ok=True)
    extra = set()
    extra_file = os.path.join(directory, 'extra.txt')
    if os.path.exists(extra_file):
        for line in open(extra_file):
            fields = line.split('#', 1)[0].split()
            extra.update(fields[:1])
    sdk = sdk_path()
    names = declared(sysroot, roots)
    used = set()
    for umbrella, path in UMBRELLAS.items():
        libraries, symbols = stub(sdk, path)
        lines = ['# The symbols of %s and the libraries it re-exports that code built against' % umbrella,
                 '# the sysroot binds to. Written by Scripts/sysroot-exports.py; see Sysroot/README.md.',
                 '#', '# library <install name> <current version> <compatibility version> [<umbrella>]',
                 '# reexport <install name of a library in another list>',
                 '# <install name> <kind> <symbol> [<the one architecture that has it>]']
        for info in libraries:
            lines.append('library %s %s %s%s' % (info['name'], info['current'], info['compatibility'],
                                                 ' ' + info['umbrella'] if info['umbrella'] else ''))
        # What the library re-exports that has a stub, and so a list, of its own.
        own = set(info['name'] for info in libraries)
        lines += ['reexport %s' % name for name in libraries[0]['reexports'] if name not in own]
        count = 0
        for info in libraries:
            name = info['name']
            for (kind, symbol), arches in sorted(symbols[name].items()):
                keep = set()
                for arch in arches:
                    functions, classes = names[arch]
                    full = '_OBJC_CLASS_$_' + symbol if kind == 'objc_class' else symbol
                    if name in WHOLE or symbol in extra or full in extra or \
                            (kind == 'objc_class' and symbol in classes) or (kind != 'objc_class' and symbol in functions):
                        keep.add(arch)
                        used.add(symbol)
                        used.add(full)
                if keep:
                    lines.append('%s %s %s%s' % (name, kind, symbol, '' if keep == set(ARCHES) else ' ' + keep.pop()))
                    count += 1
        with open(os.path.join(directory, umbrella + '.txt'), 'w') as f:
            f.write('\n'.join(lines) + '\n')
        print('%s: %d symbols in %d libraries' % (umbrella, count, len(libraries)))
    stray = sorted(extra - used)
    if stray:
        print('extra.txt names that no stub of the SDK exports: ' + ' '.join(stray))


if __name__ == '__main__':
    main()
