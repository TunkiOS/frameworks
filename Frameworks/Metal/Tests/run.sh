#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${TKP_ROOT:?Set TKP_ROOT to tunki-platform}"
target=()
if [[ -n ${METAL_TEST_TARGET:-} ]]; then target=(-target "$METAL_TEST_TARGET"); fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
clang ${target[@]+"${target[@]}"} -I "$TKP_ROOT/include" -c Tests/Fixture.c -o "$tmp/fixture.o"
# Keep descriptor class names separate from Metal loaded by system Foundation.
for file in Sources/*.swift; do
    sed -E 's/@objc\((MTL[A-Za-z]+Descriptor)\)/@objc(Fixture\1)/' "$file" >"$tmp/${file##*/}"
done
swiftc ${target[@]+"${target[@]}"} -emit-library -module-name Metal -I "$TKP_ROOT/include" "$tmp"/*.swift "$tmp/fixture.o" -o "$tmp/libFixture.dylib"
clang ${target[@]+"${target[@]}"} -DMTLTextureDescriptor=FixtureMTLTextureDescriptor \
    -DMTLVertexDescriptor=FixtureMTLVertexDescriptor \
    -DMTLRenderPipelineDescriptor=FixtureMTLRenderPipelineDescriptor \
    -DMTLDepthStencilDescriptor=FixtureMTLDepthStencilDescriptor \
    -DMTLRenderPassDescriptor=FixtureMTLRenderPassDescriptor -fobjc-arc -framework Foundation Tests/Client.m "$tmp/libFixture.dylib" -o "$tmp/client"
"$tmp/client"
