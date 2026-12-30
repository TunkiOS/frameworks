#!/usr/bin/env python3
"""Build every framework and overlay of this repository without a Mac, Xcode or
an SDK, against a sysroot, in the order they need one another.

The sysroot has to have the standard library, the base overlays, Combine,
System and Foundation already (docs/BUILDING-ON-LINUX.md). A copy of it, in the output
directory, gets the headers and module map of every framework here before
anything is compiled, then, as each is built, its Swift module and a link stub
with the symbols it exports: what is built later sees this repository's
frameworks and no others.

Frameworks use each other's symbols both ways, so each is linked twice. The
first time, right after it is compiled, only tells which symbols it exports.
Once all have a stub, each is linked again over the stubs, and a symbol that
none of them has is an error. Only what links then counts as built.

usage: build-frameworks-linux.py [--sysroot DIR] [--output DIR] [--target TRIPLE]
                                 [--jobs N] [--only NAME...] [--force]
                                 [--expected FILE] [--write-expected]

  --sysroot   default: $DARWIN_SYSROOT
  --output    default: .build/frameworks-linux. It gets Frameworks/, swift/ (the
              overlays), logs/, result.json and summary.txt. What compiled and
              didn't change since is taken from it; what failed is tried again.
  --target    default: arm64-apple-macos26.0
  --jobs      how many to compile at a time; default: the processors
  --only      these, and what they need. A framework by its name, an overlay as
              overlay:NAME
  --force     compile what didn't change too
  --expected  the list of what must build, default Scripts/frameworks-linux.txt.
              It is an error if something on it doesn't; what builds and isn't on
              it is reported
  --write-expected  write that list from this run

A framework's private module is a part of it, named NAMEPrivate.
"""
import argparse, collections, concurrent.futures, filecmp, glob, hashlib, importlib, json, os, re, shutil, subprocess, sys, threading, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'Scripts'))
stubs = importlib.import_module('sysroot-stubs')
packages = importlib.import_module('package-linux')

# The sysroot's own: built here too, but nothing else is built over the result.
BASE = {'Combine', 'CoreFoundation', 'Foundation'}
BASE_OVERLAYS = {'Darwin', 'ObjectiveC', 'CoreFoundation', 'Dispatch', 'os', 'System', 'Foundation'}
# One package, in Frameworks/SwiftUI, that Scripts/build-swiftui-linux.sh links into two libraries, as
# Scripts/build-swiftui.sh does on a Mac. Each is listed with the folders whose sources are in its library and
# are no framework of their own here.
PACKAGE = {'SwiftUICore': ('AttributeGraph', 'RenderBox'), 'SwiftUI': ()}
UIKIT = {'UIKit', 'UIKitPrivate'}
IMPORT = re.compile(r'^[ \t]*(?:(?:@\w+(?:\([^)\n]*\))?|public|internal|private|fileprivate|package)[ \t]+)*'
                    r'import[ \t]+(?:(?:struct|class|enum|protocol|func|var|let|typealias|actor)[ \t]+)?(\w+)', re.M)
INCLUDE = re.compile(r'^[ \t]*(?:#[ \t]*(?:include|import)[ \t]*<(\w+)/|@import[ \t]+(\w+))', re.M)
# What a tool says when it fails: first as compilers and linkers say it, then as others do. A line of source that a
# compiler quotes, which begins with its number and a bar, is neither.
ERROR = re.compile(r'(?:^|: )(?:fatal )?error: |^ld: |^Undefined symbols|LLVM ERROR')
MESSAGE = re.compile(r'\berror:|: not found|No such file|does not find|no such|failed: |known here|Killed|headers in')
QUOTED = re.compile(r'\s*\d*\s*\|')


def read(path):
    with open(path, errors='replace') as f:
        return f.read()


def files(directory):
    for path, folders, names in os.walk(directory):
        folders.sort()
        for name in sorted(names):
            if name != '.DS_Store' and os.path.exists(os.path.join(path, name)):
                yield os.path.join(path, name)


