#!/usr/bin/env python3
"""Generate clang API notes that give PureDarwin's Objective-C runtime
headers the Swift names and nullability the macOS SDK's ObjectiveC module
carries.

The macOS SDK keeps, beside its ObjectiveC module map, an API notes file
that Swift reads with the module: it names NSObject's protocol
NSObjectProtocol, hides what Swift cannot call (-dealloc, +class), and says
which results and parameters of NSObject's methods are never nil, so that
NSObject() and every initializer it passes down import as non-failable and
-description as String. PureDarwin's objc headers have nothing like it.

The SDK's file is read here as data, entry by entry, for the keys that name
a declaration for Swift or say how Swift imports it (NAMING, and the
nullability and type keys); comments are not read and messages are ours
(message() of Scripts/foundation-apinotes.py, whose YAML reader and AST
reader this uses). The SDK's clang prints the AST of PureDarwin's headers,
those the sysroot's ObjectiveC module names (MODULE_HEADERS, as
Scripts/darwin-sysroot.sh writes its map), and an entry is written to
Scripts/sysroot/ObjectiveC.apinotes only for what those declare: classes,
protocols, tags, typedefs, globals and functions, and the methods and
properties of each class and protocol, by selector or name and kind. A
parameter list of nullabilities is kept only where the declaration has that
many parameters, and a Type or ResultType only where it is the declaration's
C type with nullability added. The rest goes to a report, with the reason.

Before writing, the module is built from PureDarwin's headers with the
notes, and any note clang rejects is an error.

usage: objc-apinotes.py PUREDARWIN_OBJC_HEADERS REPORT
  PUREDARWIN_OBJC_HEADERS is a directory of PureDarwin's runtime headers as
  the sysroot installs them (usr/include/objc).
"""
import importlib.util, os, re, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'sysroot', 'ObjectiveC.apinotes')

sys.dont_write_bytecode = True  # no __pycache__ left in Scripts
_spec = importlib.util.spec_from_file_location('foundation_apinotes', os.path.join(HERE, 'foundation-apinotes.py'))
fa = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(fa)

SDK = fa.SDK
SDK_NOTES = os.path.join(SDK, 'usr', 'include', 'ObjectiveC.apinotes')
# The headers of the sysroot's ObjectiveC module (Scripts/darwin-sysroot.sh).
MODULE_HEADERS = ('objc.h', 'runtime.h', 'message.h', 'NSObjCRuntime.h', 'NSObject.h',
                  'objc-exception.h', 'objc-sync.h', 'objc-api.h')
SECTIONS = ('Classes', 'Protocols', 'Tags', 'Typedefs', 'Enumerators', 'Globals', 'Functions')
# Keys that name a declaration for Swift or change how Swift imports it,
# copied as they are (AvailabilityMsg is replaced by our own text).
NAMING = ('SwiftName', 'SwiftPrivate', 'Availability', 'AvailabilityMsg', 'SwiftBridge',
          'DesignatedInit', 'SwiftImportAsNonGeneric', 'SwiftWrapper')
BOOLEAN = ('SwiftPrivate', 'DesignatedInit', 'SwiftImportAsNonGeneric')
NULLABILITY = {'N', 'O', 'U', 'S'}


# ------------------------------------------------------- the SDK's API notes

def flow_list(value):
    """A YAML sequence, block ([..] read as a list) or flow ('[N, O]')."""
    if isinstance(value, list):
        return [str(v).strip() for v in value]
    text = str(value).strip()
    if text.startswith('[') and text.endswith(']'):
        return [v.strip() for v in text[1:-1].split(',') if v.strip()]
    return [text]


def read_entry(entry):
    """The keys of one entry we use: {'naming': {...}, 'Nullability': ...,
    'NullabilityOfRet', 'Type', 'ResultType', 'Parameters': [(pos, n, t)]}."""
    out = {'naming': {}}
    for k in NAMING:
        if entry.get(k) is not None:
            out['naming'][k] = entry[k]
    if 'AvailabilityMsg' in out['naming']:
        out['naming']['AvailabilityMsg'] = fa.message(out['naming']['AvailabilityMsg'])
    for k in ('NullabilityOfRet', 'Type', 'ResultType'):
        if entry.get(k) is not None:
            out[k] = str(entry[k])
    if entry.get('Nullability') is not None:
        out['Nullability'] = entry['Nullability']
    if entry.get('Parameters'):
        out['Parameters'] = [(int(p['Position']), p.get('Nullability'), p.get('Type'))
                             for p in entry['Parameters']]
    return out


