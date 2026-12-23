#!/usr/bin/env python3
"""Generate clang API notes that give PureDarwin's dispatch headers the
Swift names the macOS SDK's dispatch headers carry.

The SDK's clang parses both header sets and prints its AST. From the SDK's
AST we read only declarations and their Swift-facing attributes (swift_name,
swift_private, Swift unavailability); no bodies, macros or comments are read
or copied. Each declaration that PureDarwin also declares gets an entry in
Scripts/sysroot/Dispatch.apinotes, static inline functions included: API
notes apply to those as to any other function. Those that PureDarwin lacks,
and that the sysroot does not add itself (SYSROOT_ADDS), go to a report.

usage: dispatch-apinotes.py PUREDARWIN_DISPATCH_DIR PUREDARWIN_OS_DIR REPORT
"""
import os, re, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'sysroot', 'Dispatch.apinotes')
SDK = subprocess.check_output(['xcrun', '--sdk', 'macosx', '--show-sdk-path'], text=True).strip()
MESSAGE = 'Not available in Swift; the Dispatch overlay provides this.'

# Declarations PureDarwin lacks that the sysroot declares itself, by a patch
# to its headers, so they take their notes here like PureDarwin's own.
SYSROOT_ADDS = {
    ('Classes', 'OS_dispatch_queue_serial_executor'),  # patch to dispatch/queue.h
}

# AST node kind -> API notes section
SECTIONS = {
    'FunctionDecl': 'Functions', 'TypedefDecl': 'Typedefs', 'EnumDecl': 'Tags',
    'RecordDecl': 'Tags', 'EnumConstantDecl': 'Enumerators', 'VarDecl': 'Globals',
    'ObjCInterfaceDecl': 'Classes', 'ObjCProtocolDecl': 'Protocols',
}
NOT_NAMES = {'referenced', 'used', 'implicit', 'invalid', 'struct', 'union', 'enum',
             'class', 'definition', 'extern', 'static', 'inline', 'imported', 'hidden'}
LOCATION = re.compile(r'(<scratch space>|<built-in>|/[^\s:<>,]+):\d+:\d+')
NODE = re.compile(r'^([ |`-]*)(\w+) 0x[0-9a-f]+ ?(.*)$')


def ast_dump(include_dirs):
    """Run the SDK's clang over <dispatch/dispatch.h> and return the text AST."""
    flags = ['xcrun', '--sdk', 'macosx', 'clang', '-x', 'objective-c', '-fsyntax-only',
             '-fno-modules', '-fno-color-diagnostics', '-target', 'arm64-apple-macos15.0',
             '-isysroot', SDK, '-D__swift__=1']
    for d in include_dirs:
        flags += ['-isystem', d]
    flags += ['-Xclang', '-ast-dump', '-']
    run = subprocess.run(flags, input='#include <dispatch/dispatch.h>\n', text=True,
                         capture_output=True)
    if run.returncode != 0:
        raise RuntimeError(run.stderr[-2000:])
    return run.stdout


def split_range(text):
    """Split '<range> rest' into the range text and the rest."""
    if not text.startswith('<'):
        return '', text
    depth = 0
    for i, ch in enumerate(text):
        depth += {'<': 1, '>': -1}.get(ch, 0)
        if depth == 0:
            return text[:i + 1], text[i + 1:].lstrip()
    return text, ''


def decl_name(rest):
    """The declared identifier: the last plain word before the type, if any."""
    words = [w for w in rest.split("'")[0].split()
             if w not in NOT_NAMES and re.fullmatch(r'[A-Za-z_]\w*', w)]
    return words[-1] if words else None


def parse(text, wanted):
    """Collect {(section, name): info} for declarations `wanted(name, file)` accepts.

    info holds 'swift_name', 'private', 'unavailable', 'header', 'inline'."""
    decls, stack, current_file = {}, [], None
    for line in text.splitlines():
        m = NODE.match(line)
        if not m:
            continue
        depth, kind, rest = len(m.group(1)) // 2, m.group(2), m.group(3)
        for p in ('prev ', 'parent '):
            rest = re.sub(p + r'0x[0-9a-f]+ ', '', rest)
        rng, tail = split_range(rest)
        for loc in LOCATION.findall(rng):
            current_file = loc
        loc = LOCATION.match(tail)
        decl_file = loc.group(1) if loc and loc.group(1).startswith('/') else current_file
        for f in LOCATION.findall(tail):
            current_file = f
        while stack and stack[-1][0] >= depth:
            stack.pop()
        parent = stack[-1][1] if stack else None

        if kind in SECTIONS and (depth == 1 or (kind == 'EnumConstantDecl' and parent)):
            name = decl_name(LOCATION.sub('', tail).replace('col:', ' ').replace('line:', ' '))
            ok = name is not None and wanted(name, decl_file)
            if kind == 'EnumConstantDecl':
                ok = ok or parent.get('ok')
            elif name is None:  # an anonymous enum: its constants decide for themselves
                ok = kind == 'EnumDecl' and wanted('', decl_file)
            node = {'ok': ok}
            if ok and name:
                info = decls.setdefault((SECTIONS[kind], name),
                                        {'header': decl_file, 'kind': kind})
                info['inline'] = info.get('inline') or (
                    kind == 'FunctionDecl' and ' inline' in tail.split("'")[-1])
                node['info'] = info
            stack.append((depth, node))
        elif kind.endswith('Attr') and parent and parent.get('info') and depth == stack[-1][0] + 1:
            info = parent['info']
            if kind == 'SwiftNameAttr':
                info['swift_name'] = re.findall(r'"([^"]*)"', tail)[-1]
            elif kind == 'SwiftPrivateAttr':
                info['private'] = True
            elif kind == 'AvailabilityAttr' and re.search(r'> swift .* Unavailable', rest):
                info['unavailable'] = True
            stack.append((depth, {}))
        else:
            stack.append((depth, {}))
    return decls