class Node:
    """A framework, a framework's private module, or an overlay."""

    def __init__(self, kind, name, directory):
        self.kind, self.name, self.directory = kind, name, directory
        self.module = name
        self.id = name if kind == 'framework' else 'overlay:' + name
        self.sources = [f for f in files(os.path.join(directory, 'Sources')) if f.endswith(('.swift', '.m', '.c'))]
        self.swift = [f for f in self.sources if f.endswith('.swift')]
        self.packages = self.has('PackageBuild')
        # Its Swift is no module for others. Here a framework with an OverlayOverSysroot file exports its Swift API.
        self.hidden = self.has('HidesSwiftSymbols') and not self.has('OverlayOverSysroot')
        self.hard, self.soft, self.key = set(), set(), None
        self.digest = hashlib.sha256()
        self.libraries = [line.split() for line in self.text('SystemLibraries').splitlines() if line.strip()]
        for folder, _ in self.libraries:
            for path in files(os.path.join(directory, folder)):
                self.digest.update(read(path).encode())
        for path in files(directory):
            relative = os.path.relpath(path, directory)
            if relative.split(os.sep)[0] not in ('Tests', 'Private', 'Kit', 'README.md'):
                self.digest.update(relative.encode())
                with open(path, 'rb') as f:
                    self.digest.update(f.read())

    def has(self, marker):
        return os.path.exists(os.path.join(self.directory, marker))

    def text(self, name):
        path = os.path.join(self.directory, name)
        return read(path) if os.path.exists(path) else ''

    def lines(self, name):
        return self.text(name).split()


