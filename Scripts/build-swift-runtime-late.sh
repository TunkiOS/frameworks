#!/bin/bash
# Builds, on Linux, the two libraries of Swift's standard library that
# Scripts/build-swift-runtime.sh leaves out there, for macOS:
#
#   libswift_Differentiation  the derivatives of the math functions among it
#   libswiftRuntime           backtraces, which read errno
#
# Both import Darwin with its Swift overlay. On a Mac the SDK has it; here it
# is this repository's (Overlays/Darwin), which is compiled against the
# standard library and so comes after it. This is the step after that. The
# sources are swift.org's, at the release build-swift-runtime.sh builds,
# unpatched, and the flags those its CMake build gives the two modules for a
# Mac.
#
# The sysroot (DARWIN_SYSROOT) has to hold, in usr/lib/swift, what
# build-swift-runtime.sh installs and the Darwin overlay, each module's as a
# folder with one for the target; and SwiftShims in usr/include. The
# swift-stdlib-linux job of .github/workflows/build.yml puts them there.
#
# libswiftRuntime binds Darwin.errno to libswift_errno, the library that has
# it on macOS 15 and later, as it does when a Mac builds it. The overlay
# built here has it in libswiftDarwin, so the link goes through a stub that
# this script writes. Where this repository's overlay takes the place of
# macOS's, the name libswift_errno has to lead to it, as for any program
# built with a current SDK (Overlays/Darwin/README.md).
#
# Usage: Scripts/build-swift-runtime-late.sh <macosx-arm64|macosx-x86_64> <output directory>
#   SWIFT_RUNTIME_LATE_SOURCE: where the sources are cloned and built
#     (default .build/swift-source-late)
#   SWIFT_RUNTIME_TAG: the release to build (default build-swift-runtime.sh's)
# The clone has only the folders needed, a few megabytes.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh

usage="usage: $0 <macosx-arm64|macosx-x86_64> <output directory>"
case ${1:-} in
    macosx-arm64) arch=arm64 ;;
    macosx-x86_64) arch=x86_64 ;;
    *) echo "$usage" >&2; exit 1 ;;
