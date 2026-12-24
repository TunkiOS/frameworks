#!/bin/bash
# Assembles a Darwin sysroot for building this repository's frameworks on
# Linux, without Xcode or Apple's SDK.
#
# The sysroot comes from PureDarwin (https://github.com/PureDarwin/PureDarwin),
# built with Nix in the nixos/nix image: its open-source SDK (headers and .tbd
# stubs) and the libSystem, libobjc, libc++, CoreFoundation and Foundation it
# builds. It is a build input, like Xcode's SDK on a Mac, and nothing from it
# is committed. The clang module maps for Darwin, MachO, os, ObjectiveC,
# Dispatch, CoreFoundation and Foundation are written here, with the few
# headers and stub exports of macOS's that PureDarwin lacks (Scripts/sysroot).
# The Swift side (the runtime and the Darwin, ObjectiveC, Dispatch, os and
# Foundation overlays) is this repository's, built against the sysroot
# afterwards.
#
# Usage: Scripts/darwin-sysroot.sh [arm64|x86_64] [output directory]
#   default: arm64, .build/darwin-sysroot
#   PUREDARWIN_FLAKE  the flake's git URL (default git+https://github.com/TunkiOS/Darwin, a PureDarwin fork)
#   PUREDARWIN_REV    its commit (default: the one pinned below)
#   NIX_IMAGE         the image Nix runs in (default nixos/nix:latest)
# The result is <output directory>/MacOSX.sdk; set DARWIN_SYSROOT to it.
set -eu
cd "$(dirname "$0")/.."

arch=${1:-arm64}
out=${2:-.build/darwin-sysroot}
case $arch in
    arm64) pd_set=arm64 ;;
    x86_64) pd_set=x86_64 ;;
    *) echo "usage: $0 [arm64|x86_64] [output directory]" >&2; exit 1 ;;
esac
flake=${PUREDARWIN_FLAKE:-git+https://github.com/TunkiOS/Darwin}
rev=${PUREDARWIN_REV:-a6e6fc8e2697ebd60a7375d6f8809d509ee7b299}
image=${NIX_IMAGE:-nixos/nix:latest}
# PureDarwin's flake reads inputs from its git submodules (its linker needs
# external/corecrypto), which a github: reference leaves out.
ref="$flake?submodules=1&rev=$rev"
# Nix evaluates for the machine Docker runs on.
case $(uname -m) in
    arm64 | aarch64) system=aarch64-linux ;;
    *) system=x86_64-linux ;;
esac

# The packages, by their attribute in the flake's legacyPackages.
attributes=(
    "toolchain.apple-sdk"
    "pd.$pd_set.libSystem"
    "pd.$pd_set.libobjc"
    "pd.$pd_set.libcxxDylib"
    "pd.$pd_set.libcxxabiDylib"
    "pd.$pd_set.corefoundation"
    "pd.$pd_set.foundation"
)
installables=()
for attribute in "${attributes[@]}"; do installables+=("$ref#legacyPackages.$system.$attribute"); done

