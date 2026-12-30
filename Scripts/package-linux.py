#!/usr/bin/env python3
"""Build a Swift module of this repository's package, and the packages it is
over, for a Darwin target on Linux.

SwiftPM resolves and fetches the packages, as on a Mac, but can't build them
for a Darwin target against the sysroot. This reads their manifests and
compiles each target they give the module, with the settings SwiftPM would,
for release: Scripts/build-implemented-framework.sh runs it for a framework
with a PackageBuild file.

usage: package-linux.py MODULE --target TRIPLE --sdk SYSROOT --scratch DIR --output DIR
                        [--step compile|link] [--package DIR] [--modules DIR]...

The output directory gets MODULE/lib<MODULE>.dylib and MODULE/Modules, with
the Swift module of each target; what several modules share is compiled once.
A target is compiled again when a file it was compiled from is another one: a
source, or a header or module of its package, of another or of the sysroot, as
the compilers list them. "compile" leaves the library's missing symbols to be looked for when it runs;
"link" links what is compiled already and allows none. With --package, the
module is one of the package in that directory, and what is compiled is not
linked: MODULE/targets.json has the objects of each target, in the order of
their dependencies. --modules names a directory of Swift modules that those of
the sysroot's frameworks need, and the sysroot does not have.

A C library of the machine that a package finds with pkg-config gives its
headers here. What links to it links the copy Homebrew installs on a Mac,
through a stub written from the symbols of the machine's own.
"""
import argparse, fcntl, functools, hashlib, importlib, json, os, re, shutil, subprocess, sys, threading

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'Scripts'))

# Headers to take from a C library's include directory, when that directory
# also has the machine's own C library, and the formula and name of the
# library on a Mac.
MACHINE = {
    'fontconfig': (['fontconfig'], 'fontconfig', 'libfontconfig.1'),
    'freetype2': ([], 'freetype', 'libfreetype.6'),
    'harfbuzz': ([], 'harfbuzz', 'libharfbuzz.0'),
    'libimobiledevice-1.0': (['libimobiledevice'], 'libimobiledevice', 'libimobiledevice-1.0.6'),
    'libplist-2.0': (['plist'], 'libplist', 'libplist-2.0.4'),
}
HEADERS = ('.h', '.hh', '.hpp', '.inc', '.def', '.modulemap', '.apinotes')
FFMPEG = ['libavcodec', 'libavfilter', 'libavformat', 'libavutil', 'libswresample', 'libswscale']
for name in FFMPEG:
    MACHINE[name] = (FFMPEG, 'ffmpeg', name)  # named by the machine's version of it


def run(command, **options):
    result = subprocess.run(command, text=True, stdout=subprocess.PIPE, **options)
    if result.returncode:
        sys.exit('failed: ' + ' '.join(command)[:2000])
    return result.stdout


def locked(path):
    """Held by one build at a time, until it is closed."""
    lock = open(path, 'w')
    fcntl.flock(lock, fcntl.LOCK_EX)
    return lock


def contents(path):
    """A digest of a file, or nothing if it is gone."""
    return contents_at(path, stamp_of(path)) if os.path.isfile(path) else ''


@functools.lru_cache(None)
def contents_at(path, stamp):
    with open(path, 'rb') as f:
        return hashlib.sha256(f.read()).hexdigest()


def stamp_of(path):
    info = os.stat(path)
    return info.st_size, info.st_mtime_ns


def listed(path):
    """The files a compiler's dependency file names."""
    with open(path, errors='surrogateescape') as f:
        text = f.read().replace('\\\n', ' ').split('\n', 1)[0]
    words = re.findall(r'(?:\\.|[^\\\s])+', text)
    return {re.sub(r'\\(.)', r'\1', word).replace('$$', '$') for word in words[words.index(':') + 1 if ':' in words else 1:]}


def unchanged(files):
    """Whether files are as they were when a target was compiled. Only one with another date is read."""
    for path, (size, date, digest) in files.items():
        if not os.path.isfile(path):
            return False
        if stamp_of(path) != (size, date) and contents(path) != digest:
            return False
    return True


def tool(kind, arguments):
    """A compiler of Scripts/darwin-toolchain.sh."""
    script = '. Scripts/darwin-toolchain.sh; darwin_%s macosx "$@"' % kind
    result = subprocess.run(['bash', '-c', script, kind] + arguments, cwd=ROOT, stdout=sys.stderr)
    if result.returncode:
        sys.exit('%s failed' % kind)


