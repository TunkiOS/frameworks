#!/usr/bin/env python3
"""Compare the sysroot's headers with the macOS SDK's, as a compiler sees them.

Run on a Mac with Xcode; the sysroot itself needs neither. For arm64 and
x86_64, as C, C++, Objective-C with and without automatic reference counting,
and as Swift's importer sees Objective-C, clang reads the sysroot's headers and
the SDK's of the same names, and this script checks that what the sysroot
declares is what macOS has:

- functions and variables: type and linker symbol;
- typedefs: the type named;
- structures and unions: fields in order, with types, bit-field widths, and
  the size and alignment of each; enumerations: enumerators and their values;
- classes, protocols and categories: superclass, methods and properties;
- macros: the integer constants they give, for sample arguments if they
  have parameters. The SDK's are only evaluated by the compiler, never read.

The sysroot declares a part of what the SDK does, so what it leaves out is
counted and is not a failure.

usage: check-sysroot-headers.py SYSROOT [--report FILE] [--arch ARCH]
           [--mode c|cxx|objc|arc|objcxx|arcxx|swift] [--headers "a.h b/c.h"]
           [--only TEXT]
       --headers: read these instead of every header the sysroot has
       TEXT: compare only what is declared in files whose path contains it
exit status: 1 if a declaration differs, is not in the SDK or does not compile
"""
import json, os, re, subprocess, sys

CXX = None  # the directory of libc++'s headers
SAMPLES = [0, 1, 2, 0x7f, 0x80, 0x100, 0x1234, 0x7fffffff]


def clang(sysroot, arch, mode, arguments, source):
    language = 'objective-c' if mode not in ('c', 'cxx') else 'c'
    command = ['xcrun', 'clang', '-x', language + ('++' if mode.endswith('xx') else '')]
    if mode.endswith('xx'):
        # The same C++ library for both: the one the sysroot was given.
        command += ['-nostdinc++', '-isystem', CXX]
    if mode in ('arc', 'arcxx', 'swift'):
        command += ['-fobjc-arc']
    if mode == 'swift':
        command += ['-D__swift__=60400', '-D__SWIFT_ATTR_SUPPORTS_SENDABLE_DECLS=1', '-D__SWIFT_ATTR_SUPPORTS_SENDING=1']
    command += ['-target', arch + '-apple-macos15.0', '-isysroot', sysroot,
                '-iframework', sysroot + '/System/Library/Frameworks', '-w', '-ferror-limit=0'] + arguments + ['-']
    return subprocess.run(command, input=source, encoding='utf-8', errors='replace', capture_output=True)


def includes(roots, mode):
    return ''.join('#include <%s>\n' % name for name, objc in roots if not (objc and mode in ('c', 'cxx')))


def printed(fact, notes):
    """A fact without what depends only on how clang prints a type: a macro
    that an attribute came from (which then stands in the place of the
    nullability), and which typedef of the same type a typedef names."""
    macro = re.search(r'\b(API|OS)_[A-Z_]+ ', fact)
    fact = re.sub(r'\b(API|OS)_[A-Z_]+ ', '', fact)
    fact = re.sub(r'^\w+ = ', '', fact)
    if macro or notes:
        fact = re.sub(r' ?_(Nonnull|Nullable|Null_unspecified)\b', '', fact)
    if macro or notes:
        fact = re.sub(r' = [^,()]*?(?= atomic| copy|[,)]|$)', '', fact)  # a type's desugared form
        fact = re.sub(r'^(.*__attribute__\(\(\w+\)\)) = .*? as ', r'\1 as ', fact)
        fact = re.sub(r'__attribute__\(\(ns_returns_retained\)\)', '', fact)  # compared as an attribute
    return ' '.join(sorted(re.findall(r'\w+|\S', fact))) if macro or notes else fact


def same(theirs, mine, notes):
    """notes: Swift gets the nullability of the SDK's NSObject from API
    notes, and the sysroot's from its header."""
    if theirs == mine:
        return True
    for loose in (False, True) if notes or re.search(r'\b(API|OS)_[A-Z_]+ ', theirs) else (False,):
        if printed(theirs, loose) == printed(mine, loose):
            return True
    return False


ANONYMOUS = re.compile(r'\((unnamed|anonymous)( struct| union| enum)? at [^)]*\)')


def tidy(text):
    return ANONYMOUS.sub('(anonymous)', text or '')


def type_of(node):
    t = node.get('type', {})
    return tidy(t.get('qualType')) + (' = ' + tidy(t['desugaredQualType']) if 'desugaredQualType' in t else '')


