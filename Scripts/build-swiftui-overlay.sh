#!/bin/bash
# Builds one of SwiftUI's cross-import overlays on a Mac with Xcode:
# Frameworks/<Module>, the framework a framework's SwiftUI API is in
# (_MapKit_SwiftUI's Map, say), compiled as the module <Module> with library
# evolution against this repository's SwiftUI, not the SDK's, and in
# SwiftUI's package, so it can reach what SwiftUI keeps to its package (the
# initializer ForEach is built with, for content other than views). It is
# linked to the SwiftUI.framework and SwiftUICore.framework
# Scripts/build-swiftui.sh built, which must be run first for the same target
# and configuration, and written as
# <Module>.framework in the directory given, with the install name Apple's
# has, so programs built against the SDK bind to it.
#
# Usage: [OVERLAY_TARGET=<triple>] [CONFIGURATION=release] Scripts/build-swiftui-overlay.sh <Module> [output directory]
#   default output: .build/swift-runtime, where build-swiftui.sh's output
#   is by default. The output directory must hold those two frameworks.
#   default target: arm64-apple-ios18.0; also arm64-apple-macos15.0,
#   x86_64-apple-macos15.0 and the -macabi targets build-swiftui.sh takes.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ "$(uname)" = Darwin ] || { echo "needs macOS with Xcode" >&2; exit 1; }
[ $# -ge 1 ] || { echo "usage: $0 <Module> [output directory]" >&2; exit 1; }

module=$1
src=Frameworks/$module
[ -d "$src/Sources" ] || { echo "$src/Sources: no such framework" >&2; exit 1; }
root=$PWD
out=${2:-.build/swift-runtime}
case $out in /*) ;; *) out=$root/$out ;; esac
target=${OVERLAY_TARGET:-arm64-apple-ios18.0}
case $target in *-macos* | *-macabi) platform=macosx ;; *-simulator) platform=iphonesimulator ;; *) platform=iphoneos ;; esac
platform=${OVERLAY_PLATFORM:-$platform}
sdk=$(darwin_sdk "$platform")
configuration=${CONFIGURATION:-debug}
work=$root/.build/swiftui/$target
package=$root/Frameworks/SwiftUI
swiftui=$out/SwiftUI.framework/SwiftUI
# SwiftUI re-exports it. It is named to the linker too, which would look the
# re-exported library up in the SDK and find Apple's.
swiftuicore=$out/SwiftUICore.framework/SwiftUICore
products=$(find "$work/spm" -maxdepth 3 -type d -path "*/$configuration/Modules" 2>/dev/null | head -n 1)
[ -e "$swiftui" ] && [ -e "$swiftuicore" ] && [ -n "$products" ] || {
    echo "build SwiftUI first: OVERLAY_TARGET=$target CONFIGURATION=$configuration Scripts/build-swiftui.sh $out" >&2
    exit 1
}

# Mac Catalyst's frameworks are under the macOS SDK's System/iOSSupport, and
# macOS's and Catalyst's are versioned.
install= ui_framework=UIKit binary_path=$module
flags=()
case $target in
*-macos*)
    ui_framework=AppKit
    binary_path=Versions/A/$module ;;
*-macabi)
    support=$sdk/System/iOSSupport
    install=/System/iOSSupport
    binary_path=Versions/A/$module
    flags+=(-Fsystem "$support/System/Library/Frameworks" -I "$support/usr/lib/swift" -L "$support/usr/lib/swift"
            -Xcc -isystem -Xcc "$support/usr/include" -Xcc -iframework -Xcc "$support/System/Library/Frameworks") ;;
esac

# The C modules SwiftUI's Swift modules import, as its package lays them out.
for each in CSwiftUI SwiftUI_SPI AttributeGraphCxx/include Platform/include Utilities/include RenderBoxCxx/include; do
    flags+=(-Xcc "-fmodule-map-file=$package/Sources/$each/module.modulemap" -Xcc "-I$package/Sources/$each")
done
optimize=-Onone
[ "$configuration" = release ] && optimize=-O

mkdir -p "$out/$module.framework"
sources=()
while IFS= read -r file; do sources+=("$file"); done < <(find "$src/Sources" -name '*.swift' | sort)
# The package's own copies of the SDK's interfaces (build-swiftui.sh's sdk
# directory) come before the SDK's, as for SwiftUI itself.
darwin_swiftc "$platform" -target "$target" -sdk "$sdk" -module-name "$module" -parse-as-library \
    -enable-library-evolution -swift-version 5 "$optimize" -wmo -package-name swiftui \
    -I "$work/sdk" -I "$products" -Xcc -DSWIFTUI_LINK_COREUI=0 "${flags[@]}" \
    -emit-library -emit-module -emit-module-path "$work/overlays/$module.swiftmodule" \
    "${sources[@]}" "$swiftui" "$swiftuicore" -framework "$ui_framework" \
    -Xlinker -install_name -Xlinker "$install/System/Library/Frameworks/$module.framework/$binary_path" \
    -Xlinker -not_for_dyld_shared_cache \
    -o "$out/$module.framework/$module"
if [ "$binary_path" != "$module" ]; then
    mkdir -p "$out/$module.framework/Versions/A"
    ln -sfn "../../$module" "$out/$module.framework/Versions/A/$module"
fi
echo "$out/$module.framework/$module"