def machine_library(name, maps, triple):
    """The compiler's and linker's flags for a C library of the machine."""
    headers, formula, library = MACHINE.get(name) or sys.exit(name + ': not a library known here')
    config = lambda *a: run(['pkg-config'] + list(a) + [name]).split()
    flags = []
    for flag in config('--cflags'):
        if not flag.startswith('-I') or not headers:
            flags.append(flag)
    if headers:
        links = os.path.join(maps, 'include')
        os.makedirs(links, exist_ok=True)
        directory = config('--variable=includedir')[0]
        for header in headers:
            link = os.path.join(links, header)
            # Another process may be making the same one.
            try:
                os.symlink(os.path.join(directory, header), link)
            except FileExistsError:
                pass
        flags += ['-I', links]
    stubs = os.path.join(maps, 'lib')
    stub = os.path.join(stubs, library.split('.')[0] + '.tbd')
    base = re.sub(r'\.\d+$', '', library)
    if name in ('libimobiledevice-1.0', 'libplist-2.0'):
        stub = os.path.join(stubs, base + '.tbd')
    if not os.path.exists(stub):
        os.makedirs(stubs, exist_ok=True)
        directory = config('--variable=libdir')[0]
        real = next(p for p in (os.path.join(directory, base + e) for e in ('.so', '.dylib')) if os.path.exists(p))
        shared = real.endswith('.so')
        if library == name:
            version = re.search(r'\.(?:so\.)?(\d+)[.\d]*(?:\.dylib)?$', os.path.realpath(real))
            library += '.' + version.group(1)
        listed = run(['llvm-nm', '-D', '--defined-only', '-P', real] if shared else
                     ['llvm-nm', '-gU', '-P', '--arch=arm64', real])
        names = {line.split()[0] for line in listed.splitlines() if len(line.split()) > 1}
        names = {'_' + n.split('@')[0] for n in names} if shared else names
        prefix = '/opt/homebrew' if triple.startswith('arm64') else '/usr/local'
        # Renamed once whole, for a process that reads it meanwhile.
        partial = '%s.%d.%d' % (stub, os.getpid(), threading.get_ident())
        importlib.import_module('sysroot-stubs').write(partial, None, {'tapi_tbd_version': 5, 'main_library': {
            'target_info': [{'target': t} for t in ('arm64-macos', 'x86_64-macos')],
            'install_names': [{'name': '%s/opt/%s/lib/%s.dylib' % (prefix, formula, library)}],
            'exported_symbols': [{'data': {'global': sorted(names)}}]}})
        os.replace(partial, stub)
    linker = ['-L', stubs, '-l' + os.path.basename(stub)[3:-4]]
    if name == 'libimobiledevice-1.0':  # which gives its callers property lists
        other = machine_library('libplist-2.0', maps, triple)
        flags, linker = flags + [f for f in other[0] if f not in flags], linker + other[1]
    if name in FFMPEG and name != 'libavutil':  # which every other one of them is over, and whose functions callers use
        linker += machine_library('libavutil', maps, triple)[1]
    return flags, linker


