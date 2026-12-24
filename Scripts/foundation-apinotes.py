#!/usr/bin/env python3
"""Generate clang API notes that give PureDarwin's Foundation headers the
Swift names the macOS SDK's Foundation carries.

Swift sees Foundation's Objective-C declarations by the names two things
give them: attributes in the SDK's headers (swift_name, swift_private,
Swift unavailability, swift_newtype) and the SDK's Foundation.apinotes, which
renames most of the framework (NSBundle to Bundle, NSComparisonResult to
ComparisonResult, nested option sets, bridged value types). PureDarwin's
headers have few of the first and none of the second.

Both are read here as data, for names only. The SDK's clang prints the AST
of the SDK's headers, from which we take each declaration's Swift-facing
attributes; no bodies, macros or comments are read. The SDK's API notes are
read entry by entry, keeping only the keys that say how Swift names or
imports a declaration (KEEP_KEYS). The SDK's clang then prints the AST of
PureDarwin's headers, with the sysroot's own additions
(Scripts/sysroot/_Foundation_sysroot_additions.h), and an entry is written
to Scripts/sysroot/Foundation.apinotes only for what those declare:
classes, protocols, tags, typedefs, enumerators, globals, functions, and
the methods and properties of each class (its categories included) and
protocol. Where the SDK's API notes and its header attributes both name a
declaration, the API notes win, as they do in clang.

Swift also sees nullability and lightweight generics, which PureDarwin's
headers often leave out (NSString * where the SDK has NSString * _Nullable,
NSArray * for NSArray<NSString *> *). Where a declaration PureDarwin has is
typed as the SDK's but for those, the entry gives it the SDK's type
(Type, ResultType, Parameters), which changes nothing in C.

What the SDK names for Swift and PureDarwin lacks goes to a report.

PUREDARWIN_FOUNDATION_HEADERS is PureDarwin's headers as its Foundation
package installs them (usr/include/Foundation); they are patched here, in a
copy, as the sysroot patches them. Before writing, the module is built from
them with the notes, and a type clang cannot apply where its declaration is
(a class it does not know there yet) is left out.

usage: foundation-apinotes.py PUREDARWIN_FOUNDATION_HEADERS ADDITIONS_HEADER REPORT
"""
import importlib.util, os, re, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'sysroot', 'Foundation.apinotes')
SDK = subprocess.check_output(['xcrun', '--sdk', 'macosx', '--show-sdk-path'], text=True).strip()
SDK_HEADERS = os.path.join(SDK, 'System/Library/Frameworks/Foundation.framework/Headers')
MESSAGE = 'Not available in Swift.'


def message(sdk_message):
    """Our own text for a declaration Swift cannot use: the SDK's message is
    read only for the Swift name it points to, if any, never copied."""
    names = re.findall(r"'([^']+)'", sdk_message or '')
    return "Not available in Swift; use '%s'." % names[0] if names else MESSAGE

# The API notes keys that name a declaration for Swift or say how Swift
# imports it. Types, nullability and parameter notes are not read from
# them: where the notes give a type, it comes from the SDK's headers
# (add_type_notes).
KEEP_KEYS = ('SwiftName', 'SwiftPrivate', 'Availability', 'AvailabilityMsg', 'SwiftBridge',
             'SwiftImportAsNonGeneric', 'SwiftWrapper')
SECTIONS = ('Classes', 'Protocols', 'Tags', 'Typedefs', 'Enumerators', 'Globals', 'Functions')

# AST node kind -> API notes section, for top-level declarations.
TOP = {
    'FunctionDecl': 'Functions', 'TypedefDecl': 'Typedefs', 'EnumDecl': 'Tags',
    'RecordDecl': 'Tags', 'EnumConstantDecl': 'Enumerators', 'VarDecl': 'Globals',
    'ObjCInterfaceDecl': 'Classes', 'ObjCProtocolDecl': 'Protocols',
}
NOT_NAMES = {'referenced', 'used', 'implicit', 'invalid', 'struct', 'union', 'enum',
             'class', 'definition', 'extern', 'static', 'inline', 'imported', 'hidden'}
LOCATION = re.compile(r'(<scratch space>|<built-in>|/[^\s:<>,]+):\d+:\d+')
# Positions as the AST prints them, each relative to the one before.
POSITIONS = re.compile(r'(/[^\s:<>,]+|<scratch space>|<built-in>):(\d+):\d+|line:(\d+):\d+|col:\d+')
# What is left of a position once LOCATION is gone: col:N, line:N:N.
POSITION = re.compile(r'\b(?:col|line):\d+(?::\d+)?')
# A node line; 'super', 'getter' and 'setter' lead the lines naming a
# class's superclass and a property's accessors.
NODE = re.compile(r'^([ |`-]*)(?:(super|getter|setter) )?(\w+) 0x[0-9a-f]+ ?(.*)$')


