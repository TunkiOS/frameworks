#!/usr/bin/env python3
"""Write the sysroot's C and Objective-C headers from the
declarations of the macOS SDK's.

Run on a Mac. For each header a root list reaches, the SDK's clang resolves
the header's conditionals (-E -fdirectives-only), once for each
configuration the sysroot serves: arm64 and x86_64, each as C, as C++, as
Objective-C and Objective-C++ with and without automatic reference
counting, and as Swift's importer sees Objective-C. Each header is also
read by itself, for the macros it defines only when nothing before it has
(#ifndef). What is left is read as a list of items: the headers it
includes, the macros it defines, and its declarations, each up to its
semicolon. No comment reaches this script, and
two kinds of item are left out of what it writes, because they are code
rather than declarations:

- function-like macros, and
- functions defined in the header (static inline).

Those are listed in a report instead, by name and parameters, and are
written by hand, from documentation and the standards, in two files the
generated header includes when they exist: _macros/<header> ahead of the
declarations, and _inlines/<header> after them.

An item that every configuration has is written plainly; one that only
some have is written under a condition on the architecture and the
language. Declarations are printed token by token in this script's own
layout, and the sentences in availability attributes are left empty.

usage: sysroot-headers.py ROOTS OUT REPORT [--only PREFIX]...
  ROOTS   a list of headers, one a line: stdio.h, or Foundation/Foundation.h
          for a framework's; "objc" after one keeps it out of the C runs
  OUT     the directory the headers are written under (the sysroot's, where
          the hand-written _macros/ and _inlines/ already are)
  REPORT  a directory for the lists of what is left to write by hand
  --only  write only headers whose SDK path starts with PREFIX
          (usr/include/ by default)
"""
import collections, concurrent.futures, difflib, itertools, os, re, subprocess, sys

ARCHES = ('arm64', 'x86_64')
MODES = ('c', 'cxx', 'objc', 'arc', 'objcxx', 'arcxx', 'swift')
CONFIGS = [(a, m) for a in ARCHES for m in MODES]
DEPLOYMENT = 'macos15.0'
SWIFT_VERSION = '60400'
# What Swift's importer also defines, for the attributes it understands.
SWIFT_ATTRIBUTES = ['-D__SWIFT_ATTR_SUPPORTS_SENDABLE_DECLS=1', '-D__SWIFT_ATTR_SUPPORTS_SENDING=1']

# Macros a program may set for itself, which the SDK's headers respect.
OVERRIDABLE = {'_FORTIFY_SOURCE', 'MB_CUR_MAX'}

# Macros that stand alone between declarations, with no semicolon.
REGION = re.compile(r'^(__BEGIN_DECLS|__END_DECLS|CF_IMPLICIT_BRIDGING_(ENABLED|DISABLED)|'
                    r'[A-Za-z0-9_]*_(BEGIN|END|PUSH|POP)|[A-Za-z0-9_]*_(BEGIN|END)_[A-Z_]*|'
                    r'_LIBC_[A-Z_]+|__ptrcheck_abi_assume_[a-z_]+|__unsafe_[a-z_]*abi[a-z_]*)$')
# Names followed by a parenthesized group that belong to a declaration's
# attributes, not to a function's parameter list.
ATTRIBUTE = re.compile(r'^(__attribute__|__attribute|__asm|__asm__|asm|__declspec|_Alignas|__DARWIN_[A-Z0-9_]+|'
                       r'__OSX_[A-Z_]+|__IOS_[A-Z_]+|__API_[A-Z_]+|API_[A-Z_]+|[A-Z0-9_]*(AVAILAB|DEPRECAT|SWIFT)[A-Z0-9_]*|'
                       r'__[a-z0-9_]+like[0-9]*|__(nonnull|alloc_size|alloc_align|counted_by|sized_by|ended_by)[a-z_]*)$')
ENUM_MACRO = re.compile(r'(_ENUM|_OPTIONS|_ENUM_AVAILABLE|_CLOSED_ENUM)$')