def read_sdk_notes(path):
    """{version or None: {(section, name): {'entry', 'methods', 'properties'}}}"""
    data = fa.parse_yaml(open(path).read())

    def sections(tree):
        result = {}
        for section in SECTIONS:
            for entry in tree.get(section) or []:
                item = {'entry': read_entry(entry), 'methods': {}, 'properties': {}}
                for m in entry.get('Methods') or []:
                    item['methods'][(m['Selector'], m.get('MethodKind', 'Instance'))] = read_entry(m)
                for p in entry.get('Properties') or []:
                    item['properties'][(p['Name'], p.get('PropertyKind'))] = read_entry(p)
                result[(section, entry['Name'])] = item
        return result

    versions = {None: sections(data)}
    for v in data.get('SwiftVersions') or []:
        versions[str(v['Version'])] = sections(v)
    return versions


# ------------------------------------------------ PureDarwin's declarations

def function_types(ast, wanted):
    """{name: (result type, [parameter types])} for the top-level functions
    of files `wanted(path)` accepts, from the AST's FunctionDecl lines."""
    functions, current, current_file = {}, None, None
    for line in ast.splitlines():
        m = fa.NODE.match(line)
        if not m:
            continue
        depth, kind, rest = len(m.group(1)) // 2, m.group(3), m.group(4)
        for p in fa.POSITIONS.finditer(rest):
            if p.group(1):
                current_file = p.group(1)
        if depth == 1:
            current = None
            if kind == 'FunctionDecl' and wanted(current_file):
                rng, tail = fa.split_range(re.sub(r'(prev|parent) 0x[0-9a-f]+ ', '', rest))
                name = fa.decl_name(fa.POSITION.sub(' ', fa.LOCATION.sub('', tail)))
                ftype = fa.quoted(tail)[0]
                if name and name not in functions:
                    functions[name] = (result_of(ftype), [])
                    current = name
        elif depth == 2 and kind == 'ParmVarDecl' and current:
            functions[current][1].append(fa.quoted(rest)[0])
    return functions


def result_of(ftype):
    """The result type of a function type: the text before its outermost
    parameter list, the last parenthesized group."""
    depth = 0
    for i in range(len(ftype) - 1, -1, -1):
        depth += {')': 1, '(': -1}.get(ftype[i], 0)
        if depth == 0 and ftype[i] == '(':
            return ftype[:i].strip()
    return ftype


def puredarwin_decls(headers):
    """Parse PureDarwin's headers, those of the module, in place of the SDK's."""
    with tempfile.TemporaryDirectory() as tmp:
        target = os.path.join(tmp, 'objc')
        shutil.copytree(headers, target)
        source = ''.join('#import <objc/%s>\n' % h for h in MODULE_HEADERS
                         if os.path.exists(os.path.join(target, h)))
        run = subprocess.run(['xcrun', '--sdk', 'macosx', 'clang', '-x', 'objective-c', '-fsyntax-only',
                              '-fno-modules', '-fno-color-diagnostics', '-target', 'arm64-apple-macos26.0',
                              '-isysroot', SDK, '-I', tmp, '-D__swift__=1', '-Wno-everything',
                              '-Xclang', '-ast-dump', '-'], input=source, text=True, capture_output=True)
        if run.returncode != 0:
            raise RuntimeError(run.stderr[-3000:])
        mine = os.path.realpath(tmp)
        wanted = lambda path: path is not None and os.path.realpath(path).startswith(mine)
        decls = fa.parse(run.stdout, wanted)
        decls.pop(fa.TYPE_NAMES)
        return decls, function_types(run.stdout, wanted)


# ----------------------------------------------------------------- matching

def same_c_type(note_type, decl_type):
    """Whether an API notes type is the declaration's C type, nullability
    and generics aside."""
    return bool(decl_type) and fa.bare_type(note_type) == fa.bare_type(decl_type)


