#!/bin/bash
# Tests QTKit on macOS: an Objective-C program over the built framework, the same program
# over the system's framework where that still answers (it is x86_64 only, and its stub is
# in the SDK), a program over movies, which the system's framework no longer opens, another
# over the movie view and layer, one over the capture classes, one over the exports no header
# declares, and a program compiled with the
# framework's sources for the objects only it makes, which also captures from a made-up device.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
out=.build/qtkit-tests
sdk=$(darwin_sdk macosx)
case $(uname -m) in arm64) arch=arm64 ;; *) arch=x86_64 ;; esac
target=$arch-apple-macos15.0
FRAMEWORK_TARGET=$target FRAMEWORK_INSTALL_NAME=@rpath/QTKit.framework/QTKit \
    Scripts/build-implemented-framework.sh QTKit "$out" >/dev/null
rpath=(-Xlinker -rpath -Xlinker "$PWD/$out")

darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" -fobjc-arc -fmodules -Wall -Werror \
    Frameworks/QTKit/Tests/Values.m -framework QTKit -framework AppKit -framework QuartzCore "${rpath[@]}" -o "$out/Values"
"$out/Values"

darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" -fobjc-arc -fmodules -Wall -Werror -Wno-deprecated-declarations \
    Frameworks/QTKit/Tests/Movies.m -framework QTKit -framework AppKit -framework CoreImage -framework CoreVideo -framework OpenGL "${rpath[@]}" -o "$out/Movies"
"$out/Movies" 2> "$out/Movies.log" || { grep '^Movies.m\|failed\|error' "$out/Movies.log" >&2; exit 1; }

darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" -fobjc-arc -fmodules -Wall -Werror -Wno-deprecated-declarations \
    Frameworks/QTKit/Tests/View.m -framework QTKit -framework AppKit -framework CoreImage -framework QuartzCore "${rpath[@]}" -o "$out/View"
"$out/View" 2> "$out/View.log" || { grep '^View.m\|failed\|error' "$out/View.log" >&2; exit 1; }

darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" -fobjc-arc -fmodules -Wall -Werror -Wno-deprecated-declarations \
    Frameworks/QTKit/Tests/Export.m -framework QTKit -framework AppKit "${rpath[@]}" -o "$out/Export"
"$out/Export" 2> "$out/Export.log" || { grep '^Export.m\|failed\|error' "$out/Export.log" >&2; exit 1; }

darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" -fobjc-arc -fmodules -Wall -Werror \
    Frameworks/QTKit/Tests/Capture.m -framework QTKit -framework AppKit -framework AVFoundation "${rpath[@]}" -o "$out/Capture"
"$out/Capture"

darwin_clang macosx -target "$target" -isysroot "$sdk" -F "$out" -fobjc-arc -fmodules -Wall -Werror -Wno-deprecated-declarations \
    Frameworks/QTKit/Tests/Undeclared.m -framework QTKit -framework AppKit -framework CoreMedia "${rpath[@]}" -o "$out/Undeclared"
"$out/Undeclared"

darwin_clang macosx -target "$target" -isysroot "$sdk" -fobjc-arc -fmodules -Wall -Werror -c Frameworks/QTKit/Tests/Internal/Raised.m -o "$out/Raised.o"
darwin_swiftc macosx -target "$target" -sdk "$sdk" -swift-version 5 -module-name QTKit -import-underlying-module \
    -F "$out" -I "$out/.package-modules" Frameworks/QTKit/Sources/*.swift Frameworks/QTKit/Tests/Internal/*.swift \
    "$out"/.objects/QTKit/*.o "$out/Raised.o" "${rpath[@]}" -o "$out/Objects"
"$out/Objects"

stub=$sdk/System/Library/Frameworks/QTKit.framework/QTKit.tbd
if [ -f "$stub" ] && arch -x86_64 /usr/bin/true 2>/dev/null; then
    for name in Values Capture Undeclared; do
        darwin_clang macosx -target x86_64-apple-macos15.0 -isysroot "$sdk" -F "$out" -fobjc-arc -fmodules -DCOMPARE_SYSTEM \
            -c Frameworks/QTKit/Tests/$name.m -o "$out/System$name.o"
        darwin_clang macosx -target x86_64-apple-macos15.0 -isysroot "$sdk" "$out/System$name.o" "$stub" \
            -framework AppKit -framework QuartzCore -framework Foundation -framework AVFoundation -framework CoreMedia -o "$out/System$name"
        "$out/System$name"
    done
    echo "The system's QTKit agrees"
fi