# ---------------------------------------------------------------- the AST

def ast_dump(framework_dir=None, extra=''):
    """Run the SDK's clang over <Foundation/Foundation.h> (plus `extra`) and
    return the text AST. framework_dir, if given, is searched first."""
    flags = ['xcrun', '--sdk', 'macosx', 'clang', '-x', 'objective-c', '-fsyntax-only',
             '-fno-modules', '-fno-color-diagnostics', '-target', 'arm64-apple-macos26.0',
             '-isysroot', SDK, '-D__swift__=1', '-Wno-everything']
    if framework_dir:
        flags += ['-F', framework_dir]
    flags += ['-Xclang', '-ast-dump', '-']
    source = '#import <Foundation/Foundation.h>\n' + extra
    run = subprocess.run(flags, input=source, text=True, capture_output=True)
    if run.returncode != 0:
        raise RuntimeError(run.stderr[-3000:])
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


# The key under which parse() keeps the names of every type it saw:
# {'types', 'classes', 'protocols', 'generic' (parameterized classes)}.
TYPE_NAMES = ('', '')


def quoted(tail):
    """The quoted types of an AST line ('sugared':'canonical'), or ['']."""
    return re.findall(r"'((?:[^']|'')*)'", tail) or ['']


# Words in a type that are not names of types.
TYPE_WORDS = {'const', 'volatile', 'restrict', 'struct', 'union', 'enum', 'unsigned', 'signed',
              'char', 'short', 'int', 'long', 'float', 'double', 'void', 'id', 'SEL', 'Class',
              'BOOL', 'instancetype', '_Nonnull', '_Nullable', '_Null_unspecified',
              '_Nullable_result', '__kindof', '__strong', '__weak', '__unsafe_unretained',
              '__autoreleasing', 'bool', '_Bool', 'va_list', '__builtin_va_list'}
MACRO_WORD = re.compile(r'\b(?:API|NS|CF|__API|OS)_[A-Z_]+\b\s*')


def clean_type(t):
    """A type as the SDK spells it, without the macros clang prints in attributed types."""
    return re.sub(r'\s+', ' ', MACRO_WORD.sub('', t)).strip()


def bare_type(t):
    """A type without nullability, lightweight generics or __kindof: its C type."""
    t = clean_type(t)
    t = re.sub(r'\b(_Nonnull|_Nullable_result|_Nullable|_Null_unspecified|__kindof)\b', '', t)
    while re.search(r'<[^<>]*>', t):
        t = re.sub(r'<[^<>]*>', '', t)
    return re.sub(r'\s+', '', t)


def fit_generics(t, known):
    """Drop the type arguments of classes PureDarwin does not parameterize,
    keeping protocol qualifiers (id<NSObject>), which apply to any class."""
    def group(m):
        args = [a.strip() for a in m.group(2).split(',')]
        if all(a in known['protocols'] for a in args) or m.group(1) in known['generic']:
            return m.group(1) + '\x01' + m.group(2) + '\x02'  # kept: hidden from the next pass
        return m.group(1)
    previous = None
    while previous != t:
        previous, t = t, re.sub(r'(\w+)\s*<([^<>]*)>', group, t)
    return t.replace('\x01', '<').replace('\x02', '>')


def sdk_type_for(sdk_t, pd_t, known):
    """The SDK's type, if it is PureDarwin's with nullability or generics
    added (generics only on classes PureDarwin parameterizes) and names only
    types PureDarwin declares; else None. An object pointer passed by
    reference is left as it is: API notes cannot spell its ownership."""
    if not sdk_t or not pd_t:
        return None
    t = fit_generics(clean_type(sdk_t), known)
    if t == clean_type(pd_t) or bare_type(t) != bare_type(pd_t):
        return None
    words = re.findall(r'[A-Za-z_]\w*', t)
    if any(w not in known['types'] and w not in TYPE_WORDS for w in words):
        return None
    if re.match(r'^(id|\w+(?:\s*<[^<>]*>)? \*)(?: _Nullable| _Nonnull)? \*', t):
        return None
    return t


TOP_NULLABILITY = re.compile(r'(?:\(\^ ?(_Nonnull|_Nullable)\))|(?: (_Nonnull|_Nullable))$')


