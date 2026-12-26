#!/bin/bash
# Assembles a Darwin sysroot for building this repository's libraries on
# Linux, on Linux or a Mac, without Xcode or an SDK.
#
# The headers (the C library, libdispatch, the Objective-C runtime,
# CoreFoundation and Foundation) are this repository's own, written by hand
# in Sysroot/, and declare what the code built against them uses (see
# Sysroot/README.md). Link stubs are written from Sysroot/exports. Nothing in
# the sysroot is a library: what is built against it links through the stubs,
# and loads the system's libraries where it runs.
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

out=${1:-.build/darwin-sysroot}
llvm=${LLVM_PROJECT:-https://github.com/swiftlang/llvm-project}
llvm_tag=${LLVM_PROJECT_TAG:-swift-6.4.4-RELEASE}

mkdir -p "$out"
out=$(cd "$out" && pwd)
root=$out/MacOSX.sdk
rm -rf "$root"
mkdir -p "$root/usr/lib" "$root/System/Library/Frameworks"
frameworks=$root/System/Library/Frameworks

cp -R Sysroot/usr/include "$root/usr/include"
cp -R Sysroot/System/Library/Frameworks/. "$frameworks/"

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
    if git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$llvm_tag" --filter=blob:none --sparse "$llvm" "$fetched" &&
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
    cat "$out/SOURCE.libcxx" 2>/dev/null || echo "libc++ headers: none"
} > "$out/SOURCE"
rm -f "$out/SOURCE.libcxx"
echo "$root"