mkdir -p "$out"
out=$(cd "$out" && pwd)
work=$out/.nix
rm -rf "$work"
mkdir -p "$work"
# PureDarwin's binary cache holds most of what is built. The store lives
# only as long as the container: CI caches the assembled sysroot instead.
# On Linux the files belong to whoever runs the container, so they are
# handed back to this script's user.
# The libraries that take exports from Scripts/sysroot/exports, by file name.
# A library that one of them re-exports there is one PureDarwin does not
# build: its stub is written below instead. CoreFoundation and Foundation,
# the frameworks there, are always linked through stubs, made below.
stubbed=$(awk '/^#/ || !NF || $1 ~ "^/System/Library/Frameworks/" { next } $2 == "reexport" { new[$3] = 1 } { library[$1] = 1 }
    END { for (l in library) if (!(l in new)) { n = l; sub(".*/", "", n); print n } }' Scripts/sysroot/exports | sort -u | tr '\n' ' ')
docker run --rm -e OWNER="$(id -u):$(id -g)" -e FLAKE="$ref" -e STUBBED="$stubbed" -v "$work:/work" "$image" sh -euc '
    nix() { command nix --extra-experimental-features "nix-command flakes" \
        --option extra-substituters https://hydra.lab004.dev \
        --option extra-trusted-public-keys hydra.lab004.dev-1:gPXVaEarmWgIFDuqmpf+9gXetBCC9jxzkZg+CZ8cC+M= "$@"; }
    nix build --no-link --print-out-paths --fallback "$@" > /work/paths
    # Copy each result out of the store so it outlives the container. Links
    # within a result are kept (some point back at their own folder); a link
    # into another store path is replaced by a copy of what it points at.
    i=0
    while read -r path; do
        mkdir -p /work/$i && cp -a "$path"/. /work/$i/
        find /work/$i -type l | while read -r link; do
            target=$(readlink "$link")
            case $target in
            /nix/store/*) rm "$link" && cp -rL "$target" "$link" ;;
            esac
        done
        i=$((i + 1))
    done < /work/paths
    chmod -R u+w /work
    # Link stubs for CoreFoundation, Foundation and the libraries in
    # $STUBBED, from their exports, by LLVM'"'"'s llvm-readtapi from the
    # nixpkgs PureDarwin builds with.
    llvm=$(nix build --no-link --print-out-paths --inputs-from "$FLAKE" nixpkgs#llvm | head -n 1)
    for dylib in /work/5/usr/lib/libCoreFoundation.dylib /work/6/usr/lib/libFoundation.dylib; do
        "$llvm/bin/llvm-readtapi" --stubify "$dylib"
    done
    for name in $STUBBED; do
        found=$(find /work/1 /work/2 /work/3 /work/4 -name "$name" \( -type f -o -type l \))
        [ -n "$found" ] || { echo "PureDarwin built no $name" >&2; exit 1; }
        for dylib in $found; do "$llvm/bin/llvm-readtapi" --stubify "$dylib"; done
    done
    chown -R "$OWNER" /work
' sh "${installables[@]}"

root=$out/MacOSX.sdk
rm -rf "$root"
sdk_dir=$work/0/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk
[ -d "$sdk_dir" ] || sdk_dir=$work/0
cp -R "$sdk_dir" "$root"
chmod -R u+w "$root"
mkdir -p "$root/usr/lib" "$root/System/Library/Frameworks"
# Copies a result's directory over the sysroot's. A link of the SDK's where
# a file of the result lands is removed first, rather than written through.
merge() { # <from> <to>
    [ -d "$1" ] || return 0
    (cd "$1" && find . ! -type d) | while read -r file; do
        if [ -L "$2/$file" ]; then rm -f "$2/$file"; fi
    done
    mkdir -p "$2"
    cp -R "$1/." "$2/"
}
# The libraries: a real dylib replaces the SDK's stub of it.
for i in 1 2 3 4; do
    merge "$work/$i/usr/lib" "$root/usr/lib"
    merge "$work/$i/usr/include" "$root/usr/include"
done
# A library that takes exports from Scripts/sysroot/exports is linked
# through its stub instead, below.
find "$root/usr/lib" -name '*.dylib' | while read -r dylib; do
    case " $stubbed " in
    *" $(basename "$dylib") "*) rm -f "$dylib" ;;
    *) rm -f "${dylib%.dylib}.tbd" ;;
    esac
done
[ ! -e "$root/usr/lib/libSystem.B.dylib" ] || { rm -f "$root/usr/lib/libSystem.tbd"; ln -sf libSystem.B.dylib "$root/usr/lib/libSystem.dylib"; }
# libSystem linked through its stub, when it takes exports: -lSystem finds the stub.
[ ! -e "$root/usr/lib/libSystem.B.tbd" ] || {
    rm -f "$root/usr/lib/libSystem.tbd" "$root/usr/lib/libSystem.dylib"; ln -sf libSystem.B.tbd "$root/usr/lib/libSystem.tbd"; }
# So is any other library linked through its stub: the name -l finds, a link
# to the library that is gone, becomes a link to the stub.
find "$root/usr/lib" -name '*.dylib' -type l | while read -r link; do
    [ ! -e "$link" ] || continue
    stub=$(readlink "$link"); stub=${stub%.dylib}.tbd
    [ -e "$(dirname "$link")/$stub" ] || continue
    rm -f "$link"; ln -sf "$stub" "${link%.dylib}.tbd"
done
# The frameworks, with their headers.
for i in 5 6; do
    for framework in "$work/$i"/System/Library/Frameworks/*.framework; do
        [ -d "$framework" ] || continue
        rm -rf "$root/System/Library/Frameworks/$(basename "$framework")"
        cp -R "$framework" "$root/System/Library/Frameworks/"
    done
    merge "$work/$i/usr/lib" "$root/usr/lib"
    merge "$work/$i/usr/include" "$root/usr/include"
done
frameworks=$root/System/Library/Frameworks
# PureDarwin installs CoreFoundation and Foundation as /usr/lib libraries,
# where macOS has them as frameworks. The sysroot has each as a framework
# whose link stub carries macOS's install name, so that what links it loads
# the framework on a Mac; the libraries themselves are left out.
for name in CoreFoundation Foundation; do
    case $name in
    CoreFoundation) version=A ;;
    Foundation) version=C ;;
    esac
    bundle=$frameworks/$name.framework
    stub=$root/usr/lib/lib$name.tbd
    [ -f "$stub" ] || { echo "PureDarwin built no lib$name.dylib" >&2; exit 1; }
    mkdir -p "$bundle"
    rm -rf "$bundle/$name" "$bundle/Versions"/*/"$name"
    if [ ! -d "$bundle/Headers" ] && [ -d "$root/usr/include/$name" ]; then
        ln -sfn "../../../../usr/include/$name" "$bundle/Headers"
    fi
    sed -e "s|/usr/lib/libCoreFoundation.dylib|/System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation|g" \
        -e "s|/usr/lib/libFoundation.dylib|/System/Library/Frameworks/Foundation.framework/Versions/C/Foundation|g" \
        "$stub" > "$bundle/$name.tbd"
    grep -q "Versions/$version/$name" "$bundle/$name.tbd" || { echo "$name's stub has no install name" >&2; exit 1; }
    rm -f "$stub" "$root/usr/lib/lib$name.dylib"
done
chmod -R u+w "$root"

# The exports macOS's libraries have and these lack, added to their stubs
# (TBD v5, as llvm-readtapi writes them). A library PureDarwin does not
# build at all (a reexport line names it) gets a stub of ours, for the
# re-exporting library's targets, which that library's stub re-exports, as
# libSystem re-exports its parts on macOS: what links to it binds through
# the umbrella, as against Xcode's SDK.
# An export these have and macOS's library lacks (a hidden line) is taken out
# of the stub: left in, a symbol binds to that library when it is linked
# before the one that has it on macOS, and is not found there on a Mac.
python3 - "$root" Scripts/sysroot/exports <<'PY'
import json, os, sys
root, listing = sys.argv[1:]
places = {'function': ('text', 'global'), 'data': ('data', 'global'), 'objc_class': ('data', 'objc_class')}
wanted, reexports = {}, {}
for line in open(listing):
    fields = line.split('#', 1)[0].split()
    if fields:
        name, kind, symbol = fields
        if kind == 'reexport':
            reexports.setdefault(name, []).append(symbol)
        else:
            wanted.setdefault(name, []).append((kind, symbol))

def stub_of(name):
    if name.startswith('/System/Library/Frameworks/'):
        framework = name.split('/')[4]
        return os.path.join(root, 'System/Library/Frameworks', framework, framework[:-len('.framework')] + '.tbd')
    return root + os.path.splitext(name)[0] + '.tbd'

def load(name):
    stub = stub_of(name)
    with open(stub) as f:
        tbd = json.load(f)
    if name not in (n['name'] for n in tbd['main_library']['install_names']):
        sys.exit(f'{stub}: not the stub of {name}')
    return tbd

def save(name, tbd):
    # Replaced, not written through: the SDK's copy may be a link.
    stub = stub_of(name)
    if os.path.lexists(stub):
        os.remove(stub)
    with open(stub, 'w') as f:
        json.dump(tbd, f, indent=2)

for umbrella, libraries in reexports.items():
    tbd = load(umbrella)
    main = tbd['main_library']
    entries = main.setdefault('reexported_libraries', [])
    listed = [n for entry in entries for n in entry.get('names', [])]
    # libSystem.B.dylib's umbrella name is System.
    parent = os.path.basename(umbrella).split('.')[0].removeprefix('lib')
    # PureDarwin builds none of these, so a stub already there is the SDK's
    # (its own format, for its own targets): ours replaces it.
    for library in libraries:
        save(library, {'tapi_tbd_version': 5, 'main_library': {
            'target_info': main['target_info'],
            'install_names': [{'name': library}],
            'parent_umbrellas': [{'umbrella': parent}],
            'exported_symbols': [{}]}})
        if library not in listed:
            entries.append({'names': [library]})
    save(umbrella, tbd)

for name, symbols in wanted.items():
    tbd = load(name)
    exports = tbd['main_library'].setdefault('exported_symbols', [{}])[0]
    for kind, symbol in symbols:
        if kind == 'hidden':
            for entry in tbd['main_library'].get('exported_symbols', []):
                for group in ('text', 'data'):
                    for names in entry.get(group, {}).values():
                        if symbol in names:
                            names.remove(symbol)
            continue
        group, key = places[kind]
        names = exports.setdefault(group, {}).setdefault(key, [])
        if symbol not in names:
            names.append(symbol)
            names.sort()
    save(name, tbd)
PY

# Clang module maps, written for this sysroot. A map the SDK already has is kept.
write_map() { # <file> <contents>
    [ -f "$1" ] && return
    mkdir -p "$(dirname "$1")"
    printf '%s\n' "$2" > "$1"
}
# Foundation, with the Swift names the macOS SDK gives its declarations, in
# API notes (made by Scripts/foundation-apinotes.py), and what Swift needs
# that PureDarwin's headers lack, in a header of ours that the module map
# below names. Headers is a link to usr/include/Foundation; clang reads a
# framework module's API notes from its Headers directory, link or not.
# A few of PureDarwin's declarations take the macOS SDK's forms
# (Scripts/foundation-headers.py says which), as the API notes expect.
foundation_headers=$frameworks/Foundation.framework/Headers
if [ -f "$foundation_headers/Foundation.h" ]; then
    for file in Foundation.apinotes _Foundation_sysroot_additions.h; do
        rm -f "$foundation_headers/$file"
        cp "Scripts/sysroot/$file" "$foundation_headers/"
    done
    python3 Scripts/foundation-headers.py "$foundation_headers"
fi
# CoreFoundation's module starts from a header of ours that includes
# MacTypes.h first: CFBase.h then takes Boolean from it, which Swift sees as
# Bool, rather than declaring its own, which Swift sees as UInt8.
# Foundation's has the sysroot's additions as a header of its own.
for name in CoreFoundation Foundation; do
    [ -f "$frameworks/$name.framework/Headers/$name.h" ] || continue
    umbrella=$name.h headers=
    if [ "$name" = CoreFoundation ] && [ -f "$root/usr/include/MacTypes.h" ]; then
        umbrella=_CoreFoundationSysroot.h
        printf '%s\n' "/* CoreFoundation with MacTypes.h's Boolean, as Swift expects it. */" \
            "#include <MacTypes.h>" "#include <CoreFoundation/CoreFoundation.h>" \
            > "$frameworks/$name.framework/Headers/$umbrella"
    fi
    if [ "$name" = Foundation ] && [ -f "$foundation_headers/_Foundation_sysroot_additions.h" ]; then
        headers='    header "_Foundation_sysroot_additions.h"
'
    fi
    write_map "$frameworks/$name.framework/Modules/module.modulemap" "framework module $name [extern_c] [system] {
    umbrella header \"$umbrella\"
${headers}    export *
    module * { export * }
}"
done
# Headers the macOS SDK has and PureDarwin's lacks, of ours, for what is
# built here: os/signpost.h, for the functions PureDarwin's libsystem_trace
# has (the os overlay's signposts), and removefile.h, for Foundation's
# FileManager. Each declares only what that code uses; a header the SDK
# already has is kept. With them, the API notes that give the os module's
# declarations their Swift names (OSLog, OSLogType, OSSignpostType).
add_header() { # <file in Scripts/sysroot> <path in usr/include>
    [ -f "$root/usr/include/$2" ] && return
    mkdir -p "$(dirname "$root/usr/include/$2")"
    cp "Scripts/sysroot/$1" "$root/usr/include/$2"
}
if [ -f "$root/usr/include/os/log.h" ]; then
    add_header os_signpost.h os/signpost.h
    add_header os.apinotes os.apinotes
    # PureDarwin's os/log.h is xnu's. Three of its declarations take the
    # macOS SDK's forms: os_log by OS_OBJECT_DECL_SWIFT, so that Swift sees
    # a class (OSLog) rather than only a protocol; OS_LOG_DISABLED as the
    # address of _os_log_disabled, not NULL; and os_log_type_enabled, which
    # it lacks (OSLog.isEnabled(type:) in Swift). Each is left alone where
    # the header already has it.
    python3 - "$root/usr/include/os/log.h" <<'PY'