class Packages:
    """The resolved packages: their manifests, and the traits each has on."""

    def __init__(self, scratch, root):
        self.scratch, self.root = scratch, root
        environment = {k: v for k, v in os.environ.items()
                       if not k.startswith('FRAMEWORKS_WITHOUT_') and not k.startswith('DARWIN_')}
        crypto = ''
        if root == ROOT:
            crypto = run([os.path.join(ROOT, 'Scripts/fetch-swift-crypto.sh')], env=environment).strip()
            environment['FRAMEWORKS_SWIFT_CRYPTO'] = crypto
        self.environment = environment
        path = os.path.join(scratch, 'manifests.json')
        saved = json.load(open(path)) if os.path.exists(path) else {}
        if saved.get('stamp') != self.stamp(crypto):
            saved = self.load()
            saved['stamp'] = self.stamp(crypto)  # with the versions just resolved
            with open(path, 'w') as f:
                json.dump(saved, f)
        self.manifests, self.paths = saved['manifests'], saved['paths']
        self.traits, self.visited = {}, set()
        self.enable('', ['default'])

    def stamp(self, crypto):
        """What the manifests depend on. This repository's lists some of its folders."""
        found = [crypto] + [contents(os.path.join(self.root, name)) for name in ('Package.swift', 'Package.resolved')]
        if self.root == ROOT:
            frameworks = os.path.join(ROOT, 'Frameworks')
            for name in sorted(os.listdir(frameworks)):
                for folder in ('', 'Private', 'Sources', 'Sources32'):
                    directory = os.path.join(frameworks, name, folder)
                    if os.path.isdir(directory):
                        found += [directory] + sorted(os.listdir(directory))
        return hashlib.sha256(json.dumps(found).encode()).hexdigest()

    def swift(self, package, *arguments):
        return run(['swift', 'package', '--package-path', package, '--manifest-cache', 'none'] + list(arguments),
                   env=self.environment)

    def load(self):
        scratch = ['--scratch-path', self.scratch]
        self.swift(self.root, *scratch, 'resolve')
        paths = {}

        def visit(node):
            for each in node['dependencies']:
                paths[each['identity']] = each['path']
                visit(each)
        visit(json.loads(self.swift(self.root, *scratch, 'show-dependencies', '--format', 'json')))
        manifests = {'': json.loads(self.swift(self.root, *scratch, 'dump-package'))}
        for identity, path in paths.items():
            manifests[identity] = json.loads(self.swift(path, '--scratch-path', os.path.join(self.scratch, 'dump'), 'dump-package'))
        return {'manifests': manifests, 'paths': dict(paths, **{'': self.root})}

    def enable(self, package, names):
        """Turns traits of a package on, with those they turn on, and what it asks of its dependencies."""
        manifest = self.manifests[package]
        declared = {t['name']: t.get('enabledTraits', []) for t in manifest.get('traits', [])}
        active = self.traits.setdefault(package, set())
        pending, changed = list(names), package not in self.visited
        while pending:
            name = pending.pop()
            if name in active or (name != 'default' and name not in declared):
                continue
            active.add(name)
            changed = True
            pending += declared.get(name, [])
        if not changed:
            return
        self.visited.add(package)
        for dependency in manifest['dependencies']:
            (each,), = dependency.values()
            identity = each['identity']
            if identity not in self.manifests:
                continue
            wanted = [t['name'] for t in each.get('traits', [{'name': 'default'}])
                      if self.applies(package, t.get('condition'))]
            self.enable(identity, wanted)

    def applies(self, package, condition):
        if not condition:
            return True
        platforms = condition.get('platformNames') or []
        if platforms and 'macos' not in platforms:
            return False
        if condition.get('config') not in (None, 'release'):
            return False
        traits = condition.get('traits') or []
        return not traits or bool(self.traits.get(package, set()) & set(traits))

    def target(self, package, name):
        return next((t for t in self.manifests[package]['targets'] if t['name'] == name), None)

    def product(self, package, identity, name):
        """The targets of a product a package depends on."""
        wanted = [d for (d,), in (each.values() for each in self.manifests[package]['dependencies'])]
        known = [d['identity'] for d in wanted if d['identity'] in self.manifests]
        named = [i for i in known if identity and identity.lower() in (i, self.manifests[i]['name'].lower())]
        for each in named or known:
            for product in self.manifests[each]['products']:
                if product['name'] == name:
                    return [(each, t) for t in product['targets']]
        sys.exit('no product %s of %s' % (name, identity))

    def dependencies(self, package, name):
        for dependency in self.target(package, name)['dependencies']:
            (kind, value), = dependency.items()
            if not self.applies(package, value[-1]):
                continue
            if kind == 'product':
                yield from self.product(package, value[1], value[0])
            elif self.target(package, value[0]):
                yield package, value[0]
            else:
                yield from self.product(package, None, value[0])

    def order(self, package, name, seen=None):
        """The target and all it is over, each after its dependencies. What a macro is over is for this machine."""
        seen = {} if seen is None else seen
        if (package, name) not in seen:
            seen[package, name] = None
            for each in self.dependencies(package, name) if self.target(package, name)['type'] != 'macro' else ():
                self.order(*each, seen)
            seen[package, name] = seen.pop((package, name))
        return list(seen)