TOKEN = re.compile(r'''
    (?P<space>\s+)
  | (?P<string>(?:u8|[uUL])?"(?:[^"\\\n]|\\.)*")
  | (?P<char>(?:[uUL])?'(?:[^'\\\n]|\\.)*')
  | (?P<number>\.?[0-9](?:[0-9a-zA-Z_.]|[eEpP][+-])*)
  | (?P<at>@[A-Za-z_]+)
  | (?P<word>[A-Za-z_$][A-Za-z0-9_$]*)
  | (?P<punct>\.\.\.|<<=|>>=|->|\+\+|--|<<|>>|<=|>=|==|!=|&&|\|\||[-+*/%&|^]=|\#\#|[][(){}<>;:,.?~!=+\-*/%&|^\#@\\])
''', re.X)


def tokens(text):
    out, at = [], 0
    while at < len(text):
        m = TOKEN.match(text, at)
        if not m:
            raise ValueError('cannot read %r' % text[at:at + 40])
        at = m.end()
        if m.lastgroup != 'space':
            out.append(m.group())
    return out


MESSAGE = re.compile(r'deprecat|unavailable|obsolet|async|diagnose|warning|error|message', re.I)


MESSAGE_STRING = re.compile(r'((?:deprecated|unavailable|message|diagnose_if)[^"]*)"[^"]* [^"]*"', re.I)


def without_prose(words):
    """Tokens with the sentences of availability attributes left empty: a
    message is Apple's wording, not interface. A string without a space (the
    name of a replacement, a Swift name, a symbol) stays."""
    out, openers = [], []
    for word in words:
        if word == '(':
            openers.append(bool(out and MESSAGE.search(out[-1])) or bool(openers and openers[-1]))
        elif word == ')' and openers:
            openers.pop()
        elif word.startswith('"') and ' ' in word and openers and openers[-1]:
            word = '""'
        out.append(word)
    return out


def preprocess(sdk, arch, mode, roots, strict=True):
    c_only = mode in ('c', 'cxx')
    source = ''.join('#include <%s>\n' % name for name, objc in roots if not (c_only and objc))
    language = {'c': 'c', 'cxx': 'c++', 'objcxx': 'objective-c++', 'arcxx': 'objective-c++'}.get(mode, 'objective-c')
    command = ['xcrun', 'clang', '-x', language,
               '-target', '%s-apple-%s' % (arch, DEPLOYMENT), '-isysroot', sdk,
               '-E', '-fdirectives-only', '-dI', '-']
    if mode in ('cxx', 'objcxx', 'arcxx'):
        command[-1:-1] = ['-nostdinc++']
    if mode == 'swift':
        command[-1:-1] = ['-D__swift__=' + SWIFT_VERSION] + SWIFT_ATTRIBUTES
    if mode in ('arc', 'arcxx', 'swift'):
        command[-1:-1] = ['-fobjc-arc']
    done = subprocess.run(command, input=source, encoding='utf-8', errors='replace', capture_output=True)
    if done.returncode and strict:
        sys.exit('clang failed for %s %s:\n%s' % (arch, mode, done.stderr[-3000:]))
    return done.stdout


MARKER = re.compile(r'^# (\d+) "((?:[^"\\]|\\.)*)"')


def active_lines(output, sdk):
    """The lines clang kept of each SDK header, by header and line number."""
    files = collections.OrderedDict()
    name, line = None, 0
    for text in output.split('\n'):
        m = MARKER.match(text)
        if m:
            line, name = int(m.group(1)), m.group(2)
            continue
        if name and name.startswith(sdk + '/'):
            files.setdefault(name[len(sdk) + 1:], {}).setdefault(line, text)
        line += 1
    return files


