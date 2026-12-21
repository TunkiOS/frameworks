#!/bin/bash
# Makes link stubs (.tbd) of the machine's libraries for another macOS
# architecture, so that a framework can be built for it on a Mac whose
# Homebrew has the libraries for its own architecture only (the x86_64
# frameworks on an arm64 Mac). Each stub lists the library's exported symbols
# and install name, and its pkg-config file is copied with its libdir pointing
# at the stubs; put <output>/pkgconfig first in PKG_CONFIG_PATH. The library
# itself must be installed for that architecture where the framework runs.
#
# Usage: Scripts/library-stubs.sh <arch> <output directory> <pkg-config name>...
set -eu
[ $# -ge 3 ] || { echo "usage: $0 <arch> <output directory> <pkg-config name>..." >&2; exit 1; }
arch=$1
out=$2
shift 2
mkdir -p "$out/lib" "$out/pkgconfig"
out=$(cd "$out" && pwd)
for package in "$@"; do
    libdir=$(pkg-config --variable=libdir "$package")
    pc=$(pkg-config --path "$package")
    for flag in $(pkg-config --libs-only-l "$package"); do
        library=lib${flag#-l}
        # The flags of the packages it requires are those packages' own.
        [ -f "$libdir/$library.dylib" ] || continue
        xcrun tapi stubify "$libdir/$library.dylib" -o "$out/lib/$library.tbd"
        sed -E -i '' "s/\"target\":\"[a-z0-9_]+-macos\"/\"target\":\"$arch-macos\"/g" "$out/lib/$library.tbd"
    done
    sed -E "s|^libdir=.*|libdir=$out/lib|" "$pc" > "$out/pkgconfig/$(basename "$pc")"
done
