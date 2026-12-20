#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
: "${TKP_ROOT:?Set TKP_ROOT to the tunki-platform checkout}"
: "${TKP_LIB:?Set TKP_LIB to the directory with libTunkiPlatform.dylib}"
out="${BUILD_DIR:-$PWD/build}/Metal.framework/Versions/A"
mkdir -p "$out"
swiftc -emit-library -module-name Metal -I "$TKP_ROOT/include" -L "$TKP_LIB" -lTunkiPlatform \
    -Xlinker -not_for_dyld_shared_cache -Xlinker -install_name -Xlinker /System/Library/Frameworks/Metal.framework/Versions/A/Metal \
    Sources/*.swift -o "$out/Metal"
ln -sfn A "$out/../Current"
ln -sfn Versions/Current/Metal "$out/../../Metal"