# The attributes that change a layout, a call or who owns a result. The
# others (availability, warnings, Swift's names) are not compared: a header
# here says less than the SDK's, or says it where the SDK has API notes.
COMPARED = {'PackedAttr', 'AlignedAttr', 'MaxFieldAlignmentAttr', 'TransparentUnionAttr', 'ReturnsTwiceAttr',
            'NSReturnsRetainedAttr', 'NSReturnsNotRetainedAttr', 'NSReturnsAutoreleasedAttr', 'NSConsumedAttr',
            'NSConsumesSelfAttr', 'CFReturnsRetainedAttr', 'CFReturnsNotRetainedAttr', 'CFConsumedAttr',
            'ObjCRootClassAttr', 'ObjCRequiresSuperAttr', 'ObjCDesignatedInitializerAttr'}


def attributes(node):
    return sorted(i['kind'] for i in node.get('inner', []) if i['kind'] in COMPARED and not i.get('implicit'))


def record(node):
    fields = []
    for inner in node.get('inner', []):
        kind = inner['kind']
        if kind == 'FieldDecl':
            width = ''
            if inner.get('isBitfield'):
                width = ':' + str(next((i.get('value') for i in inner.get('inner', []) if 'value' in i), '?'))
            fields.append('%s %s%s' % (type_of(inner), inner.get('name', ''), width))
        elif kind == 'RecordDecl' and inner.get('completeDefinition'):
            fields.append('%s { %s }' % (inner.get('tagUsed'), record(inner)))
        elif kind in COMPARED:
            fields.append(kind)
    return '; '.join(fields)


def files(node, last=[None]):
    """Note on every declaration the file it is in. The compiler names a
    file only where it changes from the last location it printed."""
    def visit(place):
        for key in ('spellingLoc', 'expansionLoc'):
            if key in place:
                visit(place[key])
        last[0] = place.get('file', last[0])
    visit(node.get('loc', {}))
    where = last[0]
    for end in node.get('range', {}).values():
        visit(end)
    for inner in node.get('inner', []):
        files(inner)
    node['_file'] = where or ''


def constant(node):
    """The value the compiler gives an enumerator's expression, which may be
    under a conversion to the enumeration's own type; None without one."""
    for inner in node.get('inner', []):
        if 'Expr' in inner['kind'] or 'Literal' in inner['kind']:
            value = inner.get('value') if inner['kind'] == 'ConstantExpr' else None
            value = {'true': '1', 'false': '0'}.get(value, value)
            value = constant(inner) if value is None else value
            if value is not None:
                return value
    return None


def facts(tree, only=None):
    found, inlines = {}, {}

    def enumeration(node):
        value = -1
        for inner in node.get('inner', []):
            if inner['kind'] != 'EnumConstantDecl':
                continue
            explicit = constant(inner)
            value = int(explicit) if explicit is not None else value + 1
            found['enumerator ' + inner['name']] = ' '.join([str(value)] + attributes(node) + attributes(inner))

    if only:
        files(tree)
    for node in flatten(tree.get('inner', [])):
        if node.get('isImplicit') or only and only not in node['_file']:
            continue
        kind, name = node['kind'], node.get('name')
        if any(i['kind'] == 'OverloadableAttr' for i in node.get('inner', [])):
            name = '%s [%s]' % (name, node.get('mangledName'))  # one of several of its name
        if kind == 'FunctionDecl':
            body = any(i['kind'] == 'CompoundStmt' for i in node.get('inner', []))
            fact = '%s as %s %s' % (type_of(node), node.get('mangledName'), ' '.join(attributes(node)))
            if body:
                inlines['function ' + name] = type_of(node)
            else:
                found['function ' + name] = fact
        elif kind == 'VarDecl':
            found['variable ' + name] = '%s as %s %s' % (type_of(node), node.get('mangledName'), node.get('storageClass', ''))
        elif kind == 'TypedefDecl':
            found['typedef ' + name] = type_of(node)
        elif kind == 'RecordDecl' and node.get('completeDefinition') and name:
            found['%s %s' % (node.get('tagUsed'), name)] = record(node)
        elif kind == 'EnumDecl':
            enumeration(node)
            if name:
                found['enum ' + name] = tidy(node.get('fixedUnderlyingType', {}).get('qualType', ''))
        elif kind in ('ObjCInterfaceDecl', 'ObjCProtocolDecl', 'ObjCCategoryDecl'):
            label = '%s %s' % (kind[4:-4].lower(), name or node.get('interface', {}).get('name', ''))
            if kind == 'ObjCCategoryDecl':
                label = 'category %s(%s)' % (node.get('interface', {}).get('name'), name or '')
            members = []
            for inner in node.get('inner', []):
                if inner['kind'] == 'ObjCMethodDecl' and not inner.get('isImplicit'):
                    members.append('%s%s %s (%s) %s' % ('-' if inner.get('instance') else '+', inner['name'],
                                   tidy(inner.get('returnType', {}).get('qualType')),
                                   ', '.join(type_of(p) for p in inner.get('inner', []) if p['kind'] == 'ParmVarDecl'),
                                   ' '.join(attributes(inner))))
                elif inner['kind'] == 'ObjCPropertyDecl':
                    flags = sorted(k for k, v in inner.items() if v is True)
                    members.append('@property %s %s %s %s' % (inner['name'], type_of(inner), ' '.join(flags), ' '.join(attributes(inner))))
            head = [node.get('super', {}).get('name', '')] + sorted(p['name'] for p in node.get('protocols', []))
            if kind == 'ObjCInterfaceDecl' and not members and not ''.join(head):
                continue  # only named, by @class
            if label.endswith('()') and label in found:
                # Extensions of one class may be one or several.
                head = [''] + sorted(set(head[1:]) | set(found[label].split()))
            for member in members:
                found[label + ' ' + member.split(' (')[0].split(' ')[0] + member.split(' ')[1 if member.startswith('@') else 0][:0] + ' ' + member.split(' ')[0 if not member.startswith('@') else 1]] = member
            if node.get('inner') is not None or kind != 'ObjCInterfaceDecl' or 'super' in node:
                found[label] = ' '.join(head + attributes(node))
    return found, inlines


