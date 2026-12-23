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
docker run --rm -e OWNER="$(id -u):$(id -g)" -e FLAKE="$ref" -v "$work:/work" "$image" sh -euc '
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
    # Link stubs for CoreFoundation and Foundation, from their exports, by
    # LLVM'"'"'s llvm-readtapi from the nixpkgs PureDarwin builds with.
    llvm=$(nix build --no-link --print-out-paths --inputs-from "$FLAKE" nixpkgs#llvm | head -n 1)
    for dylib in /work/5/usr/lib/libCoreFoundation.dylib /work/6/usr/lib/libFoundation.dylib; do
        "$llvm/bin/llvm-readtapi" --stubify "$dylib"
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
find "$root/usr/lib" -name '*.dylib' | while read -r dylib; do
    rm -f "${dylib%.dylib}.tbd"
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

# Clang module maps, written for this sysroot. A map the SDK already has is kept.
write_map() { # <file> <contents>
    [ -f "$1" ] && return
    mkdir -p "$(dirname "$1")"
    printf '%s\n' "$2" > "$1"
}
for name in CoreFoundation Foundation; do
    [ -f "$frameworks/$name.framework/Headers/$name.h" ] || continue
    write_map "$frameworks/$name.framework/Modules/module.modulemap" "framework module $name [extern_c] [system] {
    umbrella header \"$name.h\"
    export *
    module * { export * }
}"
done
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
if [ -f "$root/usr/include/dispatch/dispatch.h" ]; then
    write_map "$root/usr/include/dispatch/module.modulemap" "module Dispatch [system] [extern_c] {
    umbrella header \"dispatch.h\"
    export *
}"
fi

# What the Swift driver and clang read for the SDK's version.
version=26.5
cat > "$root/SDKSettings.json" <<JSON
{"CanonicalName":"macosx$version","DisplayName":"Darwin sysroot $version","Version":"$version","MaximumDeploymentTarget":"$version.99","DefaultDeploymentTarget":"15.0","SupportedTargets":{"macosx":{"Archs":["$arch"],"DefaultDeploymentTarget":"15.0","MinimumDeploymentTarget":"10.13","MaximumDeploymentTarget":"$version.99","PlatformFamilyName":"macOS","LLVMTargetTripleSys":"macos","LLVMTargetTripleVendor":"apple"}}}
JSON

{
    echo "PureDarwin $ref"
    echo "system $system"
    paste -d ' ' <(printf '%s\n' "${attributes[@]}") "$work/paths"
} > "$out/SOURCE"
rm -rf "$work"
echo "$root"
