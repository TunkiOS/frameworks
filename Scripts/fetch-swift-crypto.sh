#!/bin/bash
# Fetches swift-crypto (Apache-2.0) at the commit named here and applies this repository's patch to it. On
# Apple platforms the package gives its work to CryptoKit, which is over Security: Security itself needs the
# cryptography that comes with the package.
#
# Usage: Scripts/fetch-swift-crypto.sh
#   writes .build/patched/swift-crypto and prints its path.
set -eu
cd "$(dirname "$0")/.."

commit=da9d28d69ebe3894b18376c8f2395c2f37b8448f # 4.5.2, as in Package.swift
patch=$PWD/Frameworks/Security/Private/swift-crypto.patch
out=$PWD/.build/patched/swift-crypto
stamp="$commit $(cksum < "$patch")"
if [ "$(cat "$out/.fetched" 2>/dev/null || true)" != "$stamp" ]; then
    rm -rf "$out"
    mkdir -p "$out"
    git -C "$out" init -q
    git -C "$out" fetch -q --depth 1 https://github.com/apple/swift-crypto.git "$commit"
    git -C "$out" -c advice.detachedHead=false checkout -q FETCH_HEAD
    git -C "$out" apply "$patch"
    echo "$stamp" > "$out/.fetched"
fi
echo "$out"