def nullability_of(sdk_t, pd_t, known):
    """'N' or 'O', where the SDK's type is PureDarwin's with only a top-level
    nullability added; else None. API notes say that without a type."""
    def top(t):
        t = clean_type(t)
        m = TOP_NULLABILITY.search(t)
        if not m:
            return t, None
        stripped = t[:m.start()] + ('(^)' if m.group(1) else '') + t[m.end():]
        return stripped.replace('( ^)', '(^)'), m.group(1) or m.group(2)
    def same(a, b):
        # An initializer the SDK types id and PureDarwin instancetype (or the
        # reverse) returns the same object: its nullability still applies.
        def plain(t):
            return re.sub(r'\binstancetype\b', 'id', t).replace(' ', '')
        return plain(a) == plain(b)
    s_rest, s_null = top(fit_generics(clean_type(sdk_t), known))
    p_rest, p_null = top(pd_t)
    if s_null and s_null != p_null and same(s_rest, p_rest):
        return 'N' if s_null == '_Nonnull' else 'O'
    return None


def new_info(kind, path, line=0):
    return {'kind': kind, 'header': path or '', 'line': line, 'attrs': {}}


def parse(text, wanted):
    """Collect the declarations of files `wanted(path)` accepts.

    Returns {(section, name): info}; a class's or protocol's info has
    'methods' {(selector, 'Instance'|'Class'): info} and 'properties'
    {(name, 'Instance'|'Class'): info}. Each info's 'attrs' holds the Swift
    attributes found: SwiftName, SwiftPrivate, Availability (nonswift),
    SwiftWrapper."""
    decls, stack, current_file, current_line = {}, [], None, 0
    names = decls.setdefault(TYPE_NAMES, {'types': set(), 'classes': set(), 'protocols': set(),
                                          'generic': set()})
    for line in text.splitlines():
        m = NODE.match(line)
        if not m:
            continue
        depth, lead, kind, rest = len(m.group(1)) // 2, m.group(2), m.group(3), m.group(4)
        for p in ('prev ', 'parent '):
            rest = re.sub(p + r'0x[0-9a-f]+ ', '', rest)
        rng, tail = split_range(rest)
        decl_file = decl_line = None
        for text, at_decl in ((rng, False), (tail, True)):
            for p in POSITIONS.finditer(text):
                if p.group(1):
                    current_file, current_line = p.group(1), int(p.group(2))
                elif p.group(3):
                    current_line = int(p.group(3))
                if at_decl and decl_line is None and p.start() == 0:
                    decl_file, decl_line = current_file, current_line
        if decl_file is None or not decl_file.startswith('/'):
            decl_file, decl_line = current_file if decl_file is None else decl_file, decl_line or current_line
        while stack and stack[-1][0] >= depth:
            stack.pop()
        parent = stack[-1][1] if stack else {}
        node = {}
        if lead:
            if lead in ('getter', 'setter') and parent.get('property'):
                parent['property'][lead] = re.findall(r"'([^']+)'", tail)[-1]
            stack.append((depth, node))
            continue
        plain = POSITION.sub(' ', LOCATION.sub('', tail))
        implicit = ' implicit ' in ' ' + rest + ' '

        if kind in ('TypedefDecl', 'ObjCInterfaceDecl', 'ObjCProtocolDecl', 'EnumDecl', 'RecordDecl',
                    'ObjCTypeParamDecl'):
            names['types'].add(decl_name(plain))
        if depth == 1 and kind == 'ObjCInterfaceDecl':
            names['classes'].add(decl_name(plain))
        elif depth == 1 and kind == 'ObjCProtocolDecl':
            names['protocols'].add(decl_name(plain))
        elif kind == 'ObjCTypeParamDecl' and depth == 2 and parent.get('class'):
            names['generic'].add(parent['class'])
        if depth == 1 and kind in TOP:
            name = decl_name(plain)
            if name and wanted(decl_file) and not implicit:
                info = decls.setdefault((TOP[kind], name), new_info(kind, decl_file, decl_line))
                if kind == 'VarDecl':
                    info.setdefault('type', quoted(tail)[0])
                if kind in ('ObjCInterfaceDecl', 'ObjCProtocolDecl'):
                    info.setdefault('methods', {})
                    info.setdefault('properties', {})
                node = {'info': info, 'container': info}
            elif kind == 'EnumDecl' and wanted(decl_file):
                node = {'enum': True}  # an anonymous enum: its constants count
        elif depth == 1 and kind == 'ObjCCategoryDecl':
            node = {'category': True, 'file': decl_file}
        elif kind == 'ObjCInterface' and parent.get('category') and 'container' not in parent:
            # The category's class: its members are the class's.
            cls = re.findall(r"'([^']+)'", tail)
            if cls and wanted(parent['file']):
                info = decls.setdefault(('Classes', cls[-1]), new_info('ObjCInterfaceDecl', None))
                info.setdefault('methods', {})
                info.setdefault('properties', {})
                parent['container'] = info
        elif kind == 'EnumConstantDecl' and (parent.get('info') or parent.get('enum')):
            name = decl_name(plain)
            if name:
                info = decls.setdefault(('Enumerators', name), new_info(kind, decl_file))
                node = {'info': info}
        elif kind in ('ObjCMethodDecl', 'ObjCPropertyDecl') and parent.get('container') and not implicit:
            if kind == 'ObjCMethodDecl':
                mm = re.search(r'(?:^|\s)([-+]) (\S+)', plain)
                if mm:
                    key = (mm.group(2), 'Class' if mm.group(1) == '+' else 'Instance')
                    info = parent['container']['methods'].setdefault(key, new_info(kind, decl_file, decl_line))
                    info.setdefault('ret', quoted(tail)[0])
                    info.setdefault('params', [])
                    node = {'info': info, 'method': info, 'fresh': not info['params']}
            else:
                name = decl_name(plain)
                if name:
                    flags = tail.split("'")[-1].split()
                    key = (name, 'Class' if 'class' in flags else 'Instance')
                    info = parent['container']['properties'].setdefault(key, new_info(kind, decl_file, decl_line))
                    info['readonly'] = 'readonly' in flags
                    info.setdefault('type', quoted(tail)[0])
                    info.setdefault('getter', name)
                    info.setdefault('setter', 'set%s%s:' % (name[:1].upper(), name[1:]))
                    node = {'info': info, 'property': info}
        elif kind == 'ParmVarDecl' and parent.get('fresh') and depth == stack[-1][0] + 1:
            parent['method']['params'].append(quoted(tail)[0])
            parent['method'].setdefault('lines', []).append(decl_line)
        elif kind.endswith('Attr') and parent.get('info') and depth == stack[-1][0] + 1:
            attrs = parent['info']['attrs']
            if kind == 'SwiftNameAttr':
                attrs['SwiftName'] = re.findall(r'"([^"]*)"', tail)[-1]
            elif kind == 'SwiftPrivateAttr':
                attrs['SwiftPrivate'] = 'true'
            elif kind == 'AvailabilityAttr' and re.search(r'> swift .* Unavailable', rest):
                attrs['Availability'] = 'nonswift'
                msg = re.findall(r'"([^"]*)"', tail)
                attrs['AvailabilityMsg'] = message(msg[-1] if msg else '')
            elif kind == 'SwiftNewTypeAttr':
                attrs['SwiftWrapper'] = 'enum' if re.search(r'\benum\b|NS_STRING_ENUM|NS_TYPED_ENUM', tail) \
                    and 'Extensible' not in tail and 'EXTENSIBLE' not in tail else 'struct'
        if depth == 1 and kind == 'ObjCInterfaceDecl':
            node['class'] = decl_name(plain)
        stack.append((depth, node))
    return decls