def flatten(nodes):
    """Top-level declarations, those inside extern "C" included."""
    for node in nodes:
        if node['kind'] == 'LinkageSpecDecl':
            yield from flatten(node.get('inner', []))
        else:
            yield node


def macros(sysroot, arch, mode, roots, only=None):
    done = clang(sysroot, arch, mode, ['-E', '-dD' if only else '-dM'], includes(roots, mode))
    objects, functions = {}, {}
    where = ''
    for line in done.stdout.split('\n'):
        marker = re.match(r'# \d+ "(.*?)"', line)
        if marker:
            where = marker.group(1)
        if line.startswith('#undef '):
            objects.pop(line.split()[1], None)
            functions.pop(line.split()[1], None)
        if only and only not in where:
            continue
        m = re.match(r'#define ([A-Za-z_$][A-Za-z0-9_$]*)(\(([^)]*)\))? ?(.*)$', line)
        if not m:
            continue
        if m.group(2) is not None:
            functions[m.group(1)] = [p.strip() for p in m.group(3).split(',') if p.strip()]
        else:
            text = ' '.join(m.group(4).split())
            # The sentence in an availability attribute is not compared: the
            # sysroot leaves it empty.
            objects[m.group(1)] = re.sub(r'((?:deprecated|unavailable|message|diagnose_if)[^"]*)"[^"]* [^"]*"', r'\1""', text, flags=re.I)
    return objects, functions


def evaluate(sysroot, arch, mode, roots, expressions):
    """The integer value of each expression that is a constant, by name."""
    names = sorted(expressions)
    live = list(names)
    for _ in range(60):
        head = includes(roots, mode)
        offset = head.count('\n')
        # In C++ a value the program computes as it starts is no constant.
        prefix = '__attribute__((require_constant_initialization)) ' if mode.endswith('xx') else ''
        source = head + ''.join(prefix + 'long long __value_%d = (long long)(%s);\n' % (names.index(n), expressions[n]) for n in live)
        done = clang(sysroot, arch, mode, ['-S', '-emit-llvm', '-o', '-'], source)
        if done.returncode == 0:
            values = {}
            for m in re.finditer(r'@__value_(\d+) = (?:[a-z_]+ )*global i64 (-?\d+)', done.stdout):
                values[names[int(m.group(1))]] = int(m.group(2))
            return values
        bad = set(int(m.group(1)) - offset - 1 for m in re.finditer(r'<stdin>:(\d+):\d+: error', done.stderr))
        bad = set(i for i in bad if 0 <= i < len(live))
        if not bad:
            break
        live = [n for i, n in enumerate(live) if i not in bad]
    sys.exit('the constants of %s %s cannot be evaluated against %s' % (arch, mode, sysroot))


def balanced(text):
    """Whether what a macro stands for closes all it opens: a compiler
    looks for the rest of anything else in the lines after it."""
    text = re.sub(r'"(\\.|[^"\\])*"|\'(\\.|[^\'\\])*\'', '', text)
    return all(text.count(a) == text.count(b) for a, b in ('()', '[]', '{}'))