import os, re, sys
path = sys.argv[1]
text = original = open(path).read()
def patch(old, new, what):
    global text
    if text.count(old) != 1:
        sys.exit(f'{path}: no {what} to patch')
    text = text.replace(old, new)
if 'OS_OBJECT_DECL_SWIFT(os_log)' not in text:
    patch('#if OS_OBJECT_USE_OBJC\nOS_OBJECT_DECL(os_log);\n#else\n',
          '#if OS_OBJECT_SWIFT3 && OS_OBJECT_USE_OBJC\nOS_OBJECT_DECL_SWIFT(os_log);\n'
          '#elif OS_OBJECT_USE_OBJC\nOS_OBJECT_DECL(os_log);\n#else\n', 'os_log declaration')
if not re.search(r'\b_os_log_disabled\b', text):
    patch('#define OS_LOG_DISABLED NULL\n',
          '#define OS_LOG_DISABLED OS_OBJECT_GLOBAL_OBJECT(os_log_t, _os_log_disabled)\n'
          'OS_EXPORT\nstruct os_log_s _os_log_disabled;\n', 'OS_LOG_DISABLED')
if not re.search(r'\bos_log_type_enabled\s*\(', text):
    end = text.rfind('__END_DECLS')
    if end < 0:
        sys.exit(f'{path}: no __END_DECLS to add os_log_type_enabled before')
    text = (text[:end] + 'OS_EXPORT OS_NOTHROW OS_WARN_RESULT OS_PURE\nbool\n'
            'os_log_type_enabled(os_log_t oslog, os_log_type_t type);\n\n' + text[end:])