def items_of(lines, path, notes):
    """A header's active text as items: (kind, text)."""
    items, pending, hoisted = [], [], []
    numbers = sorted(lines)
    at = 0

    def flush_regions():
        # Region macros in front of what is pending become items of their own.
        while pending and (REGION.match(pending[0]) or pending[0] == '_Pragma'):
            name = pending.pop(0)
            if name == '_Pragma' and len(pending) >= 3 and pending[0] == '(' and pending[2] == ')':
                items.append(('pragma', '#pragma ' + pending[1][1:-1].replace('\\"', '"')))
                del pending[:3]
                continue
            if pending and pending[0] == '(':
                depth, end = 0, 0
                for end, token in enumerate(pending):
                    depth += token == '('
                    depth -= token == ')'
                    if not depth:
                        break
                name += ' '.join(pending[:end + 1]).replace('( ', '(').replace(' )', ')')
                del pending[:end + 1]
            items.append(('region', name))

    def finish(kind='decl'):
        flush_regions()
        if pending:
            items.append((kind, ' '.join(without_prose(pending))))
            del pending[:]
        items.extend(hoisted)
        del hoisted[:]

    depth = [0]          # brace and parenthesis nesting of what is pending
    container = [False]  # inside @interface ... @end
    body = [None]        # nesting at which a function's body opened

    def feed(token):
        if not pending and not container[0]:
            depth[0] = 0
            if token == '}':
                items.append(('region', '}'))  # the end of extern "C" {
                return
        pending.append(token)
        if token == '{' and pending[-3:-1] == ['extern', '"C"']:
            del pending[-3:]
            flush_regions()
            items.append(('region', 'extern "C" {'))
            depth[0] = 0
            return
        if container[0]:
            if token == '@end':
                container[0] = False
                finish()
            return
        if token in ('@interface', '@implementation'):
            container[0] = True
            return
        if token == '@protocol':
            return
        if len(pending) >= 3 and pending[-3] == '@protocol' and depth[0] == 0:
            # "@protocol Name ;" or "@protocol A , B ;" is a forward
            # declaration; anything else opens a container.
            if token not in (';', ','):
                container[0] = True
                return
        if token in '([{' and len(token) == 1:
            if token == '{' and depth[0] == 0 and body[0] is None and is_function_body(pending[:-1]):
                body[0] = 0
            depth[0] += 1
        elif token in ')]}' and len(token) == 1:
            depth[0] -= 1
            if token == '}' and depth[0] == 0 and body[0] is not None:
                body[0] = None
                cut = pending.index('{')
                signature = pending[:cut]
                del pending[:]
                pending.extend(signature)
                finish('inline')
        elif token == ';' and depth[0] == 0:
            finish()

    while at < len(numbers):
        number = numbers[at]
        text = lines[number]
        at += 1
        stripped = text.lstrip()
        if stripped.startswith('#') and not stripped.startswith('##'):
            while text.rstrip().endswith('\\') and at < len(numbers):
                text = text.rstrip()[:-1] + ' ' + lines[numbers[at]]
                at += 1
            directive = re.sub(r'/\* clang -E -dI \*/', '', text).strip()
            directive = re.sub(r'^#\s*', '#', directive)
            word = re.match(r'#(\w*)', directive).group(1)
            rest = directive[1 + len(word):].strip()
            if word in ('include', 'import', 'include_next'):
                made = ('include', '#%s %s' % (word, rest))
            elif word == 'define':
                m = re.match(r'([A-Za-z_$][A-Za-z0-9_$]*)(\()?', rest)
                if m.group(2):
                    close = rest.index(')')
                    made = ('fmacro', re.sub(r'\s+', '', rest[:close + 1]))
                else:
                    value = ' '.join(rest[m.end(1):].split())
                    if '"' in value and MESSAGE.search(value):
                        value = MESSAGE_STRING.sub(r'\1""', value)
                    made = ('define', '#define %s%s' % (m.group(1), ' ' + value if value else ''))
            elif word == 'undef':
                made = ('undef', '#undef ' + rest)
            elif word == 'pragma':
                if re.match(r'(once|mark|GCC system_header|clang system_header)\b', rest):
                    continue
                made = ('pragma', '#pragma ' + ' '.join(rest.split()))
            else:
                notes.append('%s:%d: directive kept out: %s' % (path, number, directive[:60]))
                continue
            flush_regions()
            if pending or container[0]:
                if made[0] == 'pragma' or container[0]:
                    pending.append('\n' + made[1].replace(' ', '\0') + '\n')
                elif made[0] == 'define' and made[1].split(' ')[1] not in pending:
                    # A macro defined inside a structure is there for what
                    # follows in it: it goes ahead of the declaration.
                    items.append(made)
                else:
                    hoisted.append(made)
            else:
                items.append(made)
            continue
        try:
            for token in tokens(text):
                feed(token)
        except ValueError as error:
            notes.append('%s:%d: %s' % (path, number, error))
    flush_regions()
    if pending:
        notes.append('%s: ends inside a declaration: %s' % (path, ' '.join(pending)[:80]))
    items.extend(hoisted)
    return items


