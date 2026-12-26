#!/bin/bash
# Builds Swift's runtime and standard library from swift.org's sources, for
# these targets:
#
#   iphoneos-arm64  arm64-apple-ios18.0 (not arm64e), for iOS apps
#   macosx-arm64    arm64-apple-macos15.0, for macOS and Mac Catalyst apps
#   macosx-x86_64   x86_64-apple-macos15.0, for macOS and Mac Catalyst apps
#
# on a Mac with Xcode, or the two macOS targets on Linux without it, with
# the swift.org toolchain, ld64 and the sysroot of docs/BUILDING-ON-LINUX.md
# (DARWIN_SYSROOT, DARWIN_CCTOOLS). It is the release the compiler matches, with
# Scripts/swift-runtime-prespecialize.patch, which exports the
# prespecializations Apple's own builds add (Dictionary, Set and Array of
# String, Any and AnyHashable, in Prespecialize.swift) and _StringGuts'
# inlinable accessors, which the SDKs' Swift interface declares and
# programs built against it call.
#
# A build for a host that is not Darwin can ask for Scripts/swift-runtime-host.patch
# too (SWIFT_RUNTIME_HOST_PATCH=1), which lets it:
#
# - reach thread-local data through pthread_getspecific instead of the
#   register Darwin points at it (TPIDRRO_EL0 on arm64, %gs on x86_64),
#   which another kernel may leave zero or use itself
#   (SWIFT_THREADING_NO_DIRECT_TSD);
# - keep 55 bits of an arm64 isa pointer, as the simulators' runtime does,
#   rather than a device's 36, for classes placed far above 64 GB
#   (SWIFT_ISA_MASK_OVERRIDE). x86_64's mask already keeps 47 bits.
#
# The code is built for ARMv8.0 on arm64, where a device's runtime needs
# ARMv8.3 (pointer authentication).
#
# It runs Swift's CMake itself rather than utils/build-script: first
# LLVM's, for the tools and headers the standard library's build uses
# (llvm-tblgen, Clang's builtin headers), built for the host; then
# Swift's, for the standard library alone (SWIFT_INCLUDE_TOOLS off), with
# Xcode's compilers. libswiftDemangle, a tool's library there, is compiled
# apart.
#
# The libraries (the standard library, _Concurrency, _StringProcessing,
# RegexBuilder, Observation, Synchronization, Distributed, Volatile,
# SwiftOnoneSupport, the clang overlays such as _Builtin_float, and
# libswiftDemangle) go to <source>/install/<target>, and into the output
# directory when one is given. Remote Mirror, a debugger's library, is left
# out.
#
# Usage: Scripts/build-swift-runtime.sh <iphoneos-arm64|macosx-arm64|macosx-x86_64> [output directory]
#   SWIFT_RUNTIME_SOURCE: where the sources are cloned and built
#     (default .build/swift-source)
#   SWIFT_RUNTIME_TAG: the release to build (default swift-6.4.4-RELEASE,
#     Xcode 27.3's)
#   SWIFT_RUNTIME_JOBS: build jobs (default the CPUs')
#   SWIFT_RUNTIME_HOST_PATCH=1: also apply Scripts/swift-runtime-host.patch
#     and build with its flags
# The first build clones about 3 GB and takes an hour or more.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh

target=${1:-}
case $target in
    iphoneos-arm64) sdk_name=IOS os=iphoneos arch=arm64 deployment=18.0 triple=arm64-apple-ios18.0 ;;
    macosx-arm64) sdk_name=OSX os=macosx arch=arm64 deployment=15.0 triple=arm64-apple-macos15.0 ;;
    macosx-x86_64) sdk_name=OSX os=macosx arch=x86_64 deployment=15.0 triple=x86_64-apple-macos15.0 ;;
    *) echo "usage: $0 <iphoneos-arm64|macosx-arm64|macosx-x86_64> [output directory]" >&2; exit 1 ;;
esac
out=${2:-}
patches=("$PWD/Scripts/swift-runtime-prespecialize.patch")
host_patch=${SWIFT_RUNTIME_HOST_PATCH:-0}
[ "$host_patch" = 1 ] && patches+=("$PWD/Scripts/swift-runtime-host.patch")
tag=${SWIFT_RUNTIME_TAG:-swift-6.4.4-RELEASE}
jobs=${SWIFT_RUNTIME_JOBS:-$(getconf _NPROCESSORS_ONLN)}
mkdir -p "${SWIFT_RUNTIME_SOURCE:-.build/swift-source}"
work=$(cd "${SWIFT_RUNTIME_SOURCE:-.build/swift-source}" && pwd)
build=$work/build/$target
install=$work/install/$target
case $(uname -m) in
    arm64 | aarch64) host_arch=arm64 ;;
    *) host_arch=x86_64 ;;