if text != original:
    print(f'{path}: patched to the macOS SDK\'s declaration forms')
    # Replaced, not written through: the SDK's copy may be a link.
    os.remove(path)
    with open(path, 'w') as f:
        f.write(text)
PY
fi
add_header removefile.h removefile.h
# The C library as the module Darwin, which Swift's standard library and the
# Darwin overlay import: the C library's headers together as Darwin.C, since
# one header uses types another declares without including it, with
# tgmath.h as Darwin.C.tgmath, the os headers as Darwin.os (os/lock.h
# is Darwin.os.lock) and sysdir.h as Darwin.sysdir. libkern's headers stay
# out: they bring in MacTypes.h, whose Duration would hide Swift's.
#
# Beside it, as in the macOS SDK, the modules that Foundation and the os
# overlay import by name: MachO (MachO.dyld), os (os.lock, os.log,
# os.signpost, os.workgroup), and os_object and os_workgroup, which own
# os/object.h and the workgroup headers for os and Dispatch alike.
if [ -f "$root/usr/include/stdio.h" ]; then
    [ -f "$root/usr/include/module.modulemap" ] && echo "keeping the SDK's usr/include/module.modulemap"
    # Swift imports Darwin.C.tgmath for the math functions; a C library
    # without the header gets one that offers math.h's.
    [ -f "$root/usr/include/tgmath.h" ] || printf '%s\n' \
        "/* C's type-generic math, as Swift sees it: the functions of math.h. */" \
        "#include <math.h>" > "$root/usr/include/tgmath.h"
    # Typed allocation (malloc_type_malloc and the rest), which macOS's
    # libsystem_malloc exports and swift-foundation's Data storage calls.
    # PureDarwin's libsystem_malloc exports the functions, but its malloc
    # headers do not declare them: a header of ours does, in Darwin.C.
    grep -qs malloc_type_id_t "$root/usr/include/malloc/malloc.h" "$root/usr/include/malloc/_malloc.h" ||
        add_header _malloc_type.h malloc/_malloc_type.h
    submodules=
    for header in assert.h complex.h ctype.h errno.h fenv.h inttypes.h locale.h math.h setjmp.h \
                  signal.h stdio.h stdlib.h string.h strings.h time.h wchar.h wctype.h xlocale.h \
                  dirent.h dlfcn.h execinfo.h fcntl.h fnmatch.h glob.h grp.h libgen.h netdb.h poll.h \
                  pthread.h pwd.h sched.h semaphore.h spawn.h termios.h unistd.h utime.h \
                  arpa/inet.h netinet/in.h malloc/malloc.h malloc/_malloc_type.h mach/mach.h mach/mach_time.h mach-o/dyld.h \
                  sys/types.h sys/stat.h sys/time.h sys/mman.h sys/socket.h sys/sysctl.h sys/ioctl.h \
                  sys/wait.h sys/uio.h sys/resource.h sys/param.h sys/select.h sys/un.h sys/utsname.h \
                  sys/event.h sys/file.h sys/mount.h sys/attr.h sys/errno.h \
                  copyfile.h removefile.h fts.h crt_externs.h uuid/uuid.h \
                  sys/clonefile.h sys/acl.h sys/xattr.h sys/quota.h; do
        [ -f "$root/usr/include/$header" ] || continue
        submodules="$submodules        header \"$header\"
