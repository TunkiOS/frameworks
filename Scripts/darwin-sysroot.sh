#!/bin/bash
# Assembles a Darwin sysroot for building this repository's frameworks on
# Linux. It runs on a Mac with Xcode; what it assembles is then used on
# Linux without it.
#
# The C library's, libdispatch's, the Objective-C runtime's, CoreFoundation's
# and Foundation's declarations are written here from the SDK's, with their
# API notes (Scripts/sysroot-headers.py, Scripts/sysroot-apinotes.py). They
# are not stored in the repository. What is stored is ours: the function-like
# macros, inline functions, module maps and symbol lists in Sysroot/ (see
# Sysroot/README.md). The headers of the other frameworks those include come
# from Frameworks/, and link stubs are written from Sysroot/exports. Nothing
# in the sysroot is a library: what is built against it links through the
# stubs, and loads the system's libraries where it runs.
#
# The one thing fetched is the C++ library's headers (libc++, libc++abi),
# from the LLVM project at the release the Swift toolchain's clang is built
# from, under the Apache-2.0 license with LLVM exceptions. They are not
# stored here. Without LIBCXX_HEADERS or network access the sysroot has no
# C++ headers, which is enough for C, Objective-C and Swift.
#
# The Swift side (the runtime and the Darwin, ObjectiveC, Dispatch, os and
# Foundation overlays) is built against the sysroot afterwards.
#
# Usage: Scripts/darwin-sysroot.sh [output directory]
#   default: .build/darwin-sysroot
#   LLVM_PROJECT      the repository libc++'s headers come from
#                     (default https://github.com/swiftlang/llvm-project)
#   LLVM_PROJECT_TAG  its tag (default: the one pinned below)
#   LIBCXX_HEADERS    a directory already holding libc++'s headers
#                     (c++/v1), used instead of fetching; "none" for none
# The result is <output directory>/MacOSX.sdk; set DARWIN_SYSROOT to it.
set -eu
cd "$(dirname "$0")/.."
command -v xcrun >/dev/null || {
    echo "the sysroot is assembled on a Mac with Xcode, from the SDK's declarations" >&2; exit 1; }

out=${1:-.build/darwin-sysroot}
llvm=${LLVM_PROJECT:-https://github.com/swiftlang/llvm-project}
llvm_tag=${LLVM_PROJECT_TAG:-swift-6.4.4-RELEASE}

mkdir -p "$out"
out=$(cd "$out" && pwd)
root=$out/MacOSX.sdk
rm -rf "$root"
mkdir -p "$root/usr/lib" "$root/System/Library/Frameworks"
frameworks=$root/System/Library/Frameworks

# What is stored: the hand-written macros and inline functions, the module
# maps and the API notes that are ours.
cp -R Sysroot/usr/include "$root/usr/include"
for bundle in Sysroot/System/Library/Frameworks/*.framework; do
    [ -d "$bundle" ] || continue
    cp -R "$bundle" "$frameworks/"
done

# The declarations, from the SDK's, around what was just copied: a header
# includes the macros and inline functions that are there for it.
report=$out/report
rm -rf "$report"
python3 Scripts/sysroot-headers.py Sysroot/roots.txt "$root" "$report"
system=System/Library/Frameworks
python3 Scripts/sysroot-headers.py Sysroot/roots-frameworks.txt "$root" "$report" \
    --only $system/CoreFoundation.framework --only $system/CoreGraphics.framework/Headers/CGBase.h \
    --only $system/Foundation.framework
python3 Scripts/sysroot-apinotes.py "$root"

# The frameworks whose headers are the ones this repository builds them
# from: what Foundation's headers include. Each is a framework of headers
# and a module map; code that links one links the stub written below, when
# there is a symbol list for it.
framework_headers() { # <name>
    local name=$1 from=Frameworks/$1/include/$1 bundle=$frameworks/$1.framework
    [ -d "$from" ] || { echo "no headers for $name in Frameworks/$name/include" >&2; exit 1; }
    mkdir -p "$bundle/Headers" "$bundle/Modules"
    # A header the sysroot has of its own (CoreGraphics' CGBase.h, which
    # Foundation's include and this repository's do without) stays.
    for header in "$from"/*; do
        [ -e "$bundle/Headers/${header##*/}" ] || cp -R "$header" "$bundle/Headers/"
    done
    # One without an umbrella header (IOKit) has no module: its headers are
    # read as part of whatever includes them.
    [ -f "$from/$name.h" ] || return 0
    cat > "$bundle/Modules/module.modulemap" <<MAP