def is_function_body(before):
    """Whether a brace at the top level, after these tokens, opens a function."""
    if not before or before[0] == 'typedef':
        return False
    i = len(before) - 1
    # Step back over attributes after the declarator: bare macros first.
    while i > 0 and re.match(r'[A-Z_][A-Z0-9_]*$', before[i]) and before[i - 1] not in ('struct', 'union', 'enum'):
        i -= 1
    while i >= 0:
        if before[i] == ')':
            depth, j = 0, i
            while j >= 0:
                depth += before[j] == ')'
                depth -= before[j] == '('
                if not depth:
                    break
                j -= 1
            opener = before[j - 1] if j > 0 else ''
            if ATTRIBUTE.match(opener):
                i = j - 2
                continue
            if ENUM_MACRO.search(opener):
                return False
            return True
        break
    depth = 0
    for token in reversed(before[:i + 1]):
        depth += token in (')', ']')
        depth -= token in ('(', '[')
        if depth == 0 and token in ('struct', 'union', 'enum'):
            return False
        if depth == 0 and token in ('=', ';'):
            return False
    return False


def layout(text):
    """A declaration's tokens as lines."""
    out, line, depth, parens = [], [], 0, 0
    words = text.split(' ')
    inside = False

    def emit():
        if line:
            out.append('    ' * depth + join(line))
            del line[:]

    i = 0
    while i < len(words):
        word = words[i]
        i += 1
        if word.startswith('\n'):
            emit()
            out.append(word.strip().replace('\0', ' '))
            continue
        if word in ('(', '['):
            parens += 1
        elif word in (')', ']'):
            parens -= 1
        if word == '{' and not parens:
            line.append(word)
            emit()
            depth += 1
            continue
        if word == '}' and not parens:
            emit()
            depth -= 1
            line.append(word)
            continue
        if not parens and not depth and inside and word in ('+', '-', '@property', '@end', '@optional', '@required'):
            emit()
        if word in ('@interface', '@protocol', '@implementation'):
            inside = True
        line.append(word)
        if not parens and depth and word in (';', ','):
            emit()
        elif not parens and word in ('@end', '@required', '@optional', '@public', '@private', '@protected', '@package'):
            emit()
        elif not parens and not depth and word == ';' and inside:
            emit()
    emit()
    return '\n'.join(out)


def join(words):
    text, name = '', 0
    for at, word in enumerate(words):
        # The argument of a ..._SWIFT_NAME macro becomes a string: no spaces.
        if name:
            name += (word == '(') - (word == ')')
            text += word
            continue
        if word == '(' and at and re.search(r'SWIFT(_ASYNC)?_NAME$', words[at - 1]):
            name = 1
            text += word
            continue
        if not text:
            text = word
        elif word in (',', ';', ')', ']') or text[-1] in '([' or (word in ('(', '[') and re.search(r'[A-Za-z0-9_\])]$', text)):
            text += word
        else:
            text += ' ' + word
    return text


def merge(sequences):
    """Items of each configuration, in order, as [(item, {configurations})]."""
    merged = []
    for index, sequence in enumerate(sequences):
        if sequence is None:
            continue
        if not merged:
            merged = [[item, {index}] for item in sequence]
            continue
        matcher = difflib.SequenceMatcher(None, [m[0] for m in merged], sequence, autojunk=False)
        result = []
        for op, a0, a1, b0, b1 in matcher.get_opcodes():
            if op == 'equal':
                for entry in merged[a0:a1]:
                    entry[1].add(index)
                    result.append(entry)
            else:
                result.extend(merged[a0:a1])
                result.extend([item, {index}] for item in sequence[b0:b1])
        merged = result
    # The same item, apart for one configuration and another, becomes one.
    seen, out = {}, []
    for item, where in merged:
        if item in seen and not (seen[item][1] & where) and item[0] in ('fmacro', 'inline', 'include'):
            seen[item][1] |= where
            continue
        entry = [item, set(where)]
        seen[item] = entry
        out.append(entry)
    return out