"
    done
    submodules="$submodules        module tgmath {
            header \"tgmath.h\"
            export *
        }
"
    os=
    for header in lock.h; do
        [ -f "$root/usr/include/os/$header" ] || continue
        os="$os        module ${header%.h} {
            header \"os/$header\"
            export *
        }
"
    done
    sysdir=
    [ -f "$root/usr/include/sysdir.h" ] && sysdir="    explicit module sysdir {
        header \"sysdir.h\"
        export *
    }
"
    # The modules newer SDKs split the C library into, which the Darwin
    # overlay imports by name (_DarwinFoundation1._math, Darwin.Mach.message),
    # and the others that name a header another module owns (MachO.dyld,
    # os.lock), each a header of ours that includes it: importing one
    # imports its owner, and a header stays in one module only.
    wrappers=$root/usr/include/_DarwinModules
    mkdir -p "$wrappers"
    wrap() { # <name> <header>
        printf '%s\n' "/* <$2>, which another module owns, for the module that names it. */" "#include <$2>" > "$wrappers/$1.h"
        echo "header \"_DarwinModules/$1.h\" export *"
    }
    machos=
    [ -f "$root/usr/include/mach-o/dyld.h" ] && machos="module MachO [system] [extern_c] {
    module dyld { $(wrap mach_o_dyld mach-o/dyld.h) }
    export *
}
"
    # os's log and signpost are explicit, as in the macOS SDK: importing os
    # alone leaves them out.
    oses=
    [ -f "$root/usr/include/os/lock.h" ] && oses="$oses    module lock { $(wrap os_lock os/lock.h) }