# ------------------------------------------------------- the SDK's API notes

def parse_yaml(text):
    """A reader for the block YAML API notes are written in: mappings,
    sequences (indented or not under their key) and plain or quoted scalars."""
    lines = []
    for raw in text.splitlines():
        stripped = raw.split(' #', 1)[0].rstrip() if not raw.lstrip().startswith('#') else ''
        if stripped.strip() in ('', '---', '...'):
            continue
        lines.append((len(stripped) - len(stripped.lstrip()), stripped.strip()))
    pos = 0

    def scalar(s):
        s = s.strip()
        if len(s) >= 2 and s[0] == s[-1] and s[0] in '\'"':
            return s[1:-1].replace("''", "'") if s[0] == "'" else s[1:-1]
        return s

    def block(indent):
        nonlocal pos
        if pos >= len(lines):
            return None
        ind, text = lines[pos]
        if text.startswith('- ') or text == '-':
            items = []
            while pos < len(lines) and lines[pos][0] == ind and lines[pos][1].startswith('-'):
                body = lines[pos][1][1:].lstrip()
                # The item's mapping continues at the column after '- '.
                col = ind + (len(lines[pos][1]) - len(body))
                lines[pos] = (col, body)
                items.append(mapping(col) if ':' in body else scalar(body) if body else None)
                if not ':' in body:
                    pos += 1
            return items
        return mapping(ind)

    def mapping(ind):
        nonlocal pos
        result = {}
        while pos < len(lines) and lines[pos][0] == ind and not lines[pos][1].startswith('- '):
            key, _, value = lines[pos][1].partition(':')
            pos += 1
            if value.strip():
                result[key.strip()] = scalar(value)
            elif pos < len(lines) and (lines[pos][0] > ind or
                                       (lines[pos][0] == ind and lines[pos][1].startswith('-'))):
                result[key.strip()] = block(lines[pos][0])
            else:
                result[key.strip()] = None
        return result

    return block(lines[0][0]) if lines else {}


