#!/bin/bash
# Checks a Linux build setup for Darwin (Docker/darwin-cross and the sysroot
# from Scripts/darwin-sysroot.sh): compiles and links a C program and an
# Objective-C dynamic library that uses Foundation, for arm64-apple-macos15.0,
# and checks that the Mach-O files say what a Mac build would: the platform
# and deployment target, the install name, the libraries they load from their
# system paths, and a code signature.
#
# Usage: Scripts/test-darwin-cross.sh
#   DARWIN_SYSROOT and DARWIN_CCTOOLS as Scripts/darwin-toolchain.sh reads them.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh

target=arm64-apple-macos15.0
sdk=$(darwin_sdk macosx)
otool=$(darwin_find otool)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0
expect() { # <description> <file> <pattern>
    if grep -q -- "$3" "$2"; then
        echo "ok: $1"
    else
        echo "FAIL: $1 (no \"$3\")"
        sed 's/^/    /' "$2"
        failures=$((failures + 1))
    fi
}

cat > "$work/main.c" <<'C'
#include <stdio.h>
#include <string.h>
int main(int argc, char **argv) {
    printf("%zu\n", strlen(argv[0]));
    return argc == 1 ? 0 : 1;
}
C
darwin_clang macosx -target "$target" -isysroot "$sdk" "$work/main.c" -o "$work/main"

cat > "$work/Greeting.m" <<'OBJC'
#import <Foundation/Foundation.h>
@interface DCGreeting : NSObject
+ (NSString *)greetingFor:(NSString *)name;
@end
@implementation DCGreeting
+ (NSString *)greetingFor:(NSString *)name {
    return [NSString stringWithFormat:@"hello, %@", name];
}
@end
OBJC
darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -dynamiclib \
    -install_name /usr/local/lib/libGreeting.dylib -framework Foundation \
    "$work/Greeting.m" -o "$work/libGreeting.dylib"

for binary in main libGreeting.dylib; do
    "$otool" -l "$work/$binary" > "$work/$binary.load"
    "$otool" -L "$work/$binary" > "$work/$binary.libs"
    expect "$binary is for macOS" "$work/$binary.load" "platform 1"
    expect "$binary targets macOS 15.0" "$work/$binary.load" "minos 15.0"
    expect "$binary is signed" "$work/$binary.load" "LC_CODE_SIGNATURE"
    expect "$binary loads libSystem" "$work/$binary.libs" "/usr/lib/libSystem.B.dylib"
done
expect "libGreeting.dylib has its install name" "$work/libGreeting.dylib.load" "name /usr/local/lib/libGreeting.dylib"
expect "libGreeting.dylib loads Foundation" "$work/libGreeting.dylib.libs" \
    "/System/Library/Frameworks/Foundation.framework/Versions/C/Foundation"
expect "libGreeting.dylib loads libobjc" "$work/libGreeting.dylib.libs" "/usr/lib/libobjc.A.dylib"
llvm-nm -gU "$work/libGreeting.dylib" > "$work/exports"
expect "libGreeting.dylib exports its class" "$work/exports" "_OBJC_CLASS_\$_DCGreeting"

[ "$failures" = 0 ] || { echo "$failures check(s) failed"; exit 1; }
echo "all checks passed"
