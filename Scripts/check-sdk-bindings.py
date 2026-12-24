#!/usr/bin/env python3
"""Check, on a Mac, a library built on Linux against the Darwin sysroot: for
each symbol it binds to a library (Mach-O binds by library, not by name
alone), does the macOS SDK's stub of that library, or of one it re-exports,
export the symbol? One that does not would not be found when the library
loads on a Mac. A library the SDK has no stub for is reported too.

Only the stubs' lists of exported names are read.

usage: check-sdk-bindings.py BINARY...
"""
import os, re, subprocess, sys
SDK = subprocess.check_output(['xcrun', '--sdk', 'macosx', '--show-sdk-path'], text=True).strip()

def stub(install):
    if '.framework/' in install:
        path = SDK + install.split('.framework/')[0] + '.framework/' + os.path.basename(install) + '.tbd'
    else:
        path = SDK + re.sub(r'\.dylib$', '', install) + '.tbd'
    return path if os.path.exists(path) else None

cache = {}
def exports(install, seen=()):
    """Symbols the stub of `install` exports, with what it re-exports."""
    if install in cache: return cache[install]
    path = stub(install)
    if not path: cache[install] = None; return None
    text = open(path).read()
    names = set(re.findall(r"[\s\[,'\"]((?:_|\$ld)[^\s,'\"\]]*)", text))
    for cls in re.findall(r'objc-classes:\s*\[([^\]]*)\]', text):
        for c in re.findall(r"[^\s,'\"]+", cls):
            names.update(('_OBJC_CLASS_$_' + c, '_OBJC_METACLASS_$_' + c))
    for block in re.findall(r'reexported-libraries:(.*?)(?:\n[a-z-]+:|\Z)', text, re.S):
        for lib in re.findall(r"'(/[^']+)'|\"(/[^\"]+)\"|(/[^\s,\]]+)", block):
            lib = next(x for x in lib if x)
            if lib not in seen and lib != install:
                more = exports(lib, seen + (install,))
                if more: names |= more
    cache[install] = names
    return names

bad = 0
for binary in sys.argv[1:]:
    libs = [l.split()[0] for l in subprocess.check_output(['otool', '-L', binary], text=True).splitlines()[2:]]
    by_leaf = {re.sub(r'\..*', '', os.path.basename(l)): l for l in libs}
    counts = {}
    for line in subprocess.check_output(['nm', '-m', '-u', binary], text=True).splitlines():
        m = re.search(r'external (\S+) \(from (\S+)\)', line)
        if not m: continue
        symbol, leaf = m.groups()
        install = by_leaf.get(leaf)
        names = exports(install) if install else None
        state = 'no stub' if names is None else ('ok' if symbol in names else 'MISSING')
        counts[(leaf, state)] = counts.get((leaf, state), 0) + 1
        if state != 'ok':
            bad += 1
            if counts[(leaf, state)] <= 6: print(f'  {state}: {symbol} from {leaf}')
    print(os.path.basename(binary), {f'{k[0]} {k[1]}': v for k, v in sorted(counts.items())})
sys.exit(1 if bad else 0)
