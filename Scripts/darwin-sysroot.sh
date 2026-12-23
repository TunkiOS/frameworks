#!/bin/bash
# Assembles a Darwin sysroot for building this repository's frameworks on
# Linux, without Xcode or Apple's SDK.
#
# The sysroot comes from PureDarwin (https://github.com/PureDarwin/PureDarwin),
# built with Nix in the nixos/nix image: its open-source SDK (headers and .tbd
# stubs) and the libSystem, libobjc, libc++, CoreFoundation and Foundation it
# builds. It is a build input, like Xcode's SDK on a Mac, and nothing from it
# is committed. The clang module maps for ObjectiveC, Dispatch, CoreFoundation
# and Foundation are written here. The Swift side (the runtime and the
# Darwin, ObjectiveC, Dispatch and Foundation overlays) is this repository's,
# built against the sysroot afterwards.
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
stubbed=$(awk '!/^#/ && NF { n = $1; sub(".*/", "", n); print n }' Scripts/sysroot/exports | sort -u | tr '\n' ' ')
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
        found=$(find /work/1 /work/2 /work/3 /work/4 -name "$name" -type f)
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
# The libraries: a real dylib replaces the SDK's stub of it.
for i in 1 2 3 4; do
    [ -d "$work/$i/usr/lib" ] && cp -R "$work/$i/usr/lib/." "$root/usr/lib/"
    [ -d "$work/$i/usr/include" ] && cp -R "$work/$i/usr/include/." "$root/usr/include/"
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
# The frameworks, with their headers.
for i in 5 6; do
    for framework in "$work/$i"/System/Library/Frameworks/*.framework; do
        [ -d "$framework" ] || continue
        rm -rf "$root/System/Library/Frameworks/$(basename "$framework")"
        cp -R "$framework" "$root/System/Library/Frameworks/"
    done
    [ -d "$work/$i/usr/lib" ] && cp -R "$work/$i/usr/lib/." "$root/usr/lib/"
    [ -d "$work/$i/usr/include" ] && cp -R "$work/$i/usr/include/." "$root/usr/include/"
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
# (TBD v5, as llvm-readtapi writes them).
python3 - "$root" Scripts/sysroot/exports <<'PY'
import json, os, sys
root, listing = sys.argv[1:]
places = {'function': ('text', 'global'), 'data': ('data', 'global'), 'objc_class': ('data', 'objc_class')}
wanted = {}
for line in open(listing):
    fields = line.split('#', 1)[0].split()
    if fields:
        name, kind, symbol = fields
        wanted.setdefault(name, []).append((kind, symbol))
for name, symbols in wanted.items():
    if name.startswith('/System/Library/Frameworks/'):
        framework = name.split('/')[4]
        stub = os.path.join(root, 'System/Library/Frameworks', framework, framework[:-len('.framework')] + '.tbd')
    else:
        stub = root + os.path.splitext(name)[0] + '.tbd'
    with open(stub) as f:
        tbd = json.load(f)
    library = tbd['main_library']
    if name not in (n['name'] for n in library['install_names']):
        sys.exit(f'{stub}: not the stub of {name}')
    exports = library.setdefault('exported_symbols', [{}])[0]
    for kind, symbol in symbols:
        group, key = places[kind]
        names = exports.setdefault(group, {}).setdefault(key, [])
        if symbol not in names:
            names.append(symbol)
            names.sort()
    with open(stub, 'w') as f:
        json.dump(tbd, f, indent=2)
PY

# Clang module maps, written for this sysroot. A map the SDK already has is kept.
write_map() { # <file> <contents>
    [ -f "$1" ] && return
    mkdir -p "$(dirname "$1")"
    printf '%s\n' "$2" > "$1"
}
# CoreFoundation's module starts from a header of ours that includes
# MacTypes.h first: CFBase.h then takes Boolean from it, which Swift sees as
# Bool, rather than declaring its own, which Swift sees as UInt8.
for name in CoreFoundation Foundation; do
    [ -f "$frameworks/$name.framework/Headers/$name.h" ] || continue
    umbrella=$name.h
    if [ "$name" = CoreFoundation ] && [ -f "$root/usr/include/MacTypes.h" ]; then
        umbrella=_CoreFoundationSysroot.h
        printf '%s\n' "/* CoreFoundation with MacTypes.h's Boolean, as Swift expects it. */" \
            "#include <MacTypes.h>" "#include <CoreFoundation/CoreFoundation.h>" \
            > "$frameworks/$name.framework/Headers/$umbrella"
    fi
    write_map "$frameworks/$name.framework/Modules/module.modulemap" "framework module $name [extern_c] [system] {
    umbrella header \"$umbrella\"
    export *
    module * { export * }
}"
done
# The C library as the module Darwin, which Swift's standard library and the
# Darwin overlay import: the C library's headers together as Darwin.C, since
# one header uses types another declares without including it, with
# tgmath.h as Darwin.C.tgmath, and the os headers as Darwin.os (os/lock.h
# is Darwin.os.lock). libkern's headers stay out: they bring in MacTypes.h,
# whose Duration would hide Swift's.
if [ -f "$root/usr/include/stdio.h" ]; then
    [ -f "$root/usr/include/module.modulemap" ] && echo "keeping the SDK's usr/include/module.modulemap"
    # Swift imports Darwin.C.tgmath for the math functions; a C library
    # without the header gets one that offers math.h's.
    [ -f "$root/usr/include/tgmath.h" ] || printf '%s\n' \
        "/* C's type-generic math, as Swift sees it: the functions of math.h. */" \
        "#include <math.h>" > "$root/usr/include/tgmath.h"
    submodules=
    for header in assert.h complex.h ctype.h errno.h fenv.h inttypes.h locale.h math.h setjmp.h \
                  signal.h stdio.h stdlib.h string.h strings.h time.h wchar.h wctype.h xlocale.h \
                  dirent.h dlfcn.h execinfo.h fcntl.h fnmatch.h glob.h grp.h libgen.h netdb.h poll.h \
                  pthread.h pwd.h sched.h semaphore.h spawn.h termios.h unistd.h utime.h \
                  arpa/inet.h netinet/in.h malloc/malloc.h mach/mach.h mach/mach_time.h mach-o/dyld.h \
                  sys/types.h sys/stat.h sys/time.h sys/mman.h sys/socket.h sys/sysctl.h sys/ioctl.h \
                  sys/wait.h sys/uio.h sys/resource.h sys/param.h sys/select.h sys/un.h sys/utsname.h \
                  sys/event.h sys/file.h sys/mount.h sys/attr.h sys/errno.h; do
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
    # The modules newer SDKs split the C library into, which the Darwin
    # overlay imports by name (_DarwinFoundation1._math, Darwin.Mach.message),
    # each a header of ours that includes the C library's: importing one
    # imports Darwin.C, and a header stays in one module only.
    wrappers=$root/usr/include/_DarwinModules
    mkdir -p "$wrappers"
    wrap() { # <name> <header>
        printf '%s\n' "/* Darwin.C's <$2>, for the module that names it. */" "#include <$2>" > "$wrappers/$1.h"
        echo "header \"_DarwinModules/$1.h\" export *"
    }
    # MacTypes.h for OSStatus and the rest. Its Duration is __Duration in
    # Swift, by API notes, so that it does not hide Swift's own.
    mactypes=
    if [ -f "$root/usr/include/MacTypes.h" ]; then
        mactypes="    module MacTypes {
        header \"MacTypes.h\"
        export *
    }
"
        write_map "$root/usr/include/Darwin.apinotes" "---
Name: Darwin
Typedefs:
- Name: Duration
  SwiftPrivate: true"
    fi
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
    export *
}
module _DarwinFoundation1 [system] [extern_c] {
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