esac
linux=0
if [ "$(uname)" != Darwin ]; then
    linux=1
    # The sysroot is macOS's alone.
    [ "$os" = macosx ] || { echo "$target needs a Mac: the Linux sysroot has only macOS" >&2; exit 1; }
    # Swift's build calls its host the platform it builds for, so here the
    # host is the target's macOS.
    host_arch=$arch
fi

# The standard library alone needs these four, side by side.
for pair in swift:swift llvm-project:llvm-project swift-cmark:cmark \
            swift-experimental-string-processing:swift-experimental-string-processing; do
    repository=${pair%%:*}
    directory=$work/${pair##*:}
    [ -d "$directory" ] || git clone --depth 1 --branch "$tag" \
        "https://github.com/swiftlang/$repository.git" "$directory"
done
for patch in "${patches[@]}"; do
    if git -C "$work/swift" apply --check "$patch" 2>/dev/null; then
        git -C "$work/swift" apply "$patch"
    elif ! git -C "$work/swift" apply --reverse --check "$patch" 2>/dev/null; then
        echo "${patch#$PWD/} does not apply to $work/swift" >&2
        exit 1
    fi
done

mkdir -p "$build"
# The compilers and Darwin's tools, as CMake and the standard library's
# build find them.
toolchain=$(dirname "$(darwin_find swiftc)")
cxx_interop=TRUE differentiation=TRUE runtime_module=TRUE
if [ "$linux" = 1 ]; then
    # The Linux compilers build LLVM's tools for the machine itself. For
    # Darwin, Swift's build calls the compilers and tools by name in one
    # directory: there clang and swiftc link with ld64, and the Mach-O tools
    # are cctools', beside the rest of the toolchain.
    host_cc=$toolchain/clang host_cxx=$toolchain/clang++
    tools=$build/tools
    rm -rf "$tools"
    mkdir -p "$tools"
    for tool in "$toolchain"/*; do ln -s "$tool" "$tools/"; done
    # What a Mac's toolchain links from its compiler runtime, which the Linux
    # one does not have: built below from LLVM's sources.
    builtins=$build/libclang_rt.osx.a
    # ld64 signs arm64 files ad hoc unasked, and others when told to; it
    # cannot sign an object, which -r links.
    for tool in clang clang++; do
        rm "$tools/$tool"
        cat > "$tools/$tool" <<SH
#!/bin/sh
sign=-Wl,-adhoc_codesign
for argument; do [ "\$argument" != -r ] || sign=; done
exec $toolchain/$tool --ld-path=$DARWIN_CCTOOLS/bin/ld -Wno-unused-command-line-argument \$sign -Wl,$builtins "\$@"
SH
    done
    rm "$tools/swiftc"
    printf '#!/bin/sh\nexec %s -ld-path=%s "$@"\n' "$toolchain/swiftc" "$DARWIN_CCTOOLS/bin/ld" \
        > "$tools/swiftc"
    for tool in ld lipo libtool otool install_name_tool codesign_allocate; do
        rm -f "$tools/$tool"
        ln -s "$DARWIN_CCTOOLS/bin/$tool" "$tools/$tool"
    done
    # Swift's build signs each library again after lipo. ld64 has already
    # signed it ad hoc and lipo keeps the signature, so here codesign only
    # checks that every file it is given has one; it signs nothing.
    cat > "$tools/codesign" <<SH
#!/bin/sh
adhoc=0 files=
while [ \$# -gt 0 ]; do
    case \$1 in
    -s) shift; [ "\$1" = - ] && adhoc=1 ;;
    -f | --force) ;;
    -*) ;;
    *) files="\$files \$1" ;;
    esac
    shift
done
[ \$adhoc = 1 ] || { echo "codesign: only ad hoc signing (-s -) is supported on Linux" >&2; exit 1; }
for file in \$files; do
    "$DARWIN_CCTOOLS/bin/otool" -l "\$file" | grep -q LC_CODE_SIGNATURE || {
        echo "codesign: \$file has no signature from the linker" >&2; exit 1; }
done
SH
    chmod +x "$tools/clang" "$tools/clang++" "$tools/swiftc" "$tools/codesign"
    export PATH="$tools:$PATH"
    cc=$tools/clang cxx=$tools/clang++ swiftc=$tools/swiftc lipo=$tools/lipo
    # A build for Darwin from another system, which CMake checks with the
    # sysroot's libraries.
    platform_cmake=(-DCMAKE_SYSTEM_NAME=Darwin -DCMAKE_OSX_SYSROOT="$(darwin_sdk macosx)"
           -DCMAKE_OSX_ARCHITECTURES="$arch" -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0
           -DCMAKE_C_COMPILER_TARGET="$arch-apple-macosx13.0" -DCMAKE_CXX_COMPILER_TARGET="$arch-apple-macosx13.0"
           -DCMAKE_AR="$(command -v llvm-ar || command -v ar)" -DCMAKE_RANLIB="$(command -v llvm-ranlib || command -v ranlib)"
           -DCMAKE_INSTALL_NAME_TOOL="$tools/install_name_tool" -DCMAKE_Swift_COMPILER_WORKS=YES
           -DSWIFT_SDK_OSX_PATH="$(darwin_sdk macosx)")
    # C++ interoperability's modules are static libraries, which nothing
    # here installs. _Differentiation's derivatives of the math functions and the
    # Runtime module's errno come from the Darwin overlay, which is built
    # with this standard library.
    cxx_interop=FALSE differentiation=FALSE runtime_module=FALSE
else
    cc=$toolchain/clang cxx=$toolchain/clang++ swiftc=$toolchain/swiftc tools=$toolchain
    lipo=$toolchain/lipo host_cc=$cc host_cxx=$cxx
    # The toolchain's compilers, called by path rather than through xcrun,
    # find no SDK of their own: CMake gives them the host's, and checks
    # only its C compilers (the standard library's Swift is compiled by
    # the build's own rules, with each target's SDK).
    platform_cmake=(-DCMAKE_OSX_SYSROOT="$(darwin_sdk macosx)" -DCMAKE_OSX_ARCHITECTURES="$host_arch"
           -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0 -DCMAKE_Swift_COMPILER_WORKS=YES)
fi

# The check behind __builtin_available (compiler-rt, Apache-2.0 with LLVM
# exceptions), the one part of the compiler runtime these libraries use.
if [ "$linux" = 1 ]; then
    "$toolchain/clang" -target "$triple" -isysroot "$(darwin_sdk macosx)" -O2 -fPIC \
        -c "$work/llvm-project/compiler-rt/lib/builtins/os_version_check.c" -o "$build/os_version_check.o"
    rm -f "$builtins"
    "$(command -v llvm-ar || command -v ar)" rcs "$builtins" "$build/os_version_check.o"
fi

# LLVM, for the host.
if [ ! -f "$build/llvm/build.ninja" ]; then
    cmake -G Ninja -S "$work/llvm-project/llvm" -B "$build/llvm" \
        -DCMAKE_BUILD_TYPE=Release -DLLVM_ENABLE_ASSERTIONS=FALSE \
        -DCMAKE_C_COMPILER="$host_cc" -DCMAKE_CXX_COMPILER="$host_cxx" \
        "-DLLVM_TARGETS_TO_BUILD=AArch64;X86" "-DLLVM_ENABLE_PROJECTS=clang" \
        -DLLVM_INCLUDE_TESTS=OFF -DLLVM_INCLUDE_BENCHMARKS=OFF -DLLVM_INCLUDE_EXAMPLES=OFF -DLLVM_INCLUDE_DOCS=OFF \
        -DCLANG_INCLUDE_TESTS=OFF -DLLVM_ENABLE_ZLIB=OFF -DLLVM_ENABLE_ZSTD=OFF -DLLVM_ENABLE_LIBXML2=OFF -DLLVM_ENABLE_TERMINFO=OFF
fi
ninja -C "$build/llvm" -j "$jobs" llvm-tblgen clang-resource-headers intrinsics_gen clang-tablegen-targets

# The standard library: the flags utils/build-script gives a release build of
# it, for this one target. arm64's code is for apple-a7, plain Armv8.0, as
# Scripts/darwin-toolchain.sh builds the overlays.
# Configured each time, so that a changed flag reaches an existing build.
c_flags=""
swift_flags=""
if [ "$host_patch" = 1 ]; then
    c_flags="${c_flags:+$c_flags;}-DSWIFT_THREADING_NO_DIRECT_TSD=1"
    swift_flags="-Xcc;-DSWIFT_THREADING_NO_DIRECT_TSD=1"
    [ "$arch" = arm64 ] && c_flags="$c_flags;-DSWIFT_ISA_MASK_OVERRIDE=0x007ffffffffffff8ULL"
fi
if [ "$arch" = arm64 ]; then
    c_flags="${c_flags:+$c_flags;}-mcpu=apple-a7"
    swift_flags="${swift_flags:+$swift_flags;}-target-cpu;apple-a7"
fi
cmake -G Ninja -S "$work/swift" -B "$build/swift" ${platform_cmake[@]+"${platform_cmake[@]}"} \
    -DCMAKE_C_COMPILER="$cc" -DCMAKE_CXX_COMPILER="$cxx" -DCMAKE_Swift_COMPILER="$swiftc" \
    -DCMAKE_BUILD_TYPE=Release -DLLVM_ENABLE_ASSERTIONS=FALSE -DCMAKE_INSTALL_PREFIX=/usr \
    -DLLVM_DIR="$build/llvm/lib/cmake/llvm" -DClang_DIR="$build/llvm/lib/cmake/clang" \
    -DSWIFT_PATH_TO_CMARK_SOURCE="$work/cmark" \
    -DSWIFT_PATH_TO_STRING_PROCESSING_SOURCE="$work/swift-experimental-string-processing" \
    -DSWIFT_HOST_VARIANT=macosx -DSWIFT_HOST_VARIANT_SDK=OSX -DSWIFT_HOST_VARIANT_ARCH="$host_arch" \
    -DSWIFT_HOST_TRIPLE="$host_arch-apple-macosx13.0" -DSWIFT_USE_LINKER= \
    -DSWIFT_SDKS="$sdk_name" -DSWIFT_DARWIN_SUPPORTED_ARCHS="$arch" \
    -DSWIFT_DARWIN_DEPLOYMENT_VERSION_OSX=13.0 -DSWIFT_DARWIN_DEPLOYMENT_VERSION_IOS=18.0 \
    -DSWIFT_DARWIN_DEPLOYMENT_VERSION_"$sdk_name"="$deployment" \
    -DSWIFT_NATIVE_LLVM_TOOLS_PATH="$tools" -DSWIFT_NATIVE_CLANG_TOOLS_PATH="$tools" \
    -DSWIFT_NATIVE_SWIFT_TOOLS_PATH="$tools" \
    -DSWIFT_LIPO="$lipo" -DSWIFT_DARWIN_XCRUN_TOOLCHAIN=default \
    -DSWIFT_INCLUDE_TOOLS=FALSE -DSWIFT_INCLUDE_TESTS=FALSE -DSWIFT_INCLUDE_DOCS=FALSE \
    -DSWIFT_INCLUDE_APINOTES=FALSE -DSWIFT_BUILD_EXAMPLES=FALSE -DSWIFT_BUILD_LIBEXEC=FALSE \
    -DSWIFT_BUILD_REMOTE_MIRROR=FALSE -DSWIFT_BUILD_CLANG_OVERLAYS=TRUE \
    -DSWIFT_BUILD_DYNAMIC_STDLIB=TRUE -DSWIFT_BUILD_STATIC_STDLIB=FALSE \
    -DSWIFT_BUILD_DYNAMIC_SDK_OVERLAY=FALSE -DSWIFT_BUILD_STATIC_SDK_OVERLAY=FALSE \
    -DSWIFT_SHOULD_BUILD_EMBEDDED_STDLIB=FALSE -DSWIFT_SHOULD_BUILD_EMBEDDED_STDLIB_CROSS_COMPILING=FALSE \
    -DSWIFT_ENABLE_EXPERIMENTAL_DIFFERENTIABLE_PROGRAMMING="$differentiation" -DSWIFT_ENABLE_EXPERIMENTAL_CONCURRENCY=TRUE \
    -DSWIFT_ENABLE_EXPERIMENTAL_CXX_INTEROP="$cxx_interop" -DSWIFT_ENABLE_CXX_INTEROP_SWIFT_BRIDGING_HEADER="$cxx_interop" \
    -DSWIFT_ENABLE_EXPERIMENTAL_DISTRIBUTED=TRUE -DSWIFT_ENABLE_BACKTRACING=TRUE \
    -DSWIFT_ENABLE_EXPERIMENTAL_OBSERVATION=TRUE -DSWIFT_ENABLE_SYNCHRONIZATION=TRUE \
    -DSWIFT_ENABLE_VOLATILE=TRUE -DSWIFT_ENABLE_RUNTIME_MODULE="$runtime_module" \
    -DSWIFT_ENABLE_EXPERIMENTAL_STRING_PROCESSING=TRUE -DSWIFT_ENABLE_NEW_RUNTIME_BUILD=FALSE \
    -DSWIFT_STDLIB_BUILD_TYPE=Release -DSWIFT_STDLIB_ASSERTIONS=FALSE \
    -DSWIFT_STDLIB_ENABLE_STDLIBCORE_EXCLUSIVITY_CHECKING=FALSE \
    -DSWIFT_STDLIB_BUILD_PRIVATE=TRUE -DSWIFT_STDLIB_ENABLE_UNICODE_DATA=TRUE \
    -DSWIFT_STDLIB_STATIC_PRINT=FALSE -DSWIFT_FREESTANDING_IS_DARWIN=FALSE \
    -DSWIFT_STDLIB_SUPPORT_BACK_DEPLOYMENT=TRUE -DSWIFT_STDLIB_OVERRIDABLE_RETAIN_RELEASE=TRUE \
    -DSWIFT_ENABLE_DISPATCH=TRUE -DSWIFT_IMPLICIT_CONCURRENCY_IMPORT=TRUE \
    -DSWIFT_STDLIB_EXTRA_C_COMPILE_FLAGS="$c_flags" \
    -DSWIFT_STDLIB_EXTRA_SWIFT_COMPILE_FLAGS="$swift_flags" \
    -DPKG_CONFIG_EXECUTABLE=/usr/bin/false
ninja -C "$build/swift" -j "$jobs" "swift-stdlib-$os"

# libswiftDemangle: lib/Demangling and lib/SwiftDemangle, as the compiler's
# build links them (their CMakeLists.txt), over LLVM's headers. Compiled
# each time (a minute), so that changed flags reach them.
demangle=$build/demangle
objects=()
for source in Demangling/{Demangler,Context,ManglingUtils,NodeDumper,NodePrinter,OldDemangler,OldRemangler,Punycode,Remangler,DemanglingErrorHandling,CrashReporter}.cpp \
              SwiftDemangle/{SwiftDemangle,MangleHack}.cpp; do
    object=$demangle/${source%.cpp}.o
    source=$work/swift/lib/$source
    mkdir -p "$(dirname "$object")"
    darwin_clangxx "$os" -target "$triple" -isysroot "$(darwin_sdk "$os")" \
        -std=c++17 -O2 -fPIC -fno-exceptions -fno-rtti -DNDEBUG -DLLVM_DISABLE_ABI_BREAKING_CHECKS_ENFORCING=1 \
        -DSWIFT_SUPPORT_OLD_MANGLING=1 -DSWIFT_STDLIB_HAS_TYPE_PRINTING=1 \
        -I "$work/swift/include" -I "$build/swift/include" \
        -I "$work/llvm-project/llvm/include" -I "$build/llvm/include" \
        -c "$source" -o "$object"
    objects+=("$object")
done
darwin_clangxx "$os" -target "$triple" -isysroot "$(darwin_sdk "$os")" \
    -dynamiclib -install_name /usr/lib/swift/libswiftDemangle.dylib "${objects[@]}" \
    -o "$build/swift/lib/swift/$os/libswiftDemangle.dylib"

# The libraries, not the links to them (libswiftCompatibilitySpan is one to
# libswiftCore).
rm -rf "$install"
mkdir -p "$install"
for library in "$build/swift/lib/swift/$os"/*.dylib; do
    [ -L "$library" ] && continue
    cp "$library" "$install/"
done
# On Linux, the libraries' Swift modules too, and the C headers of theirs
# that they import (SwiftShims), in shims/: the sysroot has none, and the
# overlays are compiled against these, in its usr/lib/swift.
if [ "$linux" = 1 ]; then
    for module in "$build/swift/lib/swift/$os"/*.swiftmodule; do
        cp -R "$module" "$install/"
    done
    cp -R "$build/swift/lib/swift/shims" "$install/shims"
fi
if [ -n "$out" ]; then
    mkdir -p "$out"
    cp "$install"/*.dylib "$out/"
fi
echo "$install: $(ls "$install" | wc -l | tr -d ' ') libraries"