# What tells one mode from another when a header is read: the tests, and
# the ones each mode meets.
TESTS = ('defined(__OBJC__)', 'defined(__cplusplus)', 'defined(__swift__)', '__has_feature(objc_arc)')
MEETS = {'c': '', 'cxx': 'X', 'objc': 'O', 'arc': 'OA', 'objcxx': 'OX', 'arcxx': 'OXA', 'swift': 'OSA'}


def mode_test(modes):
    """The shortest test that exactly these modes meet: one of TESTS or its
    negation, a conjunction of up to three, or two such side by side."""
    wanted = frozenset(modes)
    if wanted not in mode_test.known:
        single = []
        for test, letter in zip(TESTS, 'OXSA'):
            met = frozenset(m for m in MODES if letter in MEETS[m])
            single += [(test, met), ('!' + test, frozenset(MODES) - met)]
        groups = list(single)
        for size in (2, 3):
            for chosen in itertools.combinations(single, size):
                groups.append(('(' + ' && '.join(t for t, _ in chosen) + ')',
                               frozenset.intersection(*(m for _, m in chosen))))
        groups = [g for g in groups if g[1] and g[1] <= wanted]
        found = next((t for t, met in groups if met == wanted), None)
        for size in (2, 3, 4):
            if found:
                break
            found = next(('(' + ' || '.join(t for t, _ in chosen) + ')'
                          for chosen in itertools.combinations(groups, size)
                          if frozenset.union(*(m for _, m in chosen)) == wanted), None)
        mode_test.known[wanted] = found
    return mode_test.known[wanted]


mode_test.known = {}


ARCH_TEST = {'arm64': 'defined(__arm64__)', 'x86_64': 'defined(__x86_64__)'}


def condition(where, present):
    """The test for an item some of a header's configurations have."""
    if where >= present:
        return None
    by_arch = {arch: frozenset(m for a, m in (CONFIGS[i] for i in where) if a == arch) for arch in ARCHES}
    have = {arch: frozenset(m for a, m in (CONFIGS[i] for i in present) if a == arch) for arch in ARCHES}
    parts = []
    for arch in ARCHES:
        modes = by_arch[arch]
        if not modes:
            continue
        if modes >= have[arch] or len(modes) == len(MODES):
            parts.append((arch, None))
        else:
            parts.append((arch, mode_test(modes)))
    tests = set(test for _, test in parts)
    if len(parts) == len(ARCHES) and len(tests) == 1:
        return tests.pop()
    return ' || '.join(ARCH_TEST[arch] if test is None else '(%s && %s)' % (ARCH_TEST[arch], test)
                       for arch, test in parts)


def guard(path):
    return '_SYSROOT_' + re.sub(r'[^A-Za-z0-9]', '_', path).upper() + '_'


def place(path):
    """(directory of the header's tree, name within it) for an SDK path."""
    m = re.match(r'(.*\.framework/)(?:Versions/[^/]+/)?Headers/(.*)$', path)
    if m:
        return m.group(1) + 'Headers', m.group(2)
    return 'usr/include', path[len('usr/include/'):]


