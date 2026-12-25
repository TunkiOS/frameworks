# Sourced by the scripts that build for Apple's platforms. On a Mac with
# Xcode it finds an SDK and the tools that build against it via xcrun, for
# the Xcode selected by xcode-select or DEVELOPER_DIR. On Linux it uses the
# swift.org toolchain on PATH, the ld64 and other Mach-O tools in
# DARWIN_CCTOOLS (/opt/cctools in Docker/darwin-cross), and the sysroot in
# DARWIN_SYSROOT (from Scripts/darwin-sysroot.sh) for every platform; see
# docs/BUILDING-ON-LINUX.md. Swift code is compiled against the sysroot's
# usr/lib/swift, as against an SDK's: the standard library's modules,
# libraries and shims from Scripts/build-swift-runtime.sh, and the overlays
# built so far, go there.
#
#   darwin_sdk <platform>            the SDK's path (iphoneos, macosx, iphonesimulator)
#   darwin_sdk_version <platform>    its version, 27.2 say
#   darwin_platform_path <platform>  its platform directory (XCTest's frameworks are there)
#   darwin_swiftc <platform> ...     runs swiftc
#   darwin_clang <platform> ...      runs clang (clang++ as darwin_clangxx)
#   darwin_find <tool>               a tool's path: swiftc, clang, clang++, swift-demangle, ld
#   darwin_demangle ...              runs swift-demangle
#   darwin_nm <arch> ...             lists a Mach-O's symbols, for that architecture's slice
#
# Code for an arm64 target is built for apple-a7, plain Armv8.0, whatever
# the compiler's default, so the libraries run on any 64-bit Arm CPU: one
# without the newer extensions traps on their instructions.

if [ "$(uname)" = Darwin ]; then
    command -v xcrun >/dev/null || { echo "needs Xcode's command line tools (xcrun)" >&2; exit 1; }
else
    [ -n "${DARWIN_SYSROOT:-}" ] && [ -d "$DARWIN_SYSROOT/usr/include" ] || {
        echo "set DARWIN_SYSROOT to a Darwin sysroot (Scripts/darwin-sysroot.sh)" >&2; exit 1; }
    DARWIN_CCTOOLS=${DARWIN_CCTOOLS:-/opt/cctools}
    [ -x "$DARWIN_CCTOOLS/bin/ld" ] || {
        echo "set DARWIN_CCTOOLS to a cctools install with ld64 (Docker/darwin-cross)" >&2; exit 1; }
fi

# The flag that pins the CPU of an arm64 target among a compiler's
# arguments, for swift or clang; nothing for another target.
darwin_cpu() {
    local kind=$1 previous= argument
    shift
    for argument; do
        case "$previous $argument" in
        "-target arm64-"* | *" --target=arm64-"* | *" -target=arm64-"*)
            if [ "$kind" = swift ]; then echo "-target-cpu apple-a7"; else echo "-mcpu=apple-a7"; fi
            return ;;
        esac
        previous=$argument
    done
}