def fit(note, ret, params, prop_type, dropped, where):
    """The part of one SDK note that applies to a declaration whose result
    type is `ret`, parameter types `params` and property or variable type
    `prop_type` (None where it has none). What is left out goes to `dropped`."""
    out = dict(note['naming'])
    if 'NullabilityOfRet' in note:
        if ret is not None and note['NullabilityOfRet'] in NULLABILITY:
            out['NullabilityOfRet'] = note['NullabilityOfRet']
        else:
            dropped.append(where + ('NullabilityOfRet', 'no result'))
    if 'Nullability' in note:
        if prop_type is not None:
            value = flow_list(note['Nullability'])
            if len(value) == 1 and value[0] in NULLABILITY:
                out['Nullability'] = value[0]
            else:
                dropped.append(where + ('Nullability', 'not one nullability'))
        else:
            value = flow_list(note['Nullability'])
            if params is not None and len(value) <= len(params) and set(value) <= NULLABILITY:
                out['Nullability'] = value
            else:
                dropped.append(where + ('Nullability', '%d nullabilities, %s parameters'
                                        % (len(value), 'no' if params is None else len(params))))
    if 'Type' in note:
        if prop_type is not None and same_c_type(note['Type'], prop_type):
            out['Type'] = note['Type']
        else:
            dropped.append(where + ('Type', 'C type differs: %s' % prop_type))
    if 'ResultType' in note:
        if ret is not None and same_c_type(note['ResultType'], ret):
            out['ResultType'] = note['ResultType']
        else:
            dropped.append(where + ('ResultType', 'C type differs: %s' % ret))
    kept_params = []
    for position, n, t in note.get('Parameters', []):
        if params is None or position >= len(params):
            dropped.append(where + ('Parameters', 'no parameter %d' % position))
        elif t is not None and not same_c_type(t, params[position]):
            dropped.append(where + ('Parameters', 'parameter %d C type differs: %s' % (position, params[position])))
        else:
            kept_params.append((position, n if n in NULLABILITY else None, t))
    if kept_params:
        out['Parameters'] = kept_params
    return out


def restrict(sdk, theirs, functions, dropped, label):
    """The notes of `sdk` for what PureDarwin declares; the rest goes to `dropped`."""
    kept = {}
    for (section, name), item in sorted(sdk.items()):
        where = (label, section, name)
        if (section, name) not in theirs:
            dropped.append(where + ('', '', 'not declared'))
            continue
        pd = theirs[(section, name)]
        if section == 'Functions':
            ret, params = functions.get(name, (None, None))
            entry = fit(item['entry'], ret, params, None, dropped, where + ('',))
        elif section == 'Globals':
            entry = fit(item['entry'], None, None, pd.get('type', ''), dropped, where + ('',))
        else:
            entry = fit(item['entry'], None, None, None, dropped, where + ('',))
        out = {'entry': entry, 'methods': {}, 'properties': {}}
        for (selector, kind), note in sorted(item['methods'].items()):
            member = '%s%s' % ('+' if kind == 'Class' else '-', selector)
            pm = pd.get('methods', {}).get((selector, kind))
            if pm is None:
                dropped.append(where + (member, '', 'not declared'))
                continue
            out['methods'][(selector, kind)] = fit(note, pm['ret'], pm['params'], None,
                                                   dropped, where + (member,))
        for (pname, kind), note in sorted(item['properties'].items(), key=lambda kv: (kv[0][0], kv[0][1] or '')):
            kinds = [kind] if kind else ['Instance', 'Class']
            found = [k for k in kinds if (pname, k) in pd.get('properties', {})]
            member = 'property %s%s' % (pname, ' (%s)' % kind if kind else '')
            if not found:
                dropped.append(where + (member, '', 'not declared'))
                continue
            pp = pd['properties'][(pname, found[0])]
            out['properties'][(pname, kind)] = fit(note, None, None, pp.get('type', ''),
                                                   dropped, where + (member,))
        if out['entry'] or out['methods'] or out['properties']:
            kept[(section, name)] = out
    return kept


# ----------------------------------------------------------------- writing

def entry_lines(key, name, note, indent, kind_line=None):
    pad = ' ' * indent
    lines = ['%s- %s: %s' % (pad, key, fa.quote(name))]
    if kind_line:
        lines.append('%s  %s' % (pad, kind_line))
    for k in ('Type', 'ResultType'):
        if k in note:
            lines.append('%s  %s: %s' % (pad, k, fa.quote(note[k])))
    if 'NullabilityOfRet' in note:
        lines.append('%s  NullabilityOfRet: %s' % (pad, note['NullabilityOfRet']))
    if 'Nullability' in note:
        value = note['Nullability']
        lines.append('%s  Nullability: %s' % (pad, '[%s]' % ', '.join(value) if isinstance(value, list) else value))
    if note.get('Parameters'):
        lines.append('%s  Parameters:' % pad)
        for position, n, t in note['Parameters']:
            lines.append('%s  - Position: %d' % (pad, position))
            if n:
                lines.append('%s    Nullability: %s' % (pad, n))
            if t:
                lines.append('%s    Type: %s' % (pad, fa.quote(t)))
    for k in NAMING:
        if k in note:
            v = note[k]
            if k in BOOLEAN:
                v = 'true' if str(v).lower() == 'true' else 'false'
            elif k != 'Availability':
                v = fa.quote(v)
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
            out += entry_lines('Name', key[1], item['entry'], indent)
            if item['methods']:
                out.append(pad + '  Methods:')
                for (selector, kind), note in sorted(item['methods'].items()):
                    out += entry_lines('Selector', selector, note, indent + 2, 'MethodKind: ' + kind)
            if item['properties']:
                out.append(pad + '  Properties:')
                for (name, kind), note in sorted(item['properties'].items(), key=lambda kv: (kv[0][0], kv[0][1] or '')):
                    out += entry_lines('Name', name, note, indent + 2,
                                       'PropertyKind: ' + kind if kind else None)