def headers(ours, sdk, named):
    """The headers to read, and whether each is only for Objective-C: those
    named, or all that both the sysroot and the SDK have."""
    found = []
    include = os.path.join('usr', 'include')
    frameworks = os.path.join('System', 'Library', 'Frameworks')
    for at, _, files_here in os.walk(os.path.join(ours, include), followlinks=True):
        for name in files_here:
            path = os.path.relpath(os.path.join(at, name), os.path.join(ours, include))
            if name.endswith('.h') and not path.startswith(('_', 'c++', 'SwiftShims')) and '/_' not in path \
                    and os.path.exists(os.path.join(sdk, include, path)):
                found.append((path, path.startswith('objc/')))
    if os.path.isdir(os.path.join(ours, frameworks)):
        for bundle in os.listdir(os.path.join(ours, frameworks)):
            name = bundle.split('.')[0]
            if name in ('CoreFoundation', 'Foundation'):
                found.append(('%s/%s.h' % (name, name), name == 'Foundation'))
    if named:
        known = dict(found)
        return [(name, known.get(name, name.startswith(('Foundation/', 'objc/')))) for name in named.split()]
    return sorted(found)


def main():
    arguments = sys.argv[1:]
    options = {'--headers': None, '--only': None, '--report': None, '--arch': None, '--mode': None}
    for option in list(options):
        if option in arguments:
            at = arguments.index(option)
            options[option] = arguments[at + 1]
            del arguments[at:at + 2]
    if len(arguments) != 1:
        sys.exit(__doc__)
    ours = os.path.realpath(arguments[0])
    global CXX
    CXX = os.path.join(ours, 'usr/include/c++/v1')
    if not os.path.exists(CXX) and not (options['--mode'] or 'cxx').endswith('xx'):
        CXX = None
    elif not os.path.exists(CXX):
        sys.exit("the sysroot has no libc++ headers to compile C++ with (Scripts/darwin-sysroot.sh fetches them)")
    sdk = subprocess.check_output(['xcrun', '--sdk', 'macosx', '--show-sdk-path'], text=True).strip()
    roots = headers(ours, sdk, options['--headers'])
    out, failed = [], False
    for arch in [options['--arch']] if options['--arch'] else ['arm64', 'x86_64']:
        for mode in [options['--mode']] if options['--mode'] else ['c', 'cxx', 'objc', 'arc', 'objcxx', 'arcxx', 'swift']:
            title = '%s %s' % (arch, mode)
            source = includes(roots, mode)
            theirs_run = clang(sdk, arch, mode, ['-fsyntax-only', '-Xclang', '-ast-dump=json'], source)
            ours_run = clang(ours, arch, mode, ['-fsyntax-only', '-Xclang', '-ast-dump=json'], source)
            errors = [l for l in ours_run.stderr.split('\n') if ': error:' in l or ': fatal error:' in l]
            out.append('== %s: %d errors compiling the sysroot\'s headers' % (title, len(errors)))
            out.extend('  ' + e.replace(ours + '/', '') for e in errors[:400])
            failed |= bool(errors)
            # Without this, what the SDK's headers declare after an error
            # would only count as not compared.
            broken = [l for l in theirs_run.stderr.split('\n') if ': error:' in l or ': fatal error:' in l]
            if broken:
                out.append("== %s: %d errors compiling the SDK's headers, so the comparison is not whole" % (title, len(broken)))
                failed = True
            theirs, their_inlines = facts(json.loads(theirs_run.stdout), options['--only'])
            mine, my_inlines = facts(json.loads(ours_run.stdout), options['--only']) if ours_run.stdout.strip() else ({}, {})
            missing = sorted(k for k in theirs if k not in mine and k not in my_inlines)
            alike = {k for k in theirs if k in mine and same(theirs[k], mine[k], mode == 'swift' and ' NSObject' in k)}
            differing = sorted(k for k in theirs if k in mine and k not in alike)
            extra = sorted(k for k in mine if k not in theirs and k not in their_inlines and ' _sysroot_' not in k)
            out.append('== %s: declarations: %d the same, %d not declared here, %d differing, %d extra'
                       % (title, len(alike), len(missing), len(differing), len(extra)))
            for k in differing:
                out.append('  differing ' + k)
                out.append('      SDK:     ' + theirs[k][:400])
                out.append('      sysroot: ' + mine[k][:400])
            out.extend('  extra     ' + k for k in extra)
            failed |= bool(differing or extra)
            absent = sorted(k for k in their_inlines if k not in my_inlines and k not in mine)
            wrong = sorted(k for k in their_inlines if k in my_inlines and their_inlines[k] != my_inlines[k])
            out.append('== %s: functions defined in headers: %d written, %d not written, %d with another type'
                       % (title, sum(1 for k in their_inlines if k in my_inlines), len(absent), len(wrong)))
            for k in wrong:
                out.append('  other type  %s\n      SDK:     %s\n      sysroot: %s' % (k, their_inlines[k], my_inlines[k]))
            failed |= bool(wrong)

            their_objects, their_functions = macros(sdk, arch, mode, roots, options['--only'])
            my_objects, my_functions = macros(ours, arch, mode, roots, options['--only'])
            hidden = re.compile(r'^_SYSROOT_')
            gone = sorted(k for k in their_objects if k not in my_objects and k not in my_functions)
            # A missing name of a version is 0 in a comparison, without a word.
            # Versions after the one the sysroot is of are not expected.
            newest = int(re.search(r'__MAC_OS_X_VERSION_MAX_ALLOWED (\d+)', '\n'.join('%s %s' % i for i in my_objects.items()) + '\n__MAC_OS_X_VERSION_MAX_ALLOWED 0').group(1)) // 10000
            versions = [k for k in gone for m in [re.match(r'_*(MAC|IPHONE|TVOS|WATCHOS|VISIONOS)_[A-Z_]*(\d+)', k)]
                        if m and int(m.group(2)) <= newest]
            changed = sorted(k for k in their_objects if k in my_objects and their_objects[k] != my_objects[k])
            arity = sorted(k for k in their_functions if k in my_functions
                           and len(their_functions[k]) != len(my_functions[k])
                           and '...' not in their_functions[k] + my_functions[k])
            expressions = {}
            for name, parameters in their_functions.items():
                if name not in my_functions or '...' in parameters:
                    continue
                count = len(parameters)
                for shift in range(len(SAMPLES)):
                    values = [SAMPLES[(shift + 3 * i) % len(SAMPLES)] for i in range(count)]
                    expressions['%s(%s)' % (name, ', '.join(str(v) for v in values))] = \
                        '%s(%s)' % (name, ', '.join(str(v) for v in values))
            for fact in theirs:
                kind, _, name = fact.partition(' ')
                if kind in ('struct', 'union') and fact in mine:
                    for measure in ('sizeof', '__alignof__'):
                        expressions['%s(%s)' % (measure, fact)] = '%s(%s)' % (measure, fact)
                elif kind == 'typedef' and fact in mine and ('struct' in theirs[fact] or 'union' in theirs[fact]):
                    expressions['sizeof(%s)' % name] = 'sizeof(%s)' % name
            for name, text in their_objects.items():
                if name in my_objects and text and balanced(text):
                    expressions[name] = name
            their_values = evaluate(sdk, arch, mode, roots, expressions)
            my_values = evaluate(ours, arch, mode, roots, {k: expressions[k] for k in their_values})
            # What the sysroot leaves incomplete has no size, and the version it
            # is of is its own.
            off = sorted(k for k in their_values if my_values.get(k) != their_values[k]
                         and not (k.startswith('sizeof') and k not in my_values) and not k.endswith('VERSION_MAX_ALLOWED'))
            unvalued = sorted(k for k in changed if k not in their_values)
            out.append('== %s: macros: %d with a value and %d with parameters not defined here, %d with other '
                       'parameters; %d constant results compared, %d differing; %d spelled otherwise and no constant'
                       % (title, len(gone), sum(1 for k in their_functions if k not in my_functions and k not in my_objects),
                          len(arity), len(their_values), len(off), len(unvalued)))
            out.extend('  spelled otherwise ' + k for k in unvalued)
            out.extend('  no version  ' + k for k in versions)
            out.extend('  parameters  %s: SDK %d, sysroot %d' % (k, len(their_functions[k]), len(my_functions[k])) for k in arity)
            for k in off:
                out.append('  differing   %s: SDK %s, sysroot %s' % (k, their_values[k], my_values.get(k, 'no constant')))
            if expressions and not their_values:
                out.append('== %s: none of %d constants could be compared' % (title, len(expressions)))
                failed = True
            failed |= bool(arity or off or versions)
            surplus = sorted(k for k in list(my_objects) + list(my_functions)
                             if k not in their_objects and k not in their_functions and not hidden.match(k))
            out.append('== %s: macros only the sysroot defines: %d' % (title, len(surplus)))
            out.extend('  extra     ' + k for k in surplus)
    text = '\n'.join(out) + '\n'
    if options['--report']:
        with open(options['--report'], 'w') as f:
            f.write(text)
        print('\n'.join(l for l in out if l.startswith('==')))
    else:
        sys.stdout.write(text)
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