framework module $name [extern_c] [system] {
    umbrella header "$name.h"
    export *
    module * { export * }
}
MAP
}
for name in $(cat Sysroot/frameworks.txt 2>/dev/null | sed 's/#.*//'); do
    framework_headers "$name"
done

# Link stubs, from the symbol lists.
python3 Scripts/sysroot-stubs.py Sysroot/exports "$root"

# libc++'s headers, as usr/include/c++/v1, with the site configuration of a
# system libc++: ABI version 1 in std::__1, threads, files, locales and
# wide characters, no availability checks (the deployment target is the
# caller's concern) and no hardening by default.
cxx=$root/usr/include/c++/v1
case ${LIBCXX_HEADERS:-} in
none) ;;
"")
    fetched=$out/llvm-project
    rm -rf "$fetched"
    if git clone --quiet --depth 1 --branch "$llvm_tag" --filter=blob:none --sparse "$llvm" "$fetched" &&
        git -C "$fetched" sparse-checkout set --no-cone /libcxx/include /libcxx/vendor/llvm /libcxxabi/include >/dev/null; then
        mkdir -p "$cxx"
        cp -R "$fetched/libcxx/include/." "$cxx/"
        cp "$fetched/libcxxabi/include/"*.h "$cxx/"
        cp "$fetched/libcxx/vendor/llvm/default_assertion_handler.in" "$cxx/__assertion_handler"
        rm -f "$cxx/CMakeLists.txt" "$cxx/__config_site.in"
        echo "libc++ headers: $llvm $llvm_tag $(git -C "$fetched" rev-parse HEAD)" > "$out/SOURCE.libcxx"
    else
        echo "could not fetch libc++'s headers from $llvm at $llvm_tag" >&2
        exit 1
    fi
    rm -rf "$fetched"
    ;;
*)
    mkdir -p "$cxx"
    cp -R "$LIBCXX_HEADERS/." "$cxx/"
    echo "libc++ headers: $LIBCXX_HEADERS" > "$out/SOURCE.libcxx"
    ;;
esac
if [ -d "$cxx" ] && [ ! -f "$cxx/__config_site" ]; then
    cat > "$cxx/__config_site" <<'SITE'
/* The configuration of the system's libc++ on macOS, for the sysroot. */
#ifndef _LIBCPP___CONFIG_SITE
#define _LIBCPP___CONFIG_SITE

#define _LIBCPP_ABI_VERSION 1
#define _LIBCPP_ABI_NAMESPACE __1
#define _LIBCPP_ABI_FORCE_ITANIUM 0
#define _LIBCPP_ABI_FORCE_MICROSOFT 0
#define _LIBCPP_HAS_THREADS 1
#define _LIBCPP_HAS_MONOTONIC_CLOCK 1
#define _LIBCPP_HAS_TERMINAL 1
#define _LIBCPP_HAS_MUSL_LIBC 0
#define _LIBCPP_HAS_THREAD_API_PTHREAD 1
#define _LIBCPP_HAS_THREAD_API_EXTERNAL 0
#define _LIBCPP_HAS_THREAD_API_WIN32 0
#define _LIBCPP_HAS_THREAD_API_C11 0
#define _LIBCPP_HAS_VENDOR_AVAILABILITY_ANNOTATIONS 0
#define _LIBCPP_HAS_FILESYSTEM 1
#define _LIBCPP_HAS_RANDOM_DEVICE 1
#define _LIBCPP_HAS_LOCALIZATION 1
#define _LIBCPP_HAS_UNICODE 1
#define _LIBCPP_HAS_WIDE_CHARACTERS 1
#define _LIBCPP_HAS_TIME_ZONE_DATABASE 0
#define _LIBCPP_INSTRUMENTED_WITH_ASAN 0
#define _LIBCPP_PSTL_BACKEND_LIBDISPATCH
#define _LIBCPP_HARDENING_MODE_DEFAULT _LIBCPP_HARDENING_MODE_NONE

#endif
SITE
fi

arch="arm64\",\"x86_64"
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
    echo "headers and symbol lists: this repository at $(git rev-parse HEAD 2>/dev/null || echo unknown)"
    echo "declarations: the macOS $(xcrun --sdk macosx --show-sdk-version) SDK's"
    cat "$out/SOURCE.libcxx" 2>/dev/null || echo "libc++ headers: none"
} > "$out/SOURCE"
rm -f "$out/SOURCE.libcxx"
echo "$root"