"
    # An os/lock.h older than the unfair lock's options gets their type from
    # a header of ours, in os.lock, where the os overlay looks for it.
    if [ -f "$root/usr/include/os/lock.h" ] && ! grep -q os_unfair_lock_flags "$root/usr/include/os/lock.h"; then
        echo "os/lock.h has no os_unfair_lock_flags_t: adding Scripts/sysroot/_os_lock_sysroot_additions.h"
        cp Scripts/sysroot/_os_lock_sysroot_additions.h "$wrappers/"
        echo '#include "_os_lock_sysroot_additions.h"' >> "$wrappers/os_lock.h"
    fi
    for header in log signpost; do
        [ -f "$root/usr/include/os/$header.h" ] && oses="$oses    explicit module $header {
        header \"os/$header.h\"
        export *
    }
"
    done
    [ -f "$root/usr/include/os/workgroup.h" ] && oses="$oses    module workgroup { $(wrap os_workgroup os/workgroup.h) }
"
    [ -n "$oses" ] && oses="module os [system] [extern_c] {
$oses    export *
}
"
    [ -f "$root/usr/include/os/object.h" ] && oses="${oses}module os_object [system] [extern_c] {
    header \"os/object.h\"
    export *
}
"
    [ -f "$root/usr/include/os/workgroup.h" ] && oses="${oses}module os_workgroup [system] [extern_c] {
    header \"os/workgroup.h\"
    export *
}
"
    # MacTypes.h for OSStatus and the rest. Its Duration is __Duration in
    # Swift, by API notes, so that it does not hide Swift's own.
    mactypes= notes=
    if [ -f "$root/usr/include/MacTypes.h" ]; then
        mactypes="    module MacTypes {
        header \"MacTypes.h\"
        export *
    }