def note_of(entry):
    """The kept keys of an API notes entry, in KEEP_KEYS order; a message
    for Swift unavailability is ours (message())."""
    note = {k: entry[k] for k in KEEP_KEYS if k in entry and entry[k] is not None}
    if 'AvailabilityMsg' in note:
        note['AvailabilityMsg'] = message(note['AvailabilityMsg'])
    return note


def read_sdk_notes(path):
    """{version or None: {(section, name): {'note':..., 'methods':..., 'properties':...}}}"""
    data = parse_yaml(open(path).read())

    def sections(tree):
        out = {}
        for section in SECTIONS:
            for entry in tree.get(section) or []:
                item = {'note': note_of(entry), 'methods': {}, 'properties': {}}
                for m in entry.get('Methods') or []:
                    item['methods'][(m['Selector'], m.get('MethodKind', 'Instance'))] = note_of(m)
                for p in entry.get('Properties') or []:
                    kinds = [p['PropertyKind']] if p.get('PropertyKind') else ['Instance', 'Class']
                    for kind in kinds:
                        item['properties'][(p['Name'], kind)] = dict(note_of(p), _kind=p.get('PropertyKind'))
                out[(section, entry['Name'])] = item
        return out

    versions = {None: sections(data)}
    for v in data.get('SwiftVersions') or []:
        versions[v['Version']] = sections(v)
    return versions


# ----------------------------------------------------------------- merging

def merged_sdk(ast, notes):
    """The SDK's Swift-facing names: header attributes, overridden key by key by API notes."""
    result = {}
    for key, info in ast.items():
        item = {'note': dict(info['attrs']), 'methods': {}, 'properties': {}, 'header': info['header']}
        for mk, mi in info.get('methods', {}).items():
            if mi['attrs']:
                item['methods'][mk] = dict(mi['attrs'])
        for pk, pi in info.get('properties', {}).items():
            if pi['attrs']:
                item['properties'][pk] = dict(pi['attrs'])
        result[key] = item
    for key, item in notes.items():
        mine = result.setdefault(key, {'note': {}, 'methods': {}, 'properties': {}, 'header': 'Foundation.apinotes'})
        mine['note'].update(item['note'])
        for mk, mv in item['methods'].items():
            mine['methods'].setdefault(mk, {}).update(mv)
        for pk, pv in item['properties'].items():
            mine['properties'].setdefault(pk, {}).update(pv)
    return result


def restrict(sdk, theirs, missing, label):
    """The parts of `sdk` PureDarwin declares; what it lacks is added to `missing`."""
    kept = {}
    for key, item in sorted(sdk.items()):
        named = bool(item['note']) or item['methods'] or item['properties']
        if not named:
            continue
        if key not in theirs:
            if item['note']:
                missing.append((label, key[0], key[1], '', item['note']))
            continue
        pd = theirs[key]
        out = {'note': item['note'], 'methods': {}, 'properties': {}}
        for mk, mv in item['methods'].items():
            if mk in pd.get('methods', {}):
                out['methods'][mk] = mv
            elif mv:
                missing.append((label, key[0], key[1], '%s %s' % ('+' if mk[1] == 'Class' else '-', mk[0]), mv))
        for pk, pv in item['properties'].items():
            if pk in pd.get('properties', {}):
                out['properties'][pk] = pv
            elif pv and (pv.get('_kind') or (pk[1] == 'Instance' and
                                             (pk[0], 'Class') not in pd.get('properties', {}))):
                missing.append((label, key[0], key[1], 'property %s%s' % (pk[0], ' (class)' if pk[1] == 'Class' else ''), pv))
        if out['note'] or out['methods'] or out['properties']:
            kept[key] = out
    return kept