class Build:
    def __init__(self, options):
        self.options = options
        self.output = os.path.abspath(options.output)
        self.sysroot = os.path.join(self.output, 'MacOSX.sdk')
        self.frameworks = os.path.join(self.sysroot, 'System/Library/Frameworks')
        self.swift = os.path.join(self.sysroot, 'usr/lib/swift')
        self.triple = re.sub(r'(macos)[\d.]+', r'\1', options.target)
        self.installed = dict(line.split() for line in read(os.path.join(ROOT, 'Sysroot/framework-install-names.txt')).splitlines()
                              if line and not line.startswith('#'))
        self.results = {}
        self.sharing = threading.Lock()
        self.environment = dict(
            os.environ, DARWIN_SYSROOT=self.sysroot, FRAMEWORK_TARGET=options.target, OVERLAY_TARGET=options.target,
            OVERLAY_PLATFORM='macosx', CLANG_MODULE_CACHE_PATH=os.path.join(self.output, 'module-cache'))
        for name in ('FRAMEWORK_INSTALL_NAME', 'FRAMEWORK_TARGET_VARIANT', 'FRAMEWORK_STEP', 'OVERLAY_STEP'):
            self.environment.pop(name, None)

    # What there is to build.

    def scan(self):
        self.nodes, self.headers = {}, []
        for name in sorted(os.listdir(os.path.join(ROOT, 'Frameworks'))):
            directory = os.path.join(ROOT, 'Frameworks', name)
            if os.path.isdir(os.path.join(directory, 'include')):
                self.headers.append(name)
            for each, folder in ((name, directory), (name + 'Private', os.path.join(directory, 'Private'))):
                if os.path.isdir(os.path.join(folder, 'Sources')) and not any(each in parts for parts in PACKAGE.values()):
                    self.nodes[each] = Node('framework', each, folder)
        for name, parts in PACKAGE.items():
            node = self.nodes[name]
            others = [f for part in parts for f in files(os.path.join(ROOT, 'Frameworks', part))]
            node.sources += [f for f in others if f.endswith(('.swift', '.m', '.c'))]
            for path in others + [os.path.join(ROOT, 'Frameworks/SwiftUI', f) for f in ('Package.swift', 'Package.resolved')]:
                node.digest.update(os.path.relpath(path, ROOT).encode())
                if os.path.exists(path):  # SwiftPM writes Package.resolved, which a new checkout has none of
                    with open(path, 'rb') as f:
                        node.digest.update(f.read())
        skipped = set()
        for line in read(os.path.join(ROOT, 'Scripts/overlay-skips.txt')).splitlines():
            fields = line.split('#', 1)[0].split()
            if len(fields) == 2 and fields[1] in ('*', 'macos-' + self.options.target.split('-')[0]):
                skipped.add(fields[0])
        for name in sorted(os.listdir(os.path.join(ROOT, 'Overlays'))):
            directory = os.path.join(ROOT, 'Overlays', name)
            if os.path.isdir(os.path.join(directory, 'Sources')) and name not in skipped | BASE_OVERLAYS:
                node = self.nodes['overlay:' + name] = Node('overlay', name, directory)
                node.module = (node.lines('module-name') or [name])[0]

    def view(self, module):
        """What gives a module's Swift: its overlay, or the framework itself. None, if its headers are all it has."""
        overlay = self.nodes.get('overlay:' + module)
        if overlay and overlay.module == module:
            return overlay
        node = self.nodes.get(module)
        if node and node.swift and not node.hidden and module not in BASE:
            return node
        return None

    def connect(self):
        included = {}
        for name in self.headers:
            found = set()
            for path in files(os.path.join(ROOT, 'Frameworks', name, 'include')):
                found.update(a or b for a, b in INCLUDE.findall(read(path)))
            included[name] = found - {name}

        def reach(names):
            seen, pending = set(), list(names)
            while pending:
                name = pending.pop()
                if name not in seen:
                    seen.add(name)
                    pending += included.get(name, ())
            return seen
        digests = {name: hashlib.sha256(b''.join(open(f, 'rb').read() for f in self.interface(name))).digest()
                   for name in self.headers}
        for node in self.nodes.values():
            imports, includes = set(), set()
            for path in node.sources:
                text = read(path)
                if path.endswith('.swift'):
                    imports.update(IMPORT.findall(text))
                else:
                    includes.update(a or b for a, b in INCLUDE.findall(text))
            for module in imports:
                view = self.view(module)
                if view and view is not node and module != node.module:
                    node.hard.add(view.id)
            seen = reach(imports | includes | {node.module})
            if node.swift:
                for module in seen - {node.module}:
                    view = self.view(module)
                    if view and view is not node:
                        node.soft.add(view.id)
            node.soft -= node.hard
            if node.name in PACKAGE:  # compiled without UIKit, which the SDK has none of for macOS
                imports -= UIKIT
                node.hard -= UIKIT
                node.soft -= UIKIT
            # A framework named in Dependencies is seen with its own Swift module, which has what only its parts share,
            # where others see its overlay.
            node.own = {n for n in node.lines('Dependencies') if n in self.nodes and self.nodes[n].swift
                        and not self.nodes[n].hidden and self.view(n) not in (None, self.nodes[n])}
            node.hard |= node.own
            node.links = {m for m in imports | includes | {node.module} if m in self.nodes}
            # What the packages of one are over may read any of the headers.
            for name in sorted(digests if node.packages or node.name in PACKAGE else seen):
                node.digest.update(digests.get(name, b''))
        self.untangle()

    def untangle(self):
        """Orders the nodes, leaving out what makes a circle: first an order that is only for the better."""
        while True:
            circle = self.circle()
            if not circle:
                return
            edges = list(zip(circle, circle[1:] + circle[:1]))
            a, b = next(((a, b) for a, b in edges if b in self.nodes[a].soft), edges[0])
            if b in self.nodes[a].hard:
                print('%s is compiled before %s, which it imports: they import each other' % (a, b))
            self.nodes[a].soft.discard(b)
            self.nodes[a].hard.discard(b)

    def circle(self):
        color, path = {}, []

        def visit(name):
            color[name] = 1
            path.append(name)
            for other in sorted(self.nodes[name].hard | self.nodes[name].soft):
                if color.get(other) == 1:
                    return path[path.index(other):]
                if other not in color:
                    found = visit(other)
                    if found:
                        return found
            path.pop()
            color[name] = 2
        for name in self.nodes:
            if name not in color:
                found = visit(name)
                if found:
                    return found
        return None

    # The sysroot.

    def prepare(self):
        source = os.path.abspath(self.options.sysroot)
        for path in ('usr/lib/swift/Swift.swiftmodule', 'usr/lib/swift/Foundation.swiftmodule', 'usr/lib/swift/os.swiftmodule', 'usr/lib/swift/System.swiftmodule',
                     'System/Library/Frameworks/Combine.framework/Modules/Combine.swiftmodule'):
            if not os.path.exists(os.path.join(source, path)):
                sys.exit('the sysroot %s has no %s' % (source, path))
        stamp = hashlib.sha256()
        for path in files(source):
            info = os.lstat(path)
            stamp.update(('%s %d %d\n' % (os.path.relpath(path, source), info.st_size, info.st_mtime_ns)).encode())
        # The platform's headers, wherever build-implemented-framework.sh takes them from.
        for platform in (os.environ.get('TKP_INCLUDE'), '../tunki-platform/include', '../../tunki-platform/include', '.build/platform/include'):
            if platform and os.path.isdir(os.path.join(ROOT, platform)):
                for path in files(os.path.join(ROOT, platform)):
                    with open(path, 'rb') as f:
                        stamp.update(f.read())
        self.stamp = stamp.hexdigest()
        marker = os.path.join(self.output, 'sysroot-stamp')
        # The copy has what earlier runs put there, also of a framework or overlay that is gone.
        gone = {f[:-5] for f in os.listdir(os.path.join(self.output, 'headers')) if f.endswith('.done')} - set(self.headers)
        if gone or set(self.saved) - set(self.nodes) or not os.path.exists(marker) or read(marker) != self.stamp:
            for name in ('MacOSX.sdk', 'module-cache', 'swift-resources', 'headers', 'package-modules'):
                shutil.rmtree(os.path.join(self.output, name), ignore_errors=True)
            for name in ('headers', 'package-modules'):
                os.makedirs(os.path.join(self.output, name))
            self.saved = {}
            self.save()
            shutil.copytree(source, self.sysroot, symlinks=True)
            with open(marker, 'w') as f:
                f.write(self.stamp)

    def interface(self, name):
        """The files that others see a framework by, before it is built."""
        source = os.path.join(ROOT, 'Frameworks', name)
        notes = os.path.join(source, 'ClientNotes.apinotes')
        return list(files(os.path.join(source, 'include'))) + [notes] * os.path.exists(notes)

    def install_headers(self, name):
        """Puts a framework's headers and module map in the sysroot, as its own build lays them out."""
        source = os.path.join(ROOT, 'Frameworks', name)
        digest = hashlib.sha256(read(os.path.join(ROOT, 'Scripts/build-implemented-framework.sh')).encode() +
                                str([os.path.exists(os.path.join(source, n)) for n in ('Sources', 'SystemModule')]).encode())
        for path in self.interface(name):
            with open(path, 'rb') as f:
                digest.update(path.encode() + f.read())
        marker = os.path.join(self.output, 'headers', name + '.done')
        if name in BASE or os.path.exists(marker) and read(marker) == self.stamp + digest.hexdigest():
            return
        stage = os.path.join(self.output, 'headers')
        environment = dict(self.environment, FRAMEWORK_STEP='headers', FRAMEWORK_INSTALL_NAME=name)
        result = subprocess.run(['bash', 'Scripts/build-implemented-framework.sh', name, stage], cwd=ROOT, env=environment,
                                text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if result.returncode:
            sys.exit('%s: the headers could not be laid out\n%s' % (name, result.stdout))
        new, old = os.path.join(stage, name + '.framework'), os.path.join(self.frameworks, name + '.framework')
        for part in ('Headers', 'Modules/module.modulemap'):
            a, b = os.path.join(new, part), os.path.join(old, part)
            if os.path.isdir(a):
                wanted = {os.path.relpath(f, a) for f in files(a)}
                for path in list(files(b)):
                    if os.path.relpath(path, b) not in wanted:
                        os.remove(path)
                pairs = [(os.path.join(a, f), os.path.join(b, f)) for f in wanted]
            else:
                pairs = [(a, b)]
            for x, y in pairs:
                if not os.path.exists(y) or not filecmp.cmp(x, y, shallow=False):
                    os.makedirs(os.path.dirname(y), exist_ok=True)
                    shutil.copyfile(x, y)
        shutil.rmtree(new)
        with open(marker, 'w') as f:
            f.write(self.stamp + digest.hexdigest())

    def install_name(self, node):
        if node.kind == 'overlay':
            return '/usr/lib/swift/libswift%s.dylib' % node.name
        folder = 'PrivateFrameworks' if node.has('PrivateFramework') else 'Frameworks'
        plain = node.name.endswith('Private')
        return self.installed.get(node.name) or '/System/Library/%s/%s.framework/%s%s' % (
            folder, node.name, '' if plain else 'Versions/A/', node.name)

    def write_stub(self, name, install_name, symbols, reexports=(), overlay=False):
        """A link stub where it is looked for by name, and by its install name where another re-exports it."""
        kinds = collections.defaultdict(set)
        for symbol in symbols:
            for prefix, kind in (('_OBJC_CLASS_$_', 'objc_class'), ('_OBJC_METACLASS_$_', 'objc_class'),
                                 ('_OBJC_EHTYPE_$_', 'objc_eh_type'), ('_OBJC_IVAR_$_', 'objc_ivar')):
                if symbol.startswith(prefix):
                    kinds[kind].add(symbol[len(prefix):])
                    break
            else:
                kinds['global'].add(symbol)
        entry = {'name': install_name, 'current': '1', 'compatibility': '1', 'umbrella': None}
        table = {install_name: {None: kinds}} if kinds else {}
        path = os.path.join(self.swift, 'libswift%s.tbd' % name) if overlay else \
            os.path.join(self.frameworks, name + '.framework', name + '.tbd')
        text = json.dumps({'tapi_tbd_version': 5, 'main_library': stubs.document(entry, table, list(reexports))}, indent=1) + '\n'
        os.makedirs(os.path.dirname(path), exist_ok=True)
        if not os.path.exists(path) or read(path) != text:
            with open(path + '.new', 'w') as f:
                f.write(text)
            os.replace(path + '.new', path)
        self.link_name(path, install_name)

    def link_name(self, path, install_name):
        other = os.path.join(self.sysroot, re.sub(r'\.dylib$', '', install_name).lstrip('/') + '.tbd')
        if os.path.normpath(other) != os.path.normpath(path):
            os.makedirs(os.path.dirname(other), exist_ok=True)
            if os.path.lexists(other):
                os.remove(other)
            os.symlink(os.path.relpath(path, os.path.dirname(other)), other)

    def reexports(self, node):
        return [self.nodes[n].install_name if n in self.nodes else self.installed.get(n) for n in node.lines('Reexports')
                if n in self.nodes or n in self.installed]

    # Building.

    def system_libraries(self, node):
        """Where pkg-config finds a node's C libraries as Scripts/package-linux.py gives them, linked by stubs: the
        machine's own are not Mach-O."""
        directory = os.path.join(self.output, 'machine')
        os.makedirs(os.path.join(directory, 'pkgconfig'), exist_ok=True)
        for _, name in node.libraries:
            compiler, linker = packages.machine_library(name, directory, self.triple)
            with open(os.path.join(directory, 'pkgconfig', name + '.pc'), 'w') as f:
                f.write('Name: %s\nDescription: %s\nVersion: 0\nCflags: %s\nLibs: %s\n' % (
                    name, name, ' '.join(compiler).replace('-I ', '-I'), ' '.join(linker).replace('-L ', '-L')))
        return os.pathsep.join([os.path.join(directory, 'pkgconfig')] + [p for p in [os.environ.get('PKG_CONFIG_PATH')] if p])

    def execute(self, node, step):
        """Runs a build script; gives whether it worked, and its log."""
        stage = os.path.join(self.output, 'stage', node.id.replace(':', '-'))
        environment = dict(self.environment)
        if node.kind == 'overlay':
            script = 'Scripts/build-overlay.sh'
            environment['OVERLAY_STEP'] = step
        else:
            script = 'Scripts/build-swiftui-linux.sh' if node.name in PACKAGE else 'Scripts/build-implemented-framework.sh'
            environment.update(FRAMEWORK_STEP=step, FRAMEWORK_INSTALL_NAME=node.install_name)
            if node.libraries:
                environment['PKG_CONFIG_PATH'] = self.system_libraries(node)
        if step == 'compile':
            shutil.rmtree(stage, ignore_errors=True)
            os.makedirs(stage)
            if not node.packages:  # private modules of packages make their own
                os.symlink(os.path.join(self.output, 'package-modules'), os.path.join(stage, '.package-modules'))
            for name in getattr(node, 'own', ()):
                framework = os.path.join(self.output, 'stage', name, name + '.framework')
                if self.results[name]['compiled']:
                    shutil.copytree(framework, os.path.join(stage, name + '.framework'), symlinks=True)
        else:  # linked with the stubs, as the rest
            for name in getattr(node, 'own', ()):
                shutil.rmtree(os.path.join(stage, name + '.framework'), ignore_errors=True)
        log = os.path.join(self.output, 'logs', '%s.%s.log' % (node.id.replace(':', '-'), step))
        with open(log, 'w') as f:
            result = subprocess.run(['bash', script, node.name, stage], cwd=ROOT, env=environment, stdout=f, stderr=subprocess.STDOUT)
        return result.returncode == 0, stage, log

    def first_error(self, log):
        lines = [line.strip() for line in read(log).splitlines() if not QUOTED.match(line)]
        found = [i for pattern in (ERROR, MESSAGE) for i, line in enumerate(lines) if pattern.search(line) and 'warning:' not in line]
        if not found:
            return lines[-1][:300] if lines else 'no output'
        index = found[0]
        if lines[index].startswith('Undefined symbols'):
            missing = re.findall(r'^\s*"([^"]+)", referenced', read(log), re.M)
            return 'undefined: ' + ', '.join(missing[:4]) + (' and %d more' % (len(missing) - 4) if len(missing) > 4 else '')
        return lines[index].replace(ROOT + '/', '').replace(self.output + '/', '')[:300]

    def library(self, node, stage):
        return os.path.join(stage, 'libswift%s.dylib' % node.name if node.kind == 'overlay' else '%s.framework/%s' % (node.name, node.name))

    def final(self, node):
        """Where a library that was built is put."""
        if node.kind == 'overlay':
            return os.path.join(self.output, 'swift', 'libswift%s.dylib' % node.name)
        return os.path.join(self.output, 'Frameworks', node.name + '.framework')

    def final_module(self, node):
        """Where the Swift module of an overlay that was built is put: beside its library, a folder with a module per
        target, as in the sysroot. Nothing for a framework, whose module is in its bundle."""
        if node.kind == 'overlay' and self.view(node.module) is node:
            return os.path.join(self.output, 'swift', node.module + '.swiftmodule')
        return None

    def compile(self, node):
        """Compiles one, and gives what is built after it its module and its stub."""
        started = time.time()
        scripts = ['darwin-toolchain.sh', 'build-overlay.sh' if node.kind == 'overlay' else 'build-implemented-framework.sh']
        scripts += ['package-linux.py', 'fetch-swift-crypto.sh', '../Package.swift', '../Package.resolved'] if node.packages else []
        scripts += ['build-swiftui-linux.sh', 'package-linux.py', 'swiftui-sources.sh', 'swiftui-aliases.py'] if node.name in PACKAGE else []
        key = hashlib.sha256((self.stamp + self.options.target).encode() + node.digest.digest())
        for script in scripts:
            path = os.path.join(ROOT, 'Scripts', script)
            key.update(read(path).encode() if os.path.exists(path) else b'-')
        for other in sorted(node.hard | node.soft):
            key.update((other + (self.nodes[other].key or '-') + str(self.results.get(other, {}).get('compiled'))).encode())
        key.update(json.dumps(node.install_name).encode())
        node.key = key.hexdigest()
        stage = os.path.join(self.output, 'stage', node.id.replace(':', '-'))
        saved = self.saved.get(node.id, {})
        if saved.get('key') == node.key and saved['compiled'] and not self.options.force and os.path.exists(self.library(node, stage)):
            self.results[node.id] = dict(saved, seconds=0)
            return
        module = os.path.join(self.swift, node.module + '.swiftmodule') if node.kind == 'overlay' else \
            os.path.join(self.frameworks, node.name + '.framework/Modules', node.name + '.swiftmodule')
        if node.name not in BASE and (node.kind == 'framework' or node.module == node.name):
            shutil.rmtree(module, ignore_errors=True)
        if node.name not in BASE:  # until it compiles, nothing can be linked to what it was before
            self.write_stub(node.name, node.install_name, (), self.reexports(node), node.kind == 'overlay')
        good, stage, log = self.execute(node, 'compile')
        result = {'key': node.key, 'compiled': good}
        if good and node.name not in BASE:
            listed = subprocess.run(['llvm-nm', '-gU', '-P', self.library(node, stage)], text=True, stdout=subprocess.PIPE, check=True)
            symbols = {line.split()[0] for line in listed.stdout.splitlines() if len(line.split()) > 1}
            self.write_stub(node.name, node.install_name, symbols, self.reexports(node), node.kind == 'overlay')
            built = os.path.join(ROOT, '.build/overlays', node.name, node.module + '.swiftmodule') if node.kind == 'overlay' else \
                os.path.join(stage, node.name + '.framework/Modules', node.name + '.swiftmodule', self.triple + '.swiftmodule')
            # A framework with an InterfaceOnly file is left with its textual interface alone, which is what others import.
            if not os.path.exists(built) and os.path.exists(built[:-len('.swiftmodule')] + '.swiftinterface'):
                built = built[:-len('.swiftmodule')] + '.swiftinterface'
            if os.path.exists(built) and self.view(node.module) is node:
                os.makedirs(module, exist_ok=True)
                shutil.copyfile(built, os.path.join(module, self.triple + os.path.splitext(built)[1]))
            if node.packages:
                with self.sharing:
                    self.share(os.path.join(stage, '.package-modules'))
        if not good:
            result['error'] = self.first_error(log)
        self.results[node.id] = dict(result, seconds=round(time.time() - started))

    def share(self, directory):
        """Adds the modules of packages a private module is over to those all find."""
        shared = os.path.join(self.output, 'package-modules')
        for path in list(files(directory)) + [os.path.join(p, d) for p, ds, _ in os.walk(directory) for d in ds if os.path.islink(os.path.join(p, d))]:
            target = os.path.join(shared, os.path.relpath(path, directory))
            os.makedirs(os.path.dirname(target), exist_ok=True)
            if os.path.islink(path):
                if not os.path.lexists(target):
                    os.symlink(os.readlink(path), target)
            elif not os.path.exists(target) or not filecmp.cmp(path, target, shallow=False):
                shutil.copyfile(path, target + '.new')
                os.replace(target + '.new', target)

    def link(self, node):
        result = self.results[node.id]
        good, stage, log = self.execute(node, 'link')
        result['built'] = good
        final = self.final(node)
        if good:
            result.pop('error', None)
            os.makedirs(os.path.dirname(final), exist_ok=True)
            if node.kind == 'overlay':
                shutil.copyfile(self.library(node, stage), final)
                module = os.path.join(self.swift, node.module + '.swiftmodule', self.triple + '.swiftmodule')
                if self.final_module(node) and os.path.exists(module):
                    os.makedirs(self.final_module(node), exist_ok=True)
                    shutil.copyfile(module, os.path.join(self.final_module(node), self.triple + '.swiftmodule'))
            else:
                shutil.copytree(os.path.join(stage, os.path.basename(final)), final)
        else:
            result['error'] = self.first_error(log)
            result['undefined'] = sorted(set(re.findall(r'^\s*"([^"]+)", referenced', read(log), re.M)))

    def clear(self, chosen):
        """Takes from the output what this run is to build, and what is not here any more."""
        kept = {path for node in self.nodes.values() if node.id not in chosen
                for path in (self.final(node), self.final_module(node)) if path}
        for folder in ('Frameworks', 'swift'):
            for path in glob.glob(os.path.join(self.output, folder, '*')):
                if path not in kept:
                    shutil.rmtree(path) if os.path.isdir(path) else os.remove(path)

    def save(self):
        state = {k: v for k, v in dict(self.saved, **self.results).items() if k in self.nodes and 'key' in v}
        with open(os.path.join(self.output, 'state.json.new'), 'w') as f:
            json.dump(state, f)
        os.replace(os.path.join(self.output, 'state.json.new'), os.path.join(self.output, 'state.json'))

    def selected(self):
        if not self.options.only:
            return set(self.nodes)
        chosen, pending = set(), []
        for name in self.options.only:
            if name not in self.nodes:
                sys.exit(name + ': nothing here by that name')
            pending.append(name)
        while pending:
            name = pending.pop()
            if name not in chosen:
                chosen.add(name)
                node = self.nodes[name]
                pending += node.hard | node.soft | node.links | {n for n in node.lines('Dependencies') + node.lines('Reexports') if n in self.nodes}
        return chosen

    def run(self):
        for name in ('logs', 'stage', 'package-modules', 'headers'):
            os.makedirs(os.path.join(self.output, name), exist_ok=True)
        path = os.path.join(self.output, 'state.json')
        self.saved = json.load(open(path)) if os.path.exists(path) else {}
        self.scan()
        self.prepare()
        self.connect()
        if self.options.force:  # the targets of packages too, which are kept for every output directory
            for path in glob.glob(os.path.join(ROOT, '.build/native-private/*/objects/*.json')):
                os.remove(path)
        with concurrent.futures.ThreadPoolExecutor(self.options.jobs) as pool:
            list(pool.map(self.install_headers, self.headers))
        for node in self.nodes.values():
            node.install_name = self.install_name(node)
        # Every library has a stub from the start: whether a header's module links its framework is decided
        # once, when it is first imported.
        for node in self.nodes.values():
            if node.name not in BASE:
                stub = os.path.join(self.swift, 'libswift%s.tbd' % node.name) if node.kind == 'overlay' else \
                    os.path.join(self.frameworks, node.name + '.framework', node.name + '.tbd')
                if not self.saved.get(node.id, {}).get('compiled') or not os.path.exists(stub):
                    self.write_stub(node.name, node.install_name, (), self.reexports(node), node.kind == 'overlay')
        for name, install_name in self.installed.items():
            if name not in self.nodes:
                self.write_stub(name, install_name, ())
        for name in BASE:
            stub = os.path.join(self.frameworks, name + '.framework', name + '.tbd')
            if os.path.exists(stub) and name in self.installed:
                self.link_name(stub, self.installed[name])
        chosen = self.selected()
        self.clear(chosen)
        waiting = {n: {d for d in (self.nodes[n].hard | self.nodes[n].soft) if d in chosen} for n in chosen}
        needed = collections.Counter(d for ds in waiting.values() for d in ds)
        running, count = {}, 0
        with concurrent.futures.ThreadPoolExecutor(self.options.jobs) as pool:
            while waiting or running:
                ready = sorted((n for n, d in waiting.items() if not d), key=lambda n: (-needed[n], n))
                for name in ready[:self.options.jobs - len(running)]:
                    running[pool.submit(self.compile, self.nodes[name])] = name
                    del waiting[name]
                done, _ = concurrent.futures.wait(running, return_when=concurrent.futures.FIRST_COMPLETED)
                for future in done:
                    name = running.pop(future)
                    future.result()
                    for other in waiting.values():
                        other.discard(name)
                    count += 1
                    result = self.results[name]
                    print('[%d/%d] %s: %s%s' % (count, len(chosen), name, 'compiled' if result['compiled'] else 'FAILED',
                                                '' if result['compiled'] else ': ' + result['error']), flush=True)
                self.save()
            for name in chosen:
                self.results[name]['built'] = False
            list(pool.map(lambda n: self.link(self.nodes[n]), sorted(n for n in chosen if self.results[n]['compiled'])))
        for name in chosen:
            result, seen, pending = self.results[name], set(), [name]
            while pending:
                for other in self.nodes[pending.pop()].hard:
                    if other in self.results and not self.results[other]['compiled'] and other not in seen:
                        seen.add(other)
                        pending.append(other)
            if not result['compiled'] and seen:
                result['blocked'] = sorted(seen)
        return self.report(chosen)

    def report(self, chosen):
        results = {n: {k: v for k, v in self.results[n].items() if k != 'key'} for n in sorted(chosen)}
        with open(os.path.join(self.output, 'result.json'), 'w') as f:
            json.dump(results, f, indent=1)
        built = {n for n, r in results.items() if r['built']}
        lines = []
        for title, test in (('frameworks', lambda n: self.nodes[n].kind == 'framework' and not self.is_private(n)),
                            ('private modules', self.is_private), ('overlays', lambda n: self.nodes[n].kind == 'overlay')):
            names = [n for n in results if test(n)]
            lines.append('%s: %d of %d built' % (title, len([n for n in names if n in built]), len(names)))
        for title, names in (
                ('Do not compile', [n for n, r in results.items() if not r['compiled'] and not r.get('blocked')]),
                ('Do not compile, and import something that does not', [n for n, r in results.items() if r.get('blocked')]),
                ('Compile, but do not link', [n for n, r in results.items() if r['compiled'] and not r['built']])):
            lines += ['', '%s: %d' % (title, len(names))]
            for name in names:
                result = results[name]
                lines.append('  %s: %s%s' % (name, result['error'], ' [needs %s]' % ', '.join(result['blocked']) if result.get('blocked') else ''))
        path = self.options.expected
        if self.options.write_expected:
            keep = [l for l in read(path).splitlines() if l.startswith('#')] if os.path.exists(path) else []
            with open(path, 'w') as f:
                f.write('\n'.join(keep + sorted(built)) + '\n')
        expected = {l.strip() for l in read(path).splitlines() if l.strip() and not l.startswith('#')} 
        new, gone = sorted(built - expected), sorted((expected & chosen) - built)
        unknown = sorted(expected - set(self.nodes))
        if new:
            lines += ['', 'Builds, and is not on the expected list: ' + ', '.join(new)]
        if gone:
            lines += ['', 'ON THE EXPECTED LIST, AND DOES NOT BUILD: ' + ', '.join(gone)]
        if unknown:
            lines += ['', 'On the expected list, and not here: ' + ', '.join(unknown)]
        text = '\n'.join(lines) + '\n'
        with open(os.path.join(self.output, 'summary.txt'), 'w') as f:
            f.write(text)
        print('\n' + text, end='')
        return 1 if gone or unknown else 0

    def is_private(self, name):
        return self.nodes[name].directory.endswith(os.sep + 'Private')


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--sysroot', default=os.environ.get('DARWIN_SYSROOT'))
    parser.add_argument('--output', default=os.path.join(ROOT, '.build/frameworks-linux'))
    parser.add_argument('--target', default='arm64-apple-macos26.0')
    parser.add_argument('--jobs', type=int, default=os.cpu_count() or 2)
    parser.add_argument('--only', nargs='+', default=[])
    parser.add_argument('--force', action='store_true')
    parser.add_argument('--expected', default=os.path.join(ROOT, 'Scripts/frameworks-linux.txt'))
    parser.add_argument('--write-expected', action='store_true')
    options = parser.parse_args()
    if not options.sysroot:
        sys.exit('set DARWIN_SYSROOT, or give --sysroot')
    if not options.write_expected and not os.path.isfile(options.expected):
        sys.exit('%s: no such list of what must build' % options.expected)
    sys.setrecursionlimit(5000)
    sys.exit(Build(options).run())


if __name__ == '__main__':
    main()