if [ "$(uname)" = Darwin ]; then
darwin_sdk() { xcrun --sdk "$1" --show-sdk-path; }
darwin_sdk_version() { xcrun --sdk "$1" --show-sdk-version; }
darwin_platform_path() { xcrun --sdk "$1" --show-sdk-platform-path; }
darwin_swiftc() { local platform=$1; shift; xcrun --sdk "$platform" swiftc $(darwin_cpu swift "$@") "$@"; }
darwin_clang() { local platform=$1; shift; xcrun --sdk "$platform" clang $(darwin_cpu clang "$@") "$@"; }
darwin_clangxx() { local platform=$1; shift; xcrun --sdk "$platform" clang++ $(darwin_cpu clang "$@") "$@"; }
darwin_find() { xcrun --find "$1"; }
darwin_demangle() { xcrun swift-demangle "$@"; }
darwin_nm() { local arch=$1; shift; xcrun nm -arch "$arch" "$@"; }
else
# One sysroot serves every platform; the target triple picks the platform.
# Its headers name macOS's symbols (stat, not the x86 stat$INODE64, on
# arm64) only when told that they are compiled for macOS.
DARWIN_DEFINES="-DXNU_PLATFORM_MacOSX=1"
darwin_sdk() { echo "$DARWIN_SYSROOT"; }
darwin_sdk_version() {
    sed -n 's/.*"Version" *: *"\([0-9.]*\)".*/\1/p' "$DARWIN_SYSROOT/SDKSettings.json" | head -n 1
}
darwin_platform_path() { (cd "$DARWIN_SYSROOT/../../.." 2>/dev/null && pwd) || dirname "$DARWIN_SYSROOT"; }
# Links go through ld64; compiles ignore the linker flag. Swift sees the C
# library's reentrant functions (math.h's lgamma_r), which it offers in Swift.
# Its resource directory holds clang's headers alone: the toolchain's own
# has Linux's module maps (Dispatch, CoreFoundation), which would take the
# place of the sysroot's.
darwin_swift_resources() {
    local dir
    dir=$(dirname "$DARWIN_SYSROOT")/swift-resources
    if [ ! -e "$dir/clang" ]; then
        mkdir -p "$dir"
        ln -sfn "$(dirname "$(dirname "$(command -v swiftc)")")/lib/swift/clang" "$dir/clang"
    fi
    echo "$dir"
}
darwin_swiftc() {
    local platform=$1; shift
    swiftc -resource-dir "$(darwin_swift_resources)" -ld-path="$DARWIN_CCTOOLS/bin/ld" \
        -Xcc "$DARWIN_DEFINES" -Xcc -D_REENTRANT $(darwin_cpu swift "$@") "$@"
}
darwin_clang() {
    local platform=$1; shift
    clang --ld-path="$DARWIN_CCTOOLS/bin/ld" -Wno-unused-command-line-argument $DARWIN_DEFINES $(darwin_cpu clang "$@") "$@"
}
darwin_clangxx() {
    local platform=$1; shift
    clang++ --ld-path="$DARWIN_CCTOOLS/bin/ld" -Wno-unused-command-line-argument $DARWIN_DEFINES $(darwin_cpu clang "$@") "$@"
}
darwin_find() {
    case $1 in
    ld | lipo | otool | install_name_tool | codesign_allocate | libtool | nm-classic) echo "$DARWIN_CCTOOLS/bin/$1" ;;
    nm) command -v llvm-nm ;;
    *) command -v "$1" ;;
    esac
}
darwin_demangle() { swift-demangle "$@"; }
darwin_nm() { local arch=$1; shift; llvm-nm --arch="$arch" "$@"; }
fi

# The frameworks under AppKit and UIKit (those marked PrivateFramework), as built in a directory, laid out the way
# the loader looks for a framework it is told to take from DYLD_FRAMEWORK_PATH; prints that path. A Mac's own
# frameworks link the system's copies of them: Core Transferable, which AppKit links, links the system's
# UIFoundation. A program that has this repository's AppKit therefore has both copies from its start, and the
# Objective-C runtime then gives each class name to the system's class, also for Swift, which finds the classes of
# generic types and of associated types by name. Run with this path, the system's frameworks in the program are
# given this repository's copies, as they are where these are the system's frameworks, and there is one of each.
darwin_shared_frameworks() {
    local built=$1 places marker name
    places=$built/.shared-frameworks
    rm -rf "$places"
    for marker in Frameworks/*/PrivateFramework; do
        name=$(basename "$(dirname "$marker")")
        [ -f "$built/$name.framework/$name" ] || continue
        mkdir -p "$places/$name.framework/Versions/A"
        ln -s "$(cd "$built" && pwd)/$name.framework/$name" "$places/$name.framework/Versions/A/$name"
    done
    mkdir -p "$places"
    (cd "$places" && pwd)
}