def drop_orphans(kept, sdk, theirs, missing, label):
    """Remove the Swift names that nest a declaration in a type PureDarwin
    does not declare (NSPointerFunctions.Options without NSPointerFunctions):
    Swift would have no such type to nest it in. Each goes to `missing`."""
    objc = {}
    for (section, name), item in sdk.items():
        if section in ('Classes', 'Protocols', 'Tags', 'Typedefs') and item['note'].get('SwiftName'):
            objc.setdefault(item['note']['SwiftName'], name)
    declared = {name for (section, name) in theirs}
    for key, item in kept.items():
        swift = item['note'].get('SwiftName', '')
        if key[0] == 'Enumerators' or '.' not in swift:
            continue
        context = swift.rsplit('.', 1)[0]
        if objc.get(context, context) not in declared:
            missing.append((label, key[0], key[1], '', {'SwiftName': swift}))
            del item['note']['SwiftName']


def hide_accessors(theirs, additions, kept):
    """Where the additions declare as a property what PureDarwin's headers
    declare as accessor methods, Swift would see both, and take the method.
    Each such method is made Swift-private (renamed with a leading __), so
    that the property's name is the property's."""
    hidden = []
    for key, info in theirs.items():
        for (name, kind), prop in info.get('properties', {}).items():
            if os.path.basename(prop['header']) != additions:
                continue
            accessors = [prop['getter']] + ([] if prop['readonly'] else [prop['setter']])
            for selector in accessors:
                method = info['methods'].get((selector, kind))
                if method is None or os.path.basename(method['header']) == additions:
                    continue
                item = kept.setdefault(key, {'note': {}, 'methods': {}, 'properties': {}})
                item['methods'].setdefault((selector, kind), {})['SwiftPrivate'] = 'true'
                hidden.append('%s %s%s' % (key[1], '+' if kind == 'Class' else '-', selector))
    return hidden


def add_type_notes(sdk_ast, theirs, known, kept, placed):
    """Give the declarations PureDarwin has the SDK's types, where those add
    only nullability and generics (sdk_type_for); returns how many. Each
    note with a type goes to `placed` with its declaration's header and line."""
    count = 0

    def place(decl, note):
        if any(k in note for k in ('Type', 'ResultType')) or any(p[2] for p in note.get('Parameters', [])):
            for line in {decl['line']} | set(decl.get('lines', [])):
                placed.append((os.path.basename(decl['header']), line, note))

    def item(key):
        return kept.setdefault(key, {'note': {}, 'methods': {}, 'properties': {}})
    for key, pd in theirs.items():
        sdk = sdk_ast.get(key)
        if sdk is None:
            continue
        if key[0] == 'Globals':
            n = nullability_of(sdk.get('type', ''), pd.get('type', ''), known)
            t = None if n else sdk_type_for(sdk.get('type'), pd.get('type'), known)
            if n or t:
                item(key)['note'].update({'Nullability': n} if n else {'Type': t})
                place(pd, item(key)['note'])
                count += 1
        for mk, pm in pd.get('methods', {}).items():
            sm = sdk.get('methods', {}).get(mk)
            if not sm or len(sm['params']) != len(pm['params']):
                continue
            note = {}
            n = nullability_of(sm['ret'], pm['ret'], known)
            ret = None if n else sdk_type_for(sm['ret'], pm['ret'], known)
            if n:
                note['NullabilityOfRet'] = n
            elif ret and 'instancetype' not in ret:
                note['ResultType'] = ret
            params = []
            for i, (st, pt) in enumerate(zip(sm['params'], pm['params'])):
                n = nullability_of(st, pt, known)
                t = None if n else sdk_type_for(st, pt, known)
                if n or t:
                    params.append((i, n, t))
            if params:
                note['Parameters'] = params
            if note:
                item(key)['methods'].setdefault(mk, {}).update(note)
                place(pm, item(key)['methods'][mk])
                count += 1
        for pk, pp in pd.get('properties', {}).items():
            sp = sdk.get('properties', {}).get(pk)
            if not sp:
                continue
            n = nullability_of(sp.get('type', ''), pp.get('type', ''), known)
            t = None if n else sdk_type_for(sp.get('type'), pp.get('type'), known)
            if n or t:
                item(key)['properties'].setdefault(pk, {}).update({'Nullability': n} if n else {'Type': t})
                place(pp, item(key)['properties'][pk])
                count += 1
    return count


# ----------------------------------------------------------------- writing

def quote(value):
    return "'%s'" % str(value).replace("'", "''")