def write_notes(current, versions):
    out = ["# Swift names and nullability for the sysroot's ObjectiveC module,",
           '# matching the macOS SDK. Generated by Scripts/objc-apinotes.py; do not edit.',
           '---', 'Name: ObjectiveC']
    write_sections(out, current, 0)
    if any(versions.values()):
        out.append('SwiftVersions:')
        for version in sorted(versions, key=lambda v: [int(x) for x in v.split('.')], reverse=True):
            if versions[version]:
                out.append('- Version: %s' % version)
                write_sections(out, versions[version], 2)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w') as f:
        f.write('\n'.join(out) + '\n')


# ---------------------------------------------------------------- checking

def module_errors(headers):
    """Build the ObjectiveC module from PureDarwin's headers and the notes,
    laid out as the sysroot has them (the map in objc/, named from the
    directory above by an extern module, the notes beside the map), and
    return clang's errors. The SDK's own ObjectiveC module is found too,
    once its directory's map is read: that redefinition is not ours."""
    with tempfile.TemporaryDirectory() as tmp:
        target = os.path.join(tmp, 'include', 'objc')
        shutil.copytree(headers, target)
        listed = ''.join('    header "%s"\n' % h for h in MODULE_HEADERS if os.path.exists(os.path.join(target, h)))
        with open(os.path.join(target, 'module.modulemap'), 'w') as f:
            f.write('module ObjectiveC [system] [extern_c] {\n%s    export *\n}\n' % listed)
        with open(os.path.join(tmp, 'include', 'module.modulemap'), 'w') as f:
            f.write('extern module ObjectiveC "objc/module.modulemap"\n')
        shutil.copy(OUT, target)
        run = subprocess.run(['xcrun', '--sdk', 'macosx', 'clang', '-x', 'objective-c', '-fsyntax-only',
                              '-fmodules', '-fapinotes-modules', '-fno-color-diagnostics', '-ferror-limit=0',
                              '-fmodules-cache-path=' + os.path.join(tmp, 'cache'),
                              '-target', 'arm64-apple-macos26.0', '-isysroot', SDK,
                              '-I', os.path.join(tmp, 'include'), '-Xclang', '-ast-dump', '-'],
                             input='@import ObjectiveC;\nvoid f(void) { (void)[[NSObject alloc] init]; }\n',
                             text=True, capture_output=True)
    errors = [l for l in (run.stdout + run.stderr).splitlines()
              if ('error:' in l and "redefinition of module 'ObjectiveC'" not in l
                  and 'could not build module' not in l and not l.endswith('errors generated.'))]
    # -init's result, as the notes make it: never nil.
    applied = re.search(r"ObjCMessageExpr .*'NSObject \* _Nonnull'.* selector=init$", run.stdout, re.M) is not None
    return errors, applied


# -------------------------------------------------------------------- main

def main():
    headers, report = sys.argv[1:3]
    notes = read_sdk_notes(SDK_NOTES)
    theirs, functions = puredarwin_decls(headers)
    dropped = []
    current = restrict(notes[None], theirs, functions, dropped, 'current')
    versions = {v: restrict(tree, theirs, functions, dropped, 'Swift ' + v)
                for v, tree in notes.items() if v is not None}
    write_notes(current, versions)
    errors, applied = module_errors(headers)
    if errors:
        sys.exit('the ObjectiveC module does not build with these notes:\n' + '\n'.join(errors[:20]))
    if not applied:
        sys.exit("the notes did not reach NSObject's -init in the module")

    with open(report, 'w') as out:
        out.write('Entries of the macOS SDK\'s ObjectiveC.apinotes left out of\n'
                  'Scripts/sysroot/ObjectiveC.apinotes, or keys left out of an entry,\n'
                  'for PureDarwin\'s objc headers (the sysroot\'s ObjectiveC module).\n'
                  'notes\tsection\tname\tmember\tkey\treason\n\n')
        for row in dropped:
            out.write('\t'.join(row) + '\n')
    count = lambda tree: (len(tree), sum(len(v['methods']) + len(v['properties']) for v in tree.values()))
    print('wrote', OUT, '; entries, members:', count(current),
          '; versions:', {v: count(t) for v, t in versions.items()}, '; dropped', len(dropped))


if __name__ == '__main__':
    main()