def write_header(out, path, merged, present, alone=()):
    tree, name = place(path)
    macros = os.path.join(out, tree, '_macros', name)
    inlines = os.path.join(out, tree, '_inlines', name)
    prefix = name.split('/')[0] + '/' if '.framework/' in path else ''
    if '.framework/' in path:
        prefix = re.search(r'([^/]+)\.framework/Headers$', tree).group(1) + '/'
    lines = ['/* Declarations of <%s%s> for the sysroot, written by Scripts/sysroot-headers.py. */' % (prefix, name),
             '#ifndef ' + guard(path), '#define ' + guard(path), '']
    if os.path.exists(macros):
        lines += ['#include <%s_macros/%s>' % (prefix, name), '']
    current = None
    functions = set(text.split('(')[0] for (kind, text), _ in merged if kind == 'fmacro')
    for (kind, text), where in merged:
        if kind in ('fmacro', 'inline'):
            continue
        if kind == 'undef' and text.split()[1] in functions:
            continue  # made way for the SDK's own macro, which ours replaces
        if kind == 'define' and ((kind, text) in alone or text.split()[1] in OVERRIDABLE):
            text = '#ifndef %s\n%s\n#endif' % (text.split()[1], text)
        test = condition(where, present)
        if test != current:
            if current:
                lines.append('#endif')
            if test:
                lines.append('#if ' + test)
            current = test
        lines.append(layout(text) if kind == 'decl' else text)
    if current:
        lines.append('#endif')
    if os.path.exists(inlines):
        lines += ['', '#include <%s_inlines/%s>' % (prefix, name)]
    lines += ['', '#endif', '']
    target = os.path.join(out, tree, name)
    os.makedirs(os.path.dirname(target), exist_ok=True)
    text = '\n'.join(lines)
    if not os.path.exists(target) or open(target).read() != text:
        with open(target, 'w') as f:
            f.write(text)
    return target


def include_name(path):
    tree, name = place(path)
    m = re.search(r'([^/]+)\.framework/Headers$', tree)
    return (m.group(1) + '/' if m else '') + name


def write_link(out, path, real):
    """A header the SDK has under two names (a link) includes the other."""
    target = os.path.join(out, *place(path))
    os.makedirs(os.path.dirname(target), exist_ok=True)
    with open(target, 'w') as f:
        f.write('/* <%s> is <%s> by another name. */\n#include <%s>\n' % (
            include_name(path), include_name(real), include_name(real)))


def defined_in(path):
    """The function-like macros a hand-written file defines, and the
    functions it declares or defines outside any body."""
    if not os.path.exists(path):
        return set()
    text = re.sub(r'/\*.*?\*/', ' ', open(path).read(), flags=re.S).replace('\\\n', ' ')
    names, depth, previous = set(), 0, ''
    for line in text.split('\n'):
        if line.lstrip().startswith('#'):
            m = re.match(r'\s*#\s*define\s+([A-Za-z_$][A-Za-z0-9_$]*)\(', line)
            if m:
                names.add(m.group(1))
            continue
        for token in re.findall(r'[A-Za-z_$][A-Za-z0-9_$]*|[(){}]', line):
            if token == '{':
                depth += 1
            elif token == '}':
                depth -= 1
            elif token == '(' and not depth and previous not in '(){}':
                names.add(previous)
            previous = token
    return names


