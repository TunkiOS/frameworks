#!/bin/bash
# Builds the C libraries under Core Text's engine for a target that Homebrew has none for, Mac Catalyst: HarfBuzz,
# FreeType and FontConfig, from their releases, unchanged. The sources are fetched, checked against the checksums
# below and kept in .build, as the result is; nothing of them is in this repository. Their versions and licenses
# are in Frameworks/CoreText/README.md.
#
# Usage: Scripts/build-font-libraries.sh <triple> [output directory]
#   triple: arm64-apple-ios18.0-macabi or x86_64-apple-ios18.0-macabi, whose libraries are for macOS as well, as
#   the system's own are, or a macOS one.
#   default output: .build/font-libraries/<triple>
# Prints the directory of their pkg-config files, to put first in PKG_CONFIG_PATH. Libraries that are already
# built are used again. It needs meson, ninja and pkg-config.
#
# FreeType draws fonts that have Apple's hvgl table with the system's libhvf, where the SDK has it. FONT_LIBRARIES_HVF=disabled
# builds it without, for a system that has no such library: it then links only the libraries named below.
set -euo pipefail
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -ge 1 ] || { echo "usage: $0 <triple> [output directory]" >&2; exit 1; }
target=$1
out=${2:-.build/font-libraries/$target}
arch=${target%%-*}
case $target in
*-macabi) platforms="'-target', '$arch-apple-macos15.0', '-darwin-target-variant', '$target'" ;;
*-macos*) platforms="'-target', '$target'" ;;
*) echo "$target: the font libraries are built for macOS and Mac Catalyst only" >&2; exit 1 ;;
esac

# <name and version> <SHA-256> <address>
libraries="
freetype-2.15.0 93cd47eb719c325107f2d3cf087d06299e944c3b48a40b55537302304dea1dd5 https://downloads.sourceforge.net/project/freetype/freetype2/2.15.0/freetype-2.15.0.tar.xz
harfbuzz-15.2.0 e2ec49090744383cdbe7df808c1cedaafba06a97be8dc4211fe546ba585f12cb https://github.com/harfbuzz/harfbuzz/releases/download/15.2.0/harfbuzz-15.2.0.tar.xz
fontconfig-2.18.4 cecf4125622ed674d5630b6deaeff43e3695afe197bdcc560363a1820d858112 https://gitlab.freedesktop.org/fontconfig/fontconfig/-/archive/2.18.4/fontconfig-2.18.4.tar.gz
"
sdk=$(darwin_sdk macosx)
mkdir -p "$out"
out=$(cd "$out" && pwd)
# What the libraries were built from: this script, for this target and SDK, in this place.
hvf=${FONT_LIBRARIES_HVF:-auto}
case $hvf in auto | enabled | disabled) ;; *) echo "FONT_LIBRARIES_HVF is auto, enabled or disabled" >&2; exit 1 ;; esac
recipe=$(cat "$0" - <<<"$target $sdk $out $hvf" | shasum -a 256 | cut -d' ' -f1)
if [ "$(cat "$out/recipe" 2>/dev/null)" = "$recipe" ]; then
    echo "$out/lib/pkgconfig"
    exit 0
fi
for tool in meson ninja pkg-config; do
    command -v "$tool" >/dev/null || { echo "$0 needs $tool (brew install meson ninja pkgconf)" >&2; exit 1; }
done
rm -rf "$out"
mkdir -p "$out/build"

sources=$PWD/.build/font-library-sources
mkdir -p "$sources"
while read -r library checksum address; do
    [ -n "$library" ] || continue
    archive=$sources/$library.tar
    if ! echo "$checksum  $archive" | shasum -a 256 -c - >/dev/null 2>&1; then
        curl -fsSL --retry 3 -o "$archive" "$address"
        echo "$checksum  $archive" | shasum -a 256 -c - >&2
    fi
    tar -xf "$archive" -C "$out/build"
done <<<"$libraries"

case $arch in arm64) family=aarch64 cpu=", '-mcpu=apple-a7'" ;; *) family=$arch cpu= ;; esac
cat > "$out/build/target.ini" <<INI
[binaries]
c = ['$(darwin_find clang)', $platforms, '-isysroot', '$sdk'$cpu]
cpp = ['$(darwin_find clang++)', $platforms, '-isysroot', '$sdk'$cpu]
ar = '$(darwin_find ar)'
strip = '$(darwin_find strip)'
install_name_tool = '$(darwin_find install_name_tool)'
pkg-config = 'pkg-config'

[properties]
pkg_config_libdir = '$out/lib/pkgconfig'
needs_exe_wrapper = true

[host_machine]
system = 'darwin'
cpu_family = '$family'
cpu = '$arch'
endian = 'little'
INI

# Only what the system has is used beside them: expat, zlib and bzip2.
build() {
    local name=$1 log=$out/build/$1.log
    shift
    local tree=("$out/build/$name"-[0-9]*)
    {
        meson setup "$out/build/$name" "${tree[0]}" --cross-file "$out/build/target.ini" --prefix "$out" --libdir lib \
            --buildtype release --default-library shared --wrap-mode nofallback "$@" &&
            meson install -C "$out/build/$name"
    } >"$log" 2>&1 || { tail -40 "$log" >&2; echo "$name wasn't built" >&2; return 1; }
}
build freetype -Dharfbuzz=disabled -Dbrotli=disabled -Dpng=disabled -Dzlib=system -Dbzip2=enabled -Dhvf="$hvf"
build harfbuzz -Dfreetype=enabled -Dglib=disabled -Dgobject=disabled -Dcairo=disabled -Dchafa=disabled -Dicu=disabled \
    -Dpng=disabled -Dzlib=disabled -Draster=disabled -Dvector=disabled -Dgpu=disabled -Dgpu_demo=disabled -Dsubset=disabled \
    -Dtests=disabled -Dintrospection=disabled -Ddocs=disabled -Dutilities=disabled &
harfbuzz=$!
# The fonts are the system's, the user's and those the system downloads: the last are in a folder that has a number,
# of which the highest is the current one.
downloaded=$(ls -d /System/Library/AssetsV2/com_apple_MobileAsset_Font[0-9]* 2>/dev/null | sort -V | tail -1)
build fontconfig -Ddefault-fonts-dirs=/System/Library/Fonts,/Library/Fonts,"~/Library/Fonts" -Dadditional-fonts-dirs="${downloaded:-no}" -Ddoc=disabled -Dnls=disabled -Dtests=disabled -Dtools=disabled -Dcache-build=disabled \
    -Dxml-backend=expat -Dcache-dir="$out/cache"
wait "$harfbuzz"
# Installing them changes their install names, which leaves them unsigned.
for library in "$out"/lib/*.dylib; do
    [ -L "$library" ] || codesign --force --sign - "$library" 2>/dev/null
done
rm -rf "$out/build"
echo "$recipe" > "$out/recipe"
echo "$out/lib/pkgconfig"