"
        notes="Typedefs:
- Name: Duration
  SwiftPrivate: true
"
    fi
    # The clock ids are enumerators (_CLOCK_REALTIME), each with a macro of
    # its plain name, which Swift does not import: the API notes give the
    # enumerators those names, as the macOS SDK's do.
    clocks=
    for clock in REALTIME MONOTONIC MONOTONIC_RAW MONOTONIC_RAW_APPROX UPTIME_RAW UPTIME_RAW_APPROX \
                 PROCESS_CPUTIME_ID THREAD_CPUTIME_ID; do
        grep -qs "^#define CLOCK_$clock _CLOCK_$clock\$" "$root/usr/include/_time.h" "$root/usr/include/time.h" || continue
        clocks="$clocks- Name: _CLOCK_$clock
  SwiftName: CLOCK_$clock
"
    done
    [ -n "$clocks" ] && notes="${notes}Enumerators:
$clocks"
    [ -n "$notes" ] && write_map "$root/usr/include/Darwin.apinotes" "---
Name: Darwin
${notes%
}"
    # ObjectiveC and Dispatch, whose maps are in objc/ and dispatch/ below,
    # where clang looking a module up by name would not find them.
    externs=
    [ -d "$root/usr/include/objc" ] && externs="extern module ObjectiveC \"objc/module.modulemap\"
"
    [ -f "$root/usr/include/dispatch/dispatch.h" ] && externs="${externs}extern module Dispatch \"dispatch/module.modulemap\"
"
    write_map "$root/usr/include/module.modulemap" "module Darwin [system] [extern_c] {
    module C {
$submodules        export *
    }
$mactypes    module os {
$os        export *
    }
    module Mach {
        module message { $(wrap mach_message mach/mach.h) }
        export *
    }
$sysdir    export *
}
${machos}${oses}module _DarwinFoundation1 [system] [extern_c] {
    module _errno { $(wrap errno errno.h) }
    module _math { $(wrap math math.h) }
    export *
}
module _DarwinFoundation2 [system] [extern_c] {
    module _stdio { $(wrap stdio stdio.h) }
    module _time { $(wrap time time.h) }
    module sys_time {
        module timeval { $(wrap sys_time sys/time.h) }
        export *
    }
    export *
}
module _DarwinFoundation3 [system] [extern_c] {
    module _signal { $(wrap signal signal.h) }
    module unistd { $(wrap unistd unistd.h) }
    export *
}
$externs"
fi
if [ -d "$root/usr/include/objc" ]; then
    headers=
    for header in objc.h runtime.h message.h NSObjCRuntime.h NSObject.h objc-exception.h objc-sync.h objc-api.h; do
        [ -f "$root/usr/include/objc/$header" ] && headers="$headers    header \"$header\"