def main():
    arguments = sys.argv[1:]
    only = []
    while '--only' in arguments:
        at = arguments.index('--only')
        only.append(arguments[at + 1])
        del arguments[at:at + 2]
    if len(arguments) != 3:
        sys.exit(__doc__)
    roots_file, out, report = arguments
    only = only or ['usr/include/']
    roots = []
    for line in open(roots_file):
        fields = line.split('#', 1)[0].split()
        if fields:
            roots.append((fields[0], 'objc' in fields[1:]))
    sdk = os.path.realpath(subprocess.check_output(['xcrun', '--sdk', 'macosx', '--show-sdk-path'], text=True).strip())
    notes, per_config = [], []
    for arch, mode in CONFIGS:
        files = active_lines(preprocess(sdk, arch, mode, roots), sdk)
        per_config.append({path: items_of(lines, path, notes) for path, lines in files.items()
                           if any(path.startswith(p) for p in only)})
    # Each header by itself: what it defines or includes only when it comes
    # first joins what it has among the others.
    names = []
    for files in per_config:
        for path in files:
            if path not in names:
                names.append(path)
    for name, _ in roots:
        path = 'usr/include/' + name
        if path not in names and any(path.startswith(p) for p in only) and os.path.exists(os.path.join(sdk, path)):
            names.append(path)
    extras_by_config = [{} for _ in CONFIGS]
    todo, links = list(names), {}
    objc_only = set(name for name, objc in roots if objc)
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as pool:
        while todo:
            jobs, linked = [], []
            for path in todo:
                real = os.path.relpath(os.path.realpath(os.path.join(sdk, path)), sdk)
                if '.framework/' not in path and real != path and real.startswith('usr/include/'):
                    links[path] = real
                    # What was read under this name belongs to the other.
                    for files in per_config:
                        if path in files:
                            files.setdefault(real, files.pop(path))
                    if real not in names:
                        names.append(real)
                        linked.append(real)
                    continue
                include = include_name(path)
                for index, (arch, mode) in enumerate(CONFIGS):
                    if not (mode in ('c', 'cxx') and (include in objc_only or '.framework/' in path
                                                      and path not in per_config[index])):
                        jobs.append((path, index, pool.submit(preprocess, sdk, arch, mode, [(include, False)], False)))
            found = linked
            for path, index, job in jobs:
                files = active_lines(job.result(), sdk)
                for other in files:
                    if other not in names and any(other.startswith(p) for p in only):
                        names.append(other)
                        found.append(other)
                scratch = []
                mine = items_of(files.get(path, {}), path, scratch)
                have = per_config[index].get(path)
                if have is None:
                    if mine:
                        per_config[index][path] = mine
                        extras_by_config[index][path] = set(i for i in mine if i[0] == 'define')
                    continue
                known = set(have)
                macros = set(i[1].split(' ')[1] for i in have if i[0] == 'define')
                new = [i for i in mine if i not in known and (
                    i[0] in ('include', 'fmacro', 'inline') or i[0] == 'define' and i[1].split(' ')[1] not in macros)]
                if new:
                    keep = set(new)
                    merged = merge([have, [i for i in mine if i in known or i in keep]])
                    per_config[index][path] = [item for item, _ in merged]
                    extras_by_config[index][path] = set(i for i in new if i[0] == 'define')
            todo = found
    paths = names
    for path, real in links.items():
        write_link(out, path, real)
    os.makedirs(report, exist_ok=True)
    todo_macros = todo_inlines = written = 0
    summary = []
    for path in sorted(p for p in paths if p not in links):
        sequences = [files.get(path) for files in per_config]
        present = set(i for i, s in enumerate(sequences) if s is not None)
        merged = merge(sequences)
        alone = set().union(*(extras.get(path, set()) for extras in extras_by_config))
        write_header(out, path, merged, present, alone)
        written += 1
        tree, name = place(path)
        have_macros = have_inlines = defined_in(os.path.join(out, tree, '_macros', name)) | \
            defined_in(os.path.join(out, tree, '_inlines', name))
        lines = []
        for (kind, text), where in merged:
            if kind == 'fmacro' and text.split('(')[0] not in have_macros:
                lines.append('macro   %-60s %s' % (text, condition(where, present) or ''))
                todo_macros += 1
            elif kind == 'inline':
                m = re.findall(r'([A-Za-z_$][A-Za-z0-9_$]*) \(', text)
                if not (m and any(n in have_inlines for n in m)):
                    lines.append('inline  %-60s %s' % (join(text.split(' ')), condition(where, present) or ''))
                    todo_inlines += 1
        listing = os.path.join(report, os.path.join(tree, name) + '.todo')
        if lines:
            os.makedirs(os.path.dirname(listing), exist_ok=True)
            with open(listing, 'w') as f:
                f.write('\n'.join(lines) + '\n')
            summary.append('%4d  %s' % (len(lines), os.path.join(tree, name)))
        elif os.path.exists(listing):
            os.remove(listing)
    with open(os.path.join(report, 'summary.txt'), 'w') as f:
        f.write('\n'.join(sorted(summary, reverse=True)) + '\n')
    with open(os.path.join(report, 'notes.txt'), 'w') as f:
        f.write('\n'.join(sorted(set(notes))) + '\n')
    print('%d headers written; by hand: %d macros, %d inline functions left; %d notes'
          % (written, todo_macros, todo_inlines, len(set(notes))))


if __name__ == '__main__':
    main()