esac
[ $# = 2 ] || { echo "$usage" >&2; exit 1; }
[ "$(uname)" != Darwin ] || { echo "a Mac builds these with Scripts/build-swift-runtime.sh" >&2; exit 1; }
name=$1
deployment=15.0
triple=$arch-apple-macos$deployment
mkdir -p "$2"
out=$(cd "$2" && pwd)
tag=${SWIFT_RUNTIME_TAG:-$(sed -n 's/^tag=${SWIFT_RUNTIME_TAG:-\(.*\)}$/\1/p' Scripts/build-swift-runtime.sh)}
[ -n "$tag" ] || { echo "Scripts/build-swift-runtime.sh names no release" >&2; exit 1; }

sdk=$(darwin_sdk macosx)
libraries=$sdk/usr/lib/swift
for needed in Swift _Concurrency _Builtin_float Darwin; do
    [ -f "$libraries/$needed.swiftmodule/$arch-apple-macos.swiftmodule" ] || {
        echo "$libraries has no $needed module for $arch" >&2; exit 1; }
done
[ -f "$sdk/usr/include/SwiftShims/module.modulemap" ] || { echo "$sdk/usr/include has no SwiftShims" >&2; exit 1; }

mkdir -p "${SWIFT_RUNTIME_LATE_SOURCE:-.build/swift-source-late}"
work=$(cd "${SWIFT_RUNTIME_LATE_SOURCE:-.build/swift-source-late}" && pwd)
swift=$work/$tag
if [ ! -d "$swift" ]; then
    rm -rf "$swift.part"
    git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$tag" --filter=blob:none --no-checkout \
        https://github.com/swiftlang/swift.git "$swift.part"
    git -C "$swift.part" sparse-checkout set --no-cone \
        /stdlib/public/Differentiation/ /stdlib/public/RuntimeModule/ /stdlib/public/SwiftShims/ \
        /stdlib/linker-support/ /stdlib/Info.plist.in /include/swift/Runtime/ \
        '/utils/gyb*' '/utils/Swift*Types.py' /utils/availability-macros.def
    git -C "$swift.part" checkout --quiet
    mv "$swift.part" "$swift"
fi
build=$work/build/$name
rm -rf "$build"
mkdir -p "$build"

# The availability macros. As the CMake build does without strict
# availability, StdlibDeploymentTarget is SwiftStdlib, but no later than the
# target.
python3 - "$swift/utils/availability-macros.def" "$deployment" > "$build/availability.rsp" <<'PY'
import re, sys

path, deployment = sys.argv[1:3]


def version(text):
    return [int(part) for part in text.split('.')]


for line in open(path):
    line = line.strip()
    if not line or line.startswith('#'):
        continue
    macros = [line]
    if line.startswith('SwiftStdlib '):
        needs = re.search(r'(?:macOS|anyAppleOS) ([0-9.]+)', line).group(1)
        macro = line.replace('SwiftStdlib', 'StdlibDeploymentTarget', 1)
        if needs != '9999' and version(needs) > version(deployment):
            macro = macro.split(':')[0] + ':macOS ' + deployment
        macros.append(macro)
    for macro in macros:
        print('-Xfrontend -define-availability -Xfrontend "%s"' % macro)
PY

swift_flags=(-target "$triple" -sdk "$sdk" -O -wmo -parse-as-library -parse-stdlib -swift-version 5
    -module-cache-path "$build/modules"
    -enable-library-evolution -library-level api -Xfrontend -require-explicit-availability=ignore
    -Xfrontend -enforce-exclusivity=unchecked -Xfrontend -empty-abi-descriptor
    -Xfrontend -prespecialize-generic-metadata
    -no-link-objc-runtime -runtime-compatibility-version none
    -disable-autolinking-runtime-compatibility-dynamic-replacements
    -Xfrontend -disable-autolinking-runtime-compatibility-concurrency
    -Xfrontend -disable-implicit-concurrency-module-import
    -Xfrontend -disable-implicit-string-processing-module-import
    -enable-experimental-feature SuppressedAssociatedTypesWithDefaults
    -enable-experimental-feature NonescapableTypes -enable-experimental-feature LifetimeDependence
    -enable-experimental-feature InoutLifetimeDependence
    -enable-experimental-feature LifetimeDependenceMutableAccessors
    -enable-experimental-feature Lifetimes
    -enable-upcoming-feature MemberImportVisibility
    "@$build/availability.rsp")
clang_flags=(-target "$triple" -isysroot "$sdk" -O2 -fPIC)

# compile <module> <argument>...: the module's Swift, as one object, and the
# module itself.
compile() {
    local module=$1
    shift
    darwin_swiftc macosx "${swift_flags[@]}" -module-name "$module" -module-link-name "swift$module" \
        -emit-module-path "$build/$module.swiftmodule" -c "$@" -o "$build/$module.o"
}

# link <library> <argument>...: the objects as the dylib macOS installs in
# /usr/lib/swift, with the information property list Swift's build gives it.
# A Mac's build links _Builtin_float weakly, for its module, and signs the
# library ad hoc, which ld64 does unasked for arm64 alone.
link() {
    local library=$1 version=${tag#swift-}
    shift
    sed -e "s/@PLIST_INFO_UTI@/com.apple.dt.runtime.$(echo "$library" | tr -d _)/" -e "s/@PLIST_INFO_NAME@/$library/" \
        -e "s/@PLIST_INFO_VERSION@/${version%-RELEASE}/" -e 's/@PLIST_INFO_BUILD_VERSION@//' \
        "$swift/stdlib/Info.plist.in" > "$build/$library.plist"
    darwin_clangxx macosx -target "$triple" -isysroot "$sdk" -dynamiclib \
        -install_name "/usr/lib/swift/lib$library.dylib" -Wl,-compatibility_version,1 \
        -Wl,-dead_strip -Wl,-application_extension -Wl,-adhoc_codesign \
        "-Wl,-sectcreate,__TEXT,__info_plist,$build/$library.plist" \
        "$@" -L "$libraries" -lswiftCore -Wl,-weak-lswift_Builtin_float -o "$out/lib$library.dylib"
    echo "$out/lib$library.dylib"
}

# _Differentiation. Some of its sources are templates.
differentiation=$swift/stdlib/public/Differentiation
sources=("$differentiation"/*.swift)
for template in "$differentiation"/*.gyb; do
    generated=$build/$(basename "${template%.gyb}")
    python3 "$swift/utils/gyb" -D CMAKE_SIZEOF_VOID_P=8 -o "$generated" "$template"
    sources+=("$generated")
done
compile _Differentiation "${sources[@]}"
# The symbol by which the linker gives a program for macOS before 10.14.4
# the library under @rpath.
darwin_clang macosx "${clang_flags[@]}" -DSWIFT_TARGET_LIBRARY_NAME=swift_Differentiation \
    -DSWIFT_STDLIB_SUPPORT_BACK_DEPLOYMENT=1 -I "$swift/stdlib/public/SwiftShims" \
    -c "$swift/stdlib/linker-support/magic-symbols-for-install-name.c" -o "$build/install-name.o"
link swift_Differentiation "$build/_Differentiation.o" "$build/install-name.o"

# Runtime, which imports headers of its own as C++. They include C's alone,
# so libc++'s stay out: its module and Darwin's would each need the other.
runtime=$swift/stdlib/public/RuntimeModule
compile Runtime -DSWIFT_ASM_AVAILABLE -cxx-interoperability-mode=default -Xcc -nostdinc++ \
    -Xfrontend -experimental-spi-only-imports -disable-upcoming-feature MemberImportVisibility \
    -enable-experimental-feature Reparenting \
    -Xfrontend -define-availability -Xfrontend "BacktracingDT 6.2:macOS $deployment" \
    -Xcc "-I$swift/include" -Xcc "-I$runtime/modules" "$runtime"/*.swift "$runtime"/PDB/*.swift
darwin_clang macosx "${clang_flags[@]}" -c "$runtime/get-cpu-context.S" -o "$build/get-cpu-context.o"
cat > "$build/libswift_errno.tbd" <<'TBD'
--- !tapi-tbd
tbd-version:     4
targets:         [ arm64-macos, x86_64-macos ]
install-name:    '/usr/lib/swift/libswift_errno.dylib'
current-version: 428.60.2
exports:
  - targets:         [ arm64-macos, x86_64-macos ]
    symbols:         [ '_$s6Darwin5errnos5Int32Vvg' ]
...
TBD
link swiftRuntime "$build/Runtime.o" "$build/get-cpu-context.o" -L "$libraries" -lswift_Concurrency \
    "$build/libswift_errno.tbd" -lobjc