class Builder:
    def __init__(self, packages, target, sdk, output, searched=()):
        self.packages, self.triple, self.sdk, self.output, self.searched = packages, target, sdk, output, list(searched)
        self.modules, self.objects, self.maps = (os.path.join(output, d) for d in ('modules', 'objects', 'maps'))
        for directory in (self.modules, self.objects, self.maps):
            os.makedirs(directory, exist_ok=True)

    def directory(self, package, target):
        root = self.packages.paths[package]
        for path in [target['path']] if target.get('path') else [d + '/' + target['name'] for d in ('Sources', 'Source', 'src', 'srcs')]:
            if os.path.isdir(os.path.join(root, path)):
                return os.path.normpath(os.path.join(root, path))
        sys.exit('no sources of ' + target['name'])

    def sources(self, directory, target, suffixes):
        excluded = [os.path.normpath(os.path.join(directory, e)) for e in target.get('exclude', [])]
        roots = [os.path.normpath(os.path.join(directory, s)) for s in target.get('sources') or ['.']]
        found = []
        for root in roots:
            if os.path.isfile(root):
                found.append(root)
            for path, folders, files in os.walk(root):
                folders[:] = sorted(f for f in folders if os.path.join(path, f) not in excluded)
                found += [os.path.join(path, f) for f in files]
        return sorted(f for f in set(found) if f.endswith(suffixes) and f not in excluded)

    def settings(self, package, target, directory):
        """The compilers' and the linker's flags of a target's settings."""
        flags = {'swift': [], 'c': [], 'cxx': [], 'linker': []}
        version = self.packages.manifests[package]
        major = int(version['toolsVersion']['_version'].split('.')[0])
        language = (version.get('swiftLanguageVersions') or [str(6 if major >= 6 else 5)])[-1]
        for setting in target.get('settings', []):
            if not self.packages.applies(package, setting.get('condition')):
                continue
            (kind, value), = setting['kind'].items()
            value = list(value.values()) if isinstance(value, dict) else [value]
            into = flags[setting['tool']]
            if kind == 'define':
                into.append('-D' + value[0])
            elif kind == 'swiftLanguageMode':
                language = str(value[0])
            elif kind == 'enableUpcomingFeature':
                into += ['-enable-upcoming-feature', value[0]]
            elif kind == 'enableExperimentalFeature':
                into += ['-enable-experimental-feature', value[0]]
            elif kind == 'defaultIsolation':
                into += ['-default-isolation', value[0]]
            elif kind == 'strictMemorySafety':
                into.append('-strict-memory-safety')
            elif kind == 'unsafeFlags':
                # Only Xcode's compiler has this one for C, where it picks another allocator entry point.
                into += [f for f in value[0] if setting['tool'] != 'c' or f != '-ftyped-memory-operations']
            elif kind == 'headerSearchPath':
                into += ['-I', os.path.normpath(os.path.join(directory, value[0]))]
            elif kind == 'linkedLibrary':
                into.append('-l' + value[0])
            elif kind == 'linkedFramework':
                into += ['-framework', value[0]]
            elif kind != 'treatWarning':
                sys.exit('%s has a setting not known here: %s' % (target['name'], kind))
        for trait in self.packages.traits.get(package, ()):
            if trait != 'default':
                flags['swift'].append('-D' + trait.replace('-', '_'))
        flags['swift'] += ['-swift-version', re.sub(r'\.0$', '', language)]
        return flags

    def headers(self, package, name):
        """The flags for importing a C target: its headers' directory and module map."""
        target = self.packages.target(package, name)
        directory = self.directory(package, target)
        if target['type'] == 'system':
            compiler, linker = machine_library(target['pkgConfig'], self.maps, self.triple) if target.get('pkgConfig') else ([], [])
            return ['-I', directory] + compiler, ['-fmodule-map-file=' + os.path.join(directory, 'module.modulemap')], linker
        include = os.path.join(directory, target.get('publicHeadersPath') or 'include')
        module_map = os.path.join(include, 'module.modulemap')
        if not os.path.exists(module_map):
            umbrella = next((p for p in (os.path.join(include, name + '.h'), os.path.join(include, name, name + '.h'))
                             if os.path.exists(p)), None)
            module_map = os.path.join(self.maps, name + '.modulemap')
            text = 'module %s {\n    umbrella %s"%s"\n    export *\n}\n' % (name, 'header ' if umbrella else '', umbrella or include)
            if not os.path.exists(module_map) or open(module_map).read() != text:
                with open(module_map, 'w') as f:
                    f.write(text)
        return ['-I', include], ['-fmodule-map-file=' + module_map], []

    def macro(self, package, name):
        """The plugin a macro is expanded with, a program of this machine. SwiftPM builds it, in a package of
        its own: the one it comes from may want others, for its tests, when it isn't a dependency."""
        target = self.packages.target(package, name)
        root = os.path.join(self.packages.scratch, 'macros', name)
        os.makedirs(os.path.join(root, 'Sources'), exist_ok=True)
        sources = os.path.join(root, 'Sources', name)
        if not os.path.lexists(sources):
            os.symlink(self.directory(package, target), sources)
        products, others = [], set()
        for dependency in target['dependencies']:
            (kind, value), = dependency.items()
            each = self.packages.product(package, value[1] if kind == 'product' else None, value[0])[0][0]
            others.add(self.packages.paths[each])
            products.append('.product(name: "%s", package: "%s")' % (value[0], os.path.basename(self.packages.paths[each])))
        # With the target's own settings, the language mode among them: its sources are written for those.
        flags = self.settings(package, target, self.directory(package, target))['swift']
        mode = flags[flags.index('-swift-version') + 1].split('.')[0]
        flags = flags[:flags.index('-swift-version')] + flags[flags.index('-swift-version') + 2:]
        settings = ['.swiftLanguageMode(.v%s)' % mode] + (['.unsafeFlags(%s)' % json.dumps(flags)] if flags else [])
        with open(os.path.join(root, 'Package.swift'), 'w') as f:
            f.write('// swift-tools-version: 6.1\nimport CompilerPluginSupport\nimport PackageDescription\n\n'
                    'let package = Package(name: "%s", platforms: [.macOS(.v13)],\n    dependencies: [%s],\n'
                    '    targets: [.macro(name: "%s", dependencies: [%s], swiftSettings: [%s])])\n'
                    % (name, ', '.join('.package(path: "%s")' % o for o in sorted(others)), name, ', '.join(products),
                       ', '.join(settings)))
        flags = ['--package-path', root, '--scratch-path', os.path.join(self.packages.scratch, 'macros', 'build')]
        lock = locked(os.path.join(self.packages.scratch, 'macros', 'lock'))
        environment = {k: v for k, v in self.packages.environment.items() if k != 'CLANG_MODULE_CACHE_PATH'}
        subprocess.run(['swift', 'build'] + flags, env=environment, stdout=sys.stderr, check=True)
        directory = run(['swift', 'build'] + flags + ['--show-bin-path'], env=environment).strip()
        lock.close()
        return next(p for p in (os.path.join(directory, name + e) for e in ('-tool', '')) if os.path.isfile(p))

    def generated(self, package, name):
        """The Swift that the build tool plugins of a target write. SwiftPM runs them, when it builds the
        target for this machine."""
        scratch = os.path.join(self.packages.scratch, 'plugins')
        root = self.packages.paths[package]
        environment = {k: v for k, v in self.packages.environment.items() if k != 'CLANG_MODULE_CACHE_PATH'}
        with locked(os.path.join(self.packages.scratch, 'plugins.lock')):
            subprocess.run(['swift', 'build', '--build-system', 'native', '--package-path', root, '--scratch-path', scratch,
                            '--target', name], env=environment, stdout=sys.stderr, check=True)
        found = []
        for path, _, files in os.walk(os.path.join(scratch, 'plugins', 'outputs', package, name)):
            found += [os.path.join(path, f) for f in files if f.endswith('.swift')]
        return sorted(found) or sys.exit('the plugins of %s wrote nothing' % name)

    def compile(self, package, name):
        """Compiles a target, unless it is already; returns what linking it takes."""
        with locked(os.path.join(self.objects, name + '.lock')):
            return self.compile_once(package, name)

    def compile_once(self, package, name):
        target = self.packages.target(package, name)
        directory = self.directory(package, target)
        state = os.path.join(self.objects, name + '.json')
        flags = self.settings(package, target, directory)
        swift = self.sources(directory, target, ('.swift',)) if target['type'] != 'system' else []
        clang = self.sources(directory, target, ('.c', '.cc', '.cpp', '.m', '.mm', '.S')) if target['type'] != 'system' else []
        if target.get('pluginUsages'):
            swift += self.generated(package, name)
        linker = list(flags['linker'])
        arguments, plugins, includes = [], [], []
        below = self.packages.order(package, name)[:-1]
        for each in below:
            other = self.packages.target(*each)
            if other['type'] == 'macro':
                plugins.append(each)
                continue
            if self.is_swift(*each):
                continue
            search, module, link = self.headers(*each)
            includes += search
            arguments += [f for flag in search + module for f in ('-Xcc', flag)]
            linker += link
        files = swift + clang + self.interfaces(package, target)
        for each in below:
            other = self.packages.target(*each)
            files += self.interfaces(each[0], other) if other['type'] != 'macro' else \
                self.sources(self.directory(each[0], other), other, ('.swift',))
            files.append(os.path.join(self.modules, each[1] + '.swiftmodule'))
        stamp = hashlib.sha256(json.dumps([
            self.triple, self.sdk, flags, includes, arguments, linker, self.searched, self.surroundings(),
            [(path, contents(path)) for path in files]]).encode()).hexdigest()
        saved = json.load(open(state)) if os.path.exists(state) else {}
        if saved.get('stamp') == stamp and all(map(os.path.exists, saved['objects'])) and unchanged(saved['files']):
            return saved
        if saved:  # its objects are about to be written over
            os.remove(state)
        objects, lists = [], []
        print('compiling %s, %d files' % (name, len(swift + clang)), file=sys.stderr, flush=True)
        if swift:
            for each in plugins:
                arguments += ['-load-plugin-executable', '%s#%s' % (self.macro(*each), each[1])]
            identity = package or 'frameworks'
            objects.append(os.path.join(self.objects, name + '.swift.o'))
            lists.append(os.path.join(self.objects, name + '.d'))
            compatibility = ['-disable-autolinking-runtime-compatibility'] if self.triple.startswith('arm64-') else []
            tool('swiftc', ['-target', self.triple, '-sdk', self.sdk, '-module-name', name, '-parse-as-library',
                            '-O', '-wmo', '-DSWIFT_PACKAGE', '-package-name', re.sub(r'\W', '_', identity)] + compatibility +
                 flags['swift'] + [f for directory in [self.modules] + self.searched for f in ('-I', directory)] + arguments +
                 ['-emit-module', '-emit-module-path', os.path.join(self.modules, name + '.swiftmodule')] +
                 # A module built for library evolution has an interface that others can import without its own imports.
                 (['-emit-module-interface-path', os.path.join(self.modules, name + '.swiftinterface')]
                  if '-enable-library-evolution' in flags['swift'] else []) + [
                  '-emit-dependencies', '-track-system-dependencies', '-c'] + swift + ['-o', objects[0]])
        if clang:
            own = [] if swift else self.headers(package, name)[0]
            standard = self.packages.manifests[package]
            for path in clang:
                relative = os.path.relpath(path, directory).replace(os.sep, '_')
                objects.append(os.path.join(self.objects, '%s_%s.o' % (name, relative)))
                lists.append(objects[-1][:-2] + '.d')
                plus = path.endswith(('.cc', '.cpp', '.mm'))
                level = standard.get('cxxLanguageStandard' if plus else 'cLanguageStandard')
                # Xcode's compiler takes the system's enumeration macros in C++; others say they are an error.
                library = ['-Wno-elaborated-enum-base', '-nostdinc++', '-isystem', os.path.join(self.sdk, 'usr/include/c++/v1')] if plus else []
                # A target's own headers are read as text where its sources include them, not as its module.
                tool('clangxx' if plus else 'clang',
                     ['-target', self.triple, '-isysroot', self.sdk, '-O2', '-fblocks', '-DSWIFT_PACKAGE=1', '-w',
                      '-fmodule-name=' + re.sub(r'\W', '_', name)] +
                     (['-std=' + level] if level and not path.endswith('.S') else []) + library +
                     (['-fobjc-arc'] if path.endswith(('.m', '.mm')) else []) +
                     flags['cxx' if plus else 'c'] + own + includes + ['-MD', '-MF', lists[-1], '-c', path, '-o', objects[-1]])
            if any(p.endswith(('.cc', '.cpp', '.mm')) for p in clang):
                linker.append('-lc++')
        known = set().union(*map(listed, lists)) - set(files) if lists else ()
        saved = {'stamp': stamp, 'objects': objects, 'linker': linker,
                 'files': {path: [*stamp_of(path), contents(path)] for path in sorted(known) if os.path.isfile(path)}}
        with open(state, 'w') as f:
            json.dump(saved, f)
        return saved

    def interfaces(self, package, target):
        """The headers and module maps of a target of a package, whether they are read or not: one that is new can
        be found first."""
        directory = self.directory(package, target)
        found = [os.path.join(path, f) for path, _, files in os.walk(directory) for f in files if f.endswith(HEADERS)]
        return sorted(f for f in found if os.path.exists(f))

    @functools.lru_cache(None)
    def surroundings(self):
        """What a compile depends on that no dependency file lists: the compilers and how they are called, and
        which modules there are to look for."""
        tools = [os.path.realpath(shutil.which(name) or name) for name in ('swiftc', 'clang')]
        return [(path, os.path.isfile(path) and stamp_of(path)) for path in tools] + [
            contents(os.path.join(ROOT, 'Scripts', name)) for name in ('darwin-toolchain.sh', 'package-linux.py')] + [
            sorted(os.listdir(os.path.join(self.sdk, folder))) for folder in ('usr/include', 'System/Library/Frameworks')]

    def is_swift(self, package, name):
        target = self.packages.target(package, name)
        return target['type'] != 'system' and bool(self.sources(self.directory(package, target), target, ('.swift',)))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('module')
    for option in ('target', 'sdk', 'scratch', 'output'):
        parser.add_argument('--' + option, required=True)
    parser.add_argument('--step', choices=('', 'compile', 'link'), default='')
    parser.add_argument('--package', default=ROOT)
    parser.add_argument('--modules', action='append', default=[])
    options = parser.parse_args()
    scratch, output = os.path.abspath(options.scratch), os.path.abspath(options.output)
    os.makedirs(os.path.join(scratch, 'macros'), exist_ok=True)
    os.makedirs(output, exist_ok=True)
    with locked(os.path.join(scratch, 'lock')):
        packages = Packages(scratch, os.path.abspath(options.package))
    if not packages.target('', options.module):
        sys.exit('Package.swift has no target ' + options.module)
    builder = Builder(packages, options.target, os.path.abspath(options.sdk), output, map(os.path.abspath, options.modules))
    order = [each for each in packages.order('', options.module) if packages.target(*each)['type'] != 'macro']
    parts = [builder.compile(*each) for each in order]
    result = os.path.join(output, options.module)
    if packages.root != ROOT:
        os.makedirs(result, exist_ok=True)
        with open(os.path.join(result, 'targets.json'), 'w') as f:
            json.dump([{'name': name, 'objects': part['objects']} for (_, name), part in zip(order, parts)], f, indent=1)
        return
    shutil.rmtree(result, ignore_errors=True)
    os.makedirs(os.path.join(result, 'Modules'))
    for _, name in order:
        module = os.path.join(builder.modules, name + '.swiftmodule')
        if os.path.exists(module):
            shutil.copy(module, os.path.join(result, 'Modules'))
    objects = [o for part in parts for o in part['objects']]
    linker = []
    for part in parts:
        flags = part['linker']
        pairs = [flags[i:i + 2] if flags[i] in ('-framework', '-L') else [flags[i]]
                 for i in range(len(flags)) if not i or flags[i - 1] not in ('-framework', '-L')]
        linker += [f for pair in pairs if pair not in [linker[i:i + len(pair)] for i in range(len(linker))] for f in pair]
    missing = ['-Xlinker', '-undefined', '-Xlinker', 'dynamic_lookup'] if options.step == 'compile' else []
    listed = os.path.join(result, 'objects.txt')
    with open(listed, 'w') as f:
        f.write('\n'.join(objects[:-1]) + '\n')
    library = os.path.join(result, 'lib%s.dylib' % options.module)
    # Linked with its last name, it keeps the linker's signature when the framework's build gives it that name again.
    name = os.environ.get('FRAMEWORK_INSTALL_NAME') if options.step != 'compile' else None  # which can't have missing symbols with it
    linker += ['-Xlinker', '-headerpad_max_install_names'] + (['-Xlinker', '-install_name', '-Xlinker', name] if name else [])
    # The machine's libraries aren't in the dyld shared cache, so neither is what links to them.
    if os.path.join(builder.maps, 'lib') in linker:
        linker += ['-Xlinker', '-not_for_dyld_shared_cache']
    tool('swiftc', ['-target', options.target, '-sdk', builder.sdk, '-emit-library', '-module-name', options.module] + missing +
         [objects[-1]] + linker + ['-Xlinker', '-dead_strip', '-o', library] +
         (['-Xlinker', '-filelist', '-Xlinker', listed] if objects[:-1] else []))


if __name__ == '__main__':
    main()