def entry_lines(key_name, name, note, indent):
    pad = ' ' * indent
    lines = ['%s- %s: %s' % (pad, key_name, quote(name))]
    for k in ('Type', 'ResultType'):
        if k in note:
            lines.append('%s  %s: %s' % (pad, k, quote(note[k])))
    for k in ('Nullability', 'NullabilityOfRet'):
        if k in note:
            lines.append('%s  %s: %s' % (pad, k, note[k]))
    if note.get('Parameters'):
        lines.append('%s  Parameters:' % pad)
        for position, n, t in note['Parameters']:
            lines.append('%s  - Position: %d' % (pad, position))
            lines.append('%s    %s' % (pad, 'Nullability: ' + n if n else 'Type: ' + quote(t)))
    for k in KEEP_KEYS:
        if k in note:
            v = note[k]
            if k in ('SwiftPrivate', 'SwiftImportAsNonGeneric'):
                v = 'true' if str(v).lower() == 'true' else 'false'
            elif k not in ('Availability', 'SwiftWrapper'):
                v = quote(v)
            lines.append('%s  %s: %s' % (pad, k, v))
    return lines


def write_sections(out, tree, indent):
    pad = ' ' * indent
    for section in SECTIONS:
        names = sorted(k for k in tree if k[0] == section)
        if not names:
            continue
        out.append(pad + section + ':')
        for key in names:
            item = tree[key]
            out += entry_lines('Name', key[1], item['note'], indent)
            if item['methods']:
                out.append(pad + '  Methods:')
                for (sel, kind), note in sorted(item['methods'].items()):
                    out += entry_lines('Selector', sel, note, indent + 2)
                    out.append(pad + '    MethodKind: ' + kind)
            if item['properties']:
                props = {}
                for (name, kind), note in item['properties'].items():
                    # One entry for a note that applies to both kinds alike.
                    props.setdefault((name, note.get('_kind') or ''), (kind, note))
                out.append(pad + '  Properties:')
                for (name, given), (kind, note) in sorted(props.items()):
                    out += entry_lines('Name', name, note, indent + 2)
                    if given:
                        out.append(pad + '    PropertyKind: ' + given)
                    else:
                        out.append(pad + '    PropertyKind: ' + kind)


def write_notes(current, versions):
    out = ["# Swift names for the sysroot's Foundation module, matching the macOS",
           '# SDK. Generated by Scripts/foundation-apinotes.py; do not edit.',
           '---', 'Name: Foundation']
    write_sections(out, current, 0)
    if any(versions.values()):
        out.append('SwiftVersions:')
        for version in sorted(versions, key=lambda v: [int(x) for x in str(v).split('.')], reverse=True):
            if versions[version]:
                out.append('- Version: %s' % version)
                write_sections(out, versions[version], 2)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w') as f:
        f.write('\n'.join(out) + '\n')
    counts = {s: sum(1 for k in current if k[0] == s) for s in SECTIONS}
    counts['Methods'] = sum(len(v['methods']) for v in current.values())
    counts['Properties'] = sum(len(v['properties']) for v in current.values())
    return counts


# -------------------------------------------------------------------- main

def copy_headers(headers, target):
    """PureDarwin's headers as the sysroot installs them: copied, then
    patched by Scripts/foundation-headers.py."""
    shutil.copytree(headers, target)
    for name in ('Foundation.apinotes', 'module.modulemap'):
        if os.path.exists(os.path.join(target, name)):
            os.remove(os.path.join(target, name))
    sys.dont_write_bytecode = True  # no __pycache__ left in Scripts
    spec = importlib.util.spec_from_file_location('foundation_headers', os.path.join(HERE, 'foundation-headers.py'))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.patch(target)


def puredarwin_decls(headers, additions):
    """Parse PureDarwin's headers, with the additions, in place of the SDK's."""
    with tempfile.TemporaryDirectory() as tmp:
        target = os.path.join(tmp, 'Foundation.framework', 'Headers')
        copy_headers(headers, target)
        extra = ''
        if additions and os.path.exists(additions):
            shutil.copy(additions, os.path.join(target, os.path.basename(additions)))
            extra = '#import <Foundation/%s>\n' % os.path.basename(additions)
        mine = os.path.realpath(tmp)
        return parse(ast_dump(tmp, extra),
                     lambda path: path is not None and os.path.realpath(path).startswith(mine))