def has_swift_attrs(info):
    return any(info.get(k) for k in ('swift_name', 'private', 'unavailable'))


def sdk_header(name, path):
    """SDK declarations we care about: those spelled in dispatch/, plus the
    dispatch classes that os/object.h's macros generate, and OS_object."""
    path = path or ''
    return ('/usr/include/dispatch/' in path or
            re.match(r'(OS_)?_*dispatch|OS_object$', name, re.I) is not None)


def puredarwin_decls(dispatch_dir, os_dir, fallback_files):
    """Parse PureDarwin's headers in place of the SDK's; on failure, match by identifier."""
    with tempfile.TemporaryDirectory() as tmp:
        shutil.copytree(dispatch_dir, os.path.join(tmp, 'dispatch'))
        os.mkdir(os.path.join(tmp, 'os'))
        for h in ('object.h', 'base.h'):
            shutil.copy(os.path.join(os_dir, h), os.path.join(tmp, 'os', h))
        mine = os.path.realpath(tmp)
        try:
            return parse(ast_dump([tmp]), lambda name, path: path is None or
                         os.path.realpath(path).startswith(mine) or
                         path.startswith('<')), None
        except RuntimeError as error:
            words = set()
            for f in fallback_files:
                words |= set(re.findall(r'\w+', open(f, errors='replace').read()))
            return words, str(error)


def write_notes(entries):
    sections = {}
    for (section, name), info in sorted(entries.items()):
        lines = ['  - Name: ' + name]
        if info.get('swift_name'):
            lines.append("    SwiftName: '%s'" % info['swift_name'])
        if info.get('private'):
            lines.append('    SwiftPrivate: true')
        if info.get('unavailable'):
            lines += ['    Availability: nonswift', "    AvailabilityMsg: '%s'" % MESSAGE]
        sections.setdefault(section, []).append('\n'.join(lines))
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w') as out:
        out.write('# Swift names for the sysroot\'s Dispatch module, matching the\n'
                  '# macOS SDK. Generated by Scripts/dispatch-apinotes.py; do not edit.\n'
                  '---\nName: Dispatch\n')
        for section in sorted(sections):
            out.write(section + ':\n' + '\n'.join(sections[section]) + '\n')
    return {s: len(v) for s, v in sections.items()}


def main():
    dispatch_dir, os_dir, report = sys.argv[1:4]
    sdk = {k: v for k, v in parse(ast_dump([]), sdk_header).items() if has_swift_attrs(v)}
    # Fallback sources: the synthesized Swift interface beside the headers, and the headers.
    swift_api = os.path.join(os.path.dirname(dispatch_dir.rstrip('/')), 'Dispatch.swift')
    fallback = [os.path.join(dispatch_dir, f) for f in os.listdir(dispatch_dir) if f.endswith('.h')]
    fallback += [swift_api] if os.path.exists(swift_api) else []
    theirs, error = puredarwin_decls(dispatch_dir, os_dir, fallback)

    def present(key):
        return key in SYSROOT_ADDS or (key[1] in theirs if error else key in theirs)
    notes = {k: v for k, v in sdk.items() if present(k)}
    missing = sorted(k for k, v in sdk.items() if not present(k) and not v['inline'])
    inline = sorted(k[1] for k, v in sdk.items() if not present(k) and v['inline'])
    counts = write_notes(notes)

    with open(report, 'w') as out:
        if error:
            out.write('PureDarwin headers did not parse; matched by identifier.\n%s\n\n' % error)
        out.write('Declarations the SDK annotates for Swift that PureDarwin lacks:\n')
        for key in missing:
            v = sdk[key]
            note = ', '.join(filter(None, [
                v.get('swift_name') and 'swift_name ' + v['swift_name'],
                v.get('private') and 'swift_private',
                v.get('unavailable') and 'unavailable in Swift']))
            out.write('%s\t%s\t%s\t%s\n' % (key[1], v['kind'], note,
                                            v['header'].split('/usr/include/')[-1]))
        out.write('\nStatic inline functions with Swift attributes that PureDarwin lacks\n'
                  '(the sysroot must declare and define its own):\n')
        out.write(''.join(n + '\n' for n in inline))
    print('wrote', OUT, counts, '; missing', len(missing), '; inline', len(inline),
          '; fallback' if error else '')


if __name__ == '__main__':
    main()