"
    done
    write_map "$root/usr/include/objc/module.modulemap" "module ObjectiveC [system] [extern_c] {
$headers    export *
}"
    # The Swift names and nullability the macOS SDK gives the module's
    # declarations (NSObject's -init never nil, -description a String), in
    # API notes made by Scripts/objc-apinotes.py. Clang reads a module's API
    # notes from its map's directory, here objc/; a sysroot with the SDK's
    # own, beside its ObjectiveC.modulemap in usr/include, keeps those.
    if [ ! -f "$root/usr/include/ObjectiveC.apinotes" ] && [ -f "$root/usr/include/objc/NSObject.h" ]; then
        cp Scripts/sysroot/ObjectiveC.apinotes "$root/usr/include/objc/ObjectiveC.apinotes"
    fi
fi
# Dispatch, with the Swift names the macOS SDK gives its declarations, in
# API notes (made by Scripts/dispatch-apinotes.py), and what Swift needs
# that these headers lack: the typed queue initializers, in a header of
# ours, and the serial-executor class that serial queues descend from.
if [ -f "$root/usr/include/dispatch/dispatch.h" ]; then
    dispatch=$root/usr/include/dispatch
    cp Scripts/sysroot/Dispatch.apinotes Scripts/sysroot/_dispatch_sysroot_additions.h "$dispatch/"
    if ! grep -q dispatch_queue_serial_executor "$dispatch/queue.h"; then
        sed 's/^DISPATCH_DECL_SUBCLASS(dispatch_queue_serial, dispatch_queue);$/DISPATCH_DECL_SUBCLASS(dispatch_queue_serial_executor, dispatch_queue);\
DISPATCH_DECL_SUBCLASS(dispatch_queue_serial, dispatch_queue_serial_executor);/' "$dispatch/queue.h" > "$dispatch/queue.h.new"
        grep -q dispatch_queue_serial_executor "$dispatch/queue.h.new" || { echo "dispatch/queue.h: no serial queue declaration to patch" >&2; exit 1; }
        mv "$dispatch/queue.h.new" "$dispatch/queue.h"
    fi
    write_map "$dispatch/module.modulemap" "module Dispatch [system] [extern_c] {
    umbrella header \"dispatch.h\"
    header \"_dispatch_sysroot_additions.h\"
    export *
}"
fi

# What the Swift driver and clang read for the SDK's version. Both ignore the
# file without a VersionMap (macOS's versions against Mac Catalyst's).
version=26.5
cat > "$root/SDKSettings.json" <<JSON
{"CanonicalName":"macosx$version","DisplayName":"Darwin sysroot $version","Version":"$version","MaximumDeploymentTarget":"$version.99","DefaultDeploymentTarget":"15.0","VersionMap":{"macOS_iOSMac":{"15.0":"18.0"},"iOSMac_macOS":{"18.0":"15.0"}},"SupportedTargets":{"macosx":{"Archs":["$arch"],"DefaultDeploymentTarget":"15.0","MinimumDeploymentTarget":"10.13","MaximumDeploymentTarget":"$version.99","PlatformFamilyName":"macOS","LLVMTargetTripleSys":"macos","LLVMTargetTripleVendor":"apple"}}}
JSON
# The same keys as a property list, which Swift's own CMake build looks for.
cat > "$root/SDKSettings.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CanonicalName</key><string>macosx$version</string>
	<key>DisplayName</key><string>Darwin sysroot $version</string>
	<key>Version</key><string>$version</string>
	<key>MaximumDeploymentTarget</key><string>$version.99</string>
	<key>DefaultDeploymentTarget</key><string>15.0</string>
</dict>
</plist>
PLIST

{
    echo "PureDarwin $ref"
    echo "system $system"
    paste -d ' ' <(printf '%s\n' "${attributes[@]}") "$work/paths"
} > "$out/SOURCE"
rm -rf "$work"
echo "$root"