def module_errors(headers, additions):
    """Build the Foundation module from PureDarwin's headers, the additions
    and the API notes written, as the sysroot has them; return the types in
    API notes that clang could not apply there (a class declared later, or
    forward-declared without its type parameters), and other errors."""
    with tempfile.TemporaryDirectory() as tmp:
        framework = os.path.join(tmp, 'Foundation.framework')
        target = os.path.join(framework, 'Headers')
        copy_headers(headers, target)
        shutil.copy(additions, target)
        shutil.copy(OUT, target)
        os.mkdir(os.path.join(framework, 'Modules'))
        with open(os.path.join(framework, 'Modules', 'module.modulemap'), 'w') as f:
            f.write('framework module Foundation [extern_c] [system] {\n'
                    '    umbrella header "Foundation.h"\n    header "%s"\n'
                    '    export *\n    module * { export * }\n}\n' % os.path.basename(additions))
        run = subprocess.run(['xcrun', '--sdk', 'macosx', 'clang', '-x', 'objective-c', '-fsyntax-only',
                              '-fmodules', '-fapinotes-modules', '-fobjc-arc', '-fno-color-diagnostics',
                              '-ferror-limit=0', '-fmodules-cache-path=' + os.path.join(tmp, 'cache'),
                              '-target', 'arm64-apple-macos26.0', '-isysroot', SDK, '-F', tmp, '-'],
                             input='@import Foundation;\n', text=True, capture_output=True)
    rejected, other, lines = set(), [], run.stderr.splitlines()
    where = None
    for i, line in enumerate(lines):
        included = re.match(r'In file included from (.+):(\d+):$', line)
        if included:
            where = (os.path.basename(included.group(1)), int(included.group(2)))
        elif line.startswith('<API Notes>') and ': error:' in line:
            shown = lines[i + 1].split('|', 1)[-1].strip() if i + 1 < len(lines) else ''
            rejected.add(where + (shown,))
        elif ': error:' in line and 'could not build module' not in line:
            other.append(line)
    return rejected, other


def drop_types(placed, rejected):
    """Remove the type notes clang rejected, by header, line and type;
    returns how many."""
    dropped = 0
    for header, line, note in placed:
        bad = {t for h, l, t in rejected if (h, l) == (header, line)}
        if not bad:
            continue
        for k in ('Type', 'ResultType'):
            if note.get(k) in bad:
                del note[k]
                dropped += 1
        if note.get('Parameters'):
            kept = [p for p in note['Parameters'] if p[1] or p[2] not in bad]
            dropped += len(note['Parameters']) - len(kept)
            note['Parameters'] = kept
    return dropped


def main():
    headers, additions, report = sys.argv[1:4]
    sdk_ast = parse(ast_dump(), lambda path: path is not None and path.startswith(SDK_HEADERS))
    notes = read_sdk_notes(os.path.join(SDK_HEADERS, 'Foundation.apinotes'))
    theirs = puredarwin_decls(headers, additions)
    known = theirs.pop(TYPE_NAMES)
    sdk_ast.pop(TYPE_NAMES)

    missing = []
    merged = merged_sdk(sdk_ast, notes[None])
    current = restrict(merged, theirs, missing, 'current')
    drop_orphans(current, merged, theirs, missing, 'current')
    versions = {}
    for version, tree in notes.items():
        if version is not None:
            for item in tree.values():
                item['header'] = 'Foundation.apinotes'
            versions[version] = restrict(
                {k: dict(v, header='') for k, v in tree.items()}, theirs, [], version)
            drop_orphans(versions[version], merged, theirs, [], version)
    hidden = hide_accessors(theirs, os.path.basename(additions), current)
    placed = []
    typed = add_type_notes(sdk_ast, theirs, known, current, placed)
    counts = write_notes(current, versions)
    for attempt in range(8):
        rejected, other = module_errors(headers, additions)
        if other:
            sys.exit('the Foundation module does not build with these notes:\n' + '\n'.join(other[:20]))
        dropped = drop_types(placed, rejected) if rejected else 0
        if not dropped:
            break
        typed -= dropped
        counts = write_notes(current, versions)
    if rejected:
        sys.exit('API notes types clang rejects: %s' % sorted(rejected)[:20])

    with open(report, 'w') as out:
        out.write('Declarations the macOS SDK names for Swift (by header attribute or\n'
                  'Foundation.apinotes) that PureDarwin\'s Foundation headers lack.\n'
                  'section\tcontainer\tmember\tSwift naming\n\n')
        for label, section, name, member, note in sorted(missing, key=lambda m: (m[1], m[2], m[3])):
            text = ', '.join('%s=%s' % (k, v) for k, v in note.items() if not k.startswith('_'))
            out.write('%s\t%s\t%s\t%s\n' % (section, name, member, text))
        out.write('\nAccessor methods made Swift-private, as the additions declare them as properties:\n')
        out.write(''.join(h + '\n' for h in sorted(hidden)))
    print('wrote', OUT, counts, '; missing', len(missing), '; accessors hidden', len(hidden),
          '; typed', typed)


if __name__ == '__main__':
    main()
