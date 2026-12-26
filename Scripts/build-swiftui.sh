#!/bin/bash
# Builds SwiftUI.framework and SwiftUICore.framework on a Mac with Xcode,
# from Frameworks/SwiftUI and the frameworks under it (SwiftUICore,
# AttributeGraph, RenderBox): one Swift package, built for the target with
# library evolution, whose objects are linked into two libraries in the
# directory given. SwiftUICore has the core module, the attribute graph and
# the renderer, and links no UIKit or AppKit. SwiftUI has the rest and
# re-exports SwiftUICore, as the SDK's does. Each has the SDK's install name,
# so programs built against the SDK, which bind all of it to SwiftUI's or to
# SwiftUICore's, find it by the same Swift symbols.
#
# SwiftUICore.framework/Modules has the module's interface, for a framework
# that is built on SwiftUICore alone.
#
# Usage: [OVERLAY_TARGET=<triple>] Scripts/build-swiftui.sh [output directory]
#   default output: .build/swift-runtime
#   default target: arm64-apple-ios18.0. Others: arm64-apple-macos15.0 and
#   x86_64-apple-macos15.0 for macOS, x86_64-apple-ios18.0-macabi and
#   arm64-apple-ios18.0-macabi for Mac Catalyst.
#   CONFIGURATION=release builds optimized (default debug).
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ "$(uname)" = Darwin ] || { echo "needs macOS with Xcode" >&2; exit 1; }

root=$PWD
out=${1:-.build/swift-runtime}
case $out in /*) ;; *) out=$root/$out ;; esac
target=${OVERLAY_TARGET:-arm64-apple-ios18.0}
case $target in *-macos* | *-macabi) platform=macosx ;; *-simulator) platform=iphonesimulator ;; *) platform=iphoneos ;; esac
platform=${OVERLAY_PLATFORM:-$platform}
sdk=$(darwin_sdk "$platform")
configuration=${CONFIGURATION:-debug}
work=$root/.build/swiftui/$target
package=$root/Frameworks/SwiftUI
# The SDK's interfaces are arm64e's for arm64, and named without versions.
interface=$(echo "$target" | sed -E 's/(ios|macos)[0-9.]+/\1/')
sdk_interface=$(echo "$interface" | sed 's/^arm64-/arm64e-/')
frameworks=$sdk/System/Library/Frameworks
spm_system=(--build-system native) spm_target=(--triple "$target" --sdk "$sdk")
catalyst=() bound_at_load=() install= ui_framework=UIKit swiftui_path=SwiftUI core_path=SwiftUICore cpu_cc= cpu_swift=
case $target in arm64-*)
    # Dependencies with older deployment targets can pull in Xcode's Swift
    # 5.6 compatibility library, which uses Armv8.1 atomics; the current
    # Swift runtime is supplied on all of these targets.
    cpu_cc=', "-mcpu=apple-a7"'
    cpu_swift=', "-target-cpu", "apple-a7", "-disable-autolinking-runtime-compatibility"'
    spm_target+=(-Xswiftc -target-cpu -Xswiftc apple-a7 -Xswiftc -disable-autolinking-runtime-compatibility
                -Xcc -mcpu=apple-a7 -Xcxx -mcpu=apple-a7) ;;
esac
mkdir -p "$work" "$out/SwiftUICore.framework" "$out/SwiftUI.framework"
case $target in
*-macos*)
    ui_framework=AppKit
    swiftui_path=Versions/A/SwiftUI core_path=Versions/A/SwiftUICore ;;
*-macabi)
    support=$sdk/System/iOSSupport
    install=/System/iOSSupport
    swiftui_path=Versions/A/SwiftUI core_path=Versions/A/SwiftUICore
    frameworks=$support/System/Library/Frameworks
    # SwiftPM's default build system builds swift-syntax for the target
    # alone here, and the macro plugin, a host tool, then lacks it; the
    # native one builds every target for the host too. System/iOSSupport's
    # search paths go in a destination file, which covers the target's
    # compiles alone: given as -Xcc they would reach the host tools' builds
    # too, where its UIKit meets the Mac's AppKit.
    cat > "$work/destination.json" <<JSON
{
  "version": 1,
  "sdk": "$sdk",
  "toolchain-bin-dir": "$(dirname "$(xcrun -f swiftc)")",
  "target": "$target",
  "extra-cc-flags": ["-iframework", "$frameworks", "-isystem", "$support/usr/include"$cpu_cc],
  "extra-cpp-flags": ["-iframework", "$frameworks", "-isystem", "$support/usr/include"$cpu_cc],
  "extra-swiftc-flags": ["-Fsystem", "$frameworks", "-I", "$support/usr/lib/swift"$cpu_swift]
}
JSON
    spm_target=(--destination "$work/destination.json")
    # AppKit's view classes, which NSHostingView and NSViewRepresentable
    # name, and NSImage, which Image(nsImage:) takes, are bound where SwiftUI
    # is loaded: AppKit can't be linked here.
    for class in NSResponder NSView NSViewController NSImage; do
        bound_at_load+=(-Xlinker -U -Xlinker "_OBJC_CLASS_\$_$class" -Xlinker -U -Xlinker "_OBJC_METACLASS_\$_$class")
    done
    catalyst=(-Fsystem "$frameworks" -I "$support/usr/lib/swift" -L "$support/usr/lib/swift" -L "$support/usr/lib") ;;
esac

# What the packages use under other licenses (Apache 2.0) is fetched from
# the commits the vendored sources were taken from, into paths .gitignore
# lists, and given the vendored sources' names.
fetch() { # directory url commit
    [ -e "$1/.commit" ] && [ "$(cat "$1/.commit")" = "$3" ] && return
    rm -rf "$1"; mkdir -p "$1"
    git -C "$1" init -q
    git -C "$1" fetch -q --depth 1 "$2" "$3"
    git -C "$1" checkout -q FETCH_HEAD
    echo "$3" > "$1/.commit"
}
renamed() { # file: with the vendored sources' names
    perl -pe 's/\b(_*)IAG(?=[A-Z_])/$1AG/g; s/\b(_*)ORB(?=[A-Z_])/$1RB/g;
        s/OpenRenderBox/RenderBox/g; s/OPENRENDERBOX_/RENDERBOX_/g; s/ComputeCxx/AttributeGraphCxx/g' "$1"
}
originals=$root/.build/swiftui/originals
fetch "$root/Frameworks/AttributeGraph/Submodules/swift-runtime-headers" \
    https://github.com/jcmosc/swift-runtime-headers.git 626688ce65f43a83d5822532e1c9e85f92e21106
fetch "$originals/Compute" https://github.com/OpenSwiftUIProject/Compute.git 41ecaef85f8bd3f73c3ee42a253cc603fd8df0fe
fetch "$originals/OpenRenderBox" https://github.com/OpenSwiftUIProject/OpenRenderBox.git 905042eddc7c86d8f0a4c7a1a14c53e8e9e495f2
ag=$root/Frameworks/AttributeGraph/Sources
mkdir -p "$ag/AttributeGraphCxx/internalInclude/CoreFoundationPrivate"
renamed "$originals/Compute/Sources/Utilities/include/Utilities/SwiftBridging.h" > "$ag/Utilities/include/Utilities/SwiftBridging.h"
renamed "$originals/Compute/Sources/ComputeCxx/internalInclude/CoreFoundationPrivate/CFRuntime.h" \
    > "$ag/AttributeGraphCxx/internalInclude/CoreFoundationPrivate/CFRuntime.h"
renamed "$originals/Compute/Sources/ComputeCxx/include/ComputeCxx/IAGTargetConditionals.h" \
    > "$ag/AttributeGraphCxx/include/AttributeGraphCxx/AGTargetConditionals.h"
renamed "$originals/OpenRenderBox/Sources/OpenRenderBoxCxx/Base/ORBTargetConditionals.h" \
    > "$root/Frameworks/RenderBox/Sources/RenderBoxCxx/Base/RBTargetConditionals.h"

interfaces=$work/sdk
mkdir -p "$interfaces"
# Mac Catalyst's UIKit brings in AppKit's Swift module, which imports
# SwiftUICore too and uses nothing of it.
case $target in *-macabi|*-macos*)
    mkdir -p "$interfaces/AppKit.swiftmodule"
    grep -v '^import SwiftUICore$' "$sdk/System/Library/Frameworks/AppKit.framework/Modules/AppKit.swiftmodule/$sdk_interface.swiftinterface" \
        | sed 's/-target arm64e-apple-/-target arm64-apple-/' \
        > "$interfaces/AppKit.swiftmodule/$interface.swiftinterface" ;;
esac

# This repository's DeveloperToolsSupport, in place of the SDK's: SwiftUI
# reads its resources' names and bundles through its SPI. It is built first
# unless it is there and newer than its sources. SwiftUI binds to it by the
# framework's install name, which on macOS and Mac Catalyst is versioned:
# the link at Versions/A is where a program run with DYLD_FRAMEWORK_PATH
# finds this one, and not the system's, whose SPI differs.
dts_bundle=$out/DeveloperToolsSupport.framework
dts=$dts_bundle/DeveloperToolsSupport
if [ ! -f "$dts" ] || [ -n "$(find Frameworks/DeveloperToolsSupport -newer "$dts" -print -quit)" ]; then
    FRAMEWORK_TARGET=$target Scripts/build-implemented-framework.sh DeveloperToolsSupport "$out" >/dev/null
fi
case $target in *-macos* | *-macabi)
    mkdir -p "$dts_bundle/Versions/A"
    ln -sfn ../../DeveloperToolsSupport "$dts_bundle/Versions/A/DeveloperToolsSupport" ;;
esac
rm -rf "$interfaces/DeveloperToolsSupport.swiftmodule"
cp -R "$dts_bundle/Modules/DeveloperToolsSupport.swiftmodule" "$interfaces/DeveloperToolsSupport.swiftmodule"

# The SDK's Observation interface leaves out the SPI SwiftUI tracks views'
# reads with, which libswiftObservation exports; this copy declares it.
observation=$interfaces/Observation.swiftmodule
mkdir -p "$observation"
python3 -I - "$sdk/usr/lib/swift/Observation.swiftmodule/$sdk_interface.swiftinterface" \
    "$observation/$interface.swiftinterface" <<'PY'
import sys
s = open(sys.argv[1]).read()
anchor = "public struct ObservationTracking : Swift::Sendable {\n"
assert s.count(anchor) == 1
s = s.replace(anchor, anchor + """  @_spi(SwiftUI) public struct _AccessList : Swift::Sendable {
  }
  @_spi(SwiftUI) public static func _installTracking(_ tracking: Observation::ObservationTracking, willSet: (@Sendable (Observation::ObservationTracking) -> Swift::Void)? = nil, didSet: (@Sendable (Observation::ObservationTracking) -> Swift::Void)? = nil)
  @_spi(SwiftUI) public static func _installTracking(_ list: Observation::ObservationTracking._AccessList, onChange: @escaping @Sendable () -> Swift::Void)
  @_spi(SwiftUI) public init(_ list: Observation::ObservationTracking._AccessList?)
  @_spi(SwiftUI) public func cancel()
  @_spi(SwiftUI) public var changed: Swift::AnyKeyPath? {
    get
  }
""", 1)
s = s.replace("-target arm64e-apple-", "-target arm64-apple-")
open(sys.argv[2], "w").write(s)
PY

# Each target's object file, linked below, is written anew by the build;
# those of targets no longer built are cleared first.
spm() { (cd "$package" && swift build "${spm_system[@]}" -c "$configuration" --scratch-path "$work/spm" "${spm_target[@]}" "$@"); }
products=$(spm --show-bin-path)
find "$products" -name '*.o' -path '*.build/*' -delete 2>/dev/null || true
# SwiftUICore first: its interface is what UIKit's module, below, is made with.
spm -Xswiftc -I -Xswiftc "$interfaces" --target SwiftUICore
mkdir -p "$out/SwiftUICore.framework/Modules/SwiftUICore.swiftmodule"
# An attribute that names several of the package's availability names, which
# stand for the same systems, is printed with each system repeated, and the
# compiler refuses to read that back.
python3 -I - "$products/Modules/SwiftUICore.swiftinterface" \
    "$out/SwiftUICore.framework/Modules/SwiftUICore.swiftmodule/$interface.swiftinterface" <<'PY'
import re, sys
def once(match):
    return "@available(" + ", ".join(dict.fromkeys(match.group(1).split(", "))) + ")"
s = open(sys.argv[1]).read()
open(sys.argv[2], "w").write(re.sub(r"@available\(([^()\"]*, \*)\)", once, s))
PY
# UIKit is over SwiftUICore, whose EnvironmentKey its UITraitBridgedEnvironmentKey
# refines, and SwiftUI is over both. The compiler would make UIKit's module
# from the SDK's interface with the SDK's SwiftUICore, whose types would then be
# beside these. It is made here, with the one just built: with the framework's
# interface, since the package's own module needs the C modules under it, which
# making a module from an interface is not told of.
if [ "$ui_framework" = UIKit ]; then
    rm -rf "$interfaces/UIKit.swiftmodule"
    mkdir -p "$work/uikit" "$interfaces/UIKit.swiftmodule"
    sed 's/-target arm64e-apple-/-target arm64-apple-/' \
        "$frameworks/UIKit.framework/Modules/UIKit.swiftmodule/$sdk_interface.swiftinterface" > "$work/uikit/UIKit.swiftinterface"
    uikit_flags=()
    [ "${#catalyst[@]}" -eq 0 ] || uikit_flags=(-Fsystem "$frameworks" -I "$support/usr/lib/swift"
        -Xcc -iframework -Xcc "$frameworks" -Xcc -isystem -Xcc "$support/usr/include")
    xcrun --sdk "$platform" swiftc -frontend -compile-module-from-interface "$work/uikit/UIKit.swiftinterface" \
        -module-name UIKit -target "$target" -sdk "$sdk" -module-cache-path "$work/uikit/cache" \
        -downgrade-typecheck-interface-error -I "$interfaces" -F "$out" ${uikit_flags[@]+"${uikit_flags[@]}"} \
        -o "$interfaces/UIKit.swiftmodule/$interface.swiftmodule"
fi
spm -Xswiftc -I -Xswiftc "$interfaces" --product SwiftUI
# The native build system leaves out the C++ targets that nothing imports
# as a module; they are built by name.
for each in Platform Utilities; do spm -Xswiftc -I -Xswiftc "$interfaces" --target "$each"; done

# The text classes SwiftUICore uses are UIFoundation's, which UIKit and AppKit
# are over. The SDK has no stub of it to link, so this repository's is built
# and linked by the system's install name. It stays out of the output
# directory: a program run on a Mac with that directory in
# DYLD_FRAMEWORK_PATH would give it to the system's AppKit too, which calls
# members of the system's own that this one does not have.
uifoundation=$work/link/UIFoundation.framework/UIFoundation
if [ ! -f "$uifoundation" ] || [ -n "$(find Frameworks/UIFoundation -newer "$uifoundation" -print -quit)" ]; then
    FRAMEWORK_TARGET=$target Scripts/build-implemented-framework.sh UIFoundation "$work/link" >/dev/null
fi

# The objects of the frameworks' own targets, by image; swift-syntax's and
# the macros' are the host's. libswiftDemangle, which the iOS SDK does not
# ship, links through a stub of the exports AttributeGraph uses.
objects() { # list modules: the object files of the modules, for the linker
    find "$products" -name '*.o' | grep -E "/($2)\.build/" | sed 's/.*/"&"/' > "$work/$1"
}
objects core-objects.txt 'SwiftUICore|SwiftUI_SPI|AttributeGraph|AttributeGraphCxx|AttributeGraphCxxSwiftSupport|Platform|Utilities|RenderBox|RenderBoxCxx'
objects ui-objects.txt 'SwiftUI|CSwiftUI|ScrollPhysics'
core=$out/SwiftUICore.framework/SwiftUICore
ui=$out/SwiftUI.framework/SwiftUI
# On iOS and Mac Catalyst SwiftUI re-exports UIKit too, as the SDK's does. What
# UIKit declares and SwiftUI did before, UITraitBridgedEnvironmentKey, is found
# by its old address through that: the SDK's UIKit stub sends a program built
# for a system before 26.0 to SwiftUI for its symbols ($ld$previous). This
# library is SwiftUI, and is linked with a copy of the stub without those
# entries: with them the linker binds the symbols to SwiftUI itself, which does
# not define them. The copy's directory is searched before the SDK's.
kit=(-framework "$ui_framework") stubs=()
if [ "$ui_framework" = UIKit ]; then
    mkdir -p "$work/stubs/UIKit.framework"
    python3 -I - "$frameworks/UIKit.framework/UIKit.tbd" "$work/stubs/UIKit.framework/UIKit.tbd" <<'PY'
import re, sys
stub = open(sys.argv[1]).read()
moved = r"'\$ld\$previous\$[^' ]*/SwiftUI\$[^' ]*UITraitBridgedEnvironmentKey[^' ]*'"
stub, count = re.subn(moved + r",\s*|,\s*" + moved, "", stub)
assert count and not re.search(moved, stub)
open(sys.argv[2], "w").write(stub)
PY
    kit=(-Xlinker -reexport_framework -Xlinker UIKit) stubs=(-F "$work/stubs")
fi
link() { # output objects install-name linker arguments...
    local output=$1 list=$2 name=$3
    shift 3
    xcrun --sdk "$platform" swiftc -target "$target" -sdk "$sdk" ${stubs[@]+"${stubs[@]}"} ${catalyst[@]+"${catalyst[@]}"} \
        -emit-library "@$work/$list" "$@" \
        -framework CoreServices -framework QuartzCore -framework CoreText -lAccessibility -lc++ \
        -Xlinker -reexport_framework -Xlinker CoreTransferable -Xlinker -reexport_library -Xlinker "$dts" \
        -Xlinker -install_name -Xlinker "$name" -Xlinker -not_for_dyld_shared_cache -Xlinker -ObjC \
        -o "$output"
}
# Mac Catalyst has no SwiftUICore of its own in the SDK: its SwiftUI, in
# System/iOSSupport, links the one at macOS's path, one library for both. These
# sources choose between UIKit and AppKit when they are compiled, so each
# target has its own here, by the same name. The linker refuses that name for
# a library of Mac Catalyst's alone, and it is given after the link.
link_core() {
    link "$core" core-objects.txt @rpath/SwiftUICore.framework/SwiftUICore -Xlinker -headerpad_max_install_names \
        "$uifoundation" -L "$root/Frameworks/AttributeGraph/Stubs" -lswiftDemangle "$@"
    xcrun install_name_tool -id "/System/Library/Frameworks/SwiftUICore.framework/$core_path" "$core"
}
link_ui() {
    link "$ui" ui-objects.txt "$install/System/Library/Frameworks/SwiftUI.framework/$swiftui_path" \
        -Xlinker -reexport_library -Xlinker "$core" "${kit[@]}" ${bound_at_load[@]+"${bound_at_load[@]}"} "$@"
}
link_core
if otool -L "$core" | grep -E '/(UIKit|UIKitCore|AppKit|SwiftUI)\.framework/' >&2; then
    echo "SwiftUICore links a framework that is over it" >&2
    exit 1
fi
link_ui

# SwiftUI's extensions on SwiftUICore's types (EnvironmentValues, Text...)
# are another module's to the compiler, so their members mangle as
# extension members ("…ValuesVAAE10scenePhase…"). In the SDK, SwiftUICore's
# types are originally SwiftUI's, so SwiftUI's own extensions mangle as the
# type's members ("…ValuesV10scenePhase…"), and apps bind those names. Each
# such member gets that name too, where it demangles to the same
# declaration. An alias is in the image of the symbol it names.
exported() { nm -gU "$1" | awk '{print $NF}'; }
exported "$core" > "$work/core-exports.txt"
exported "$ui" > "$work/ui-exports.txt"
aliases() { # exports-of-the-image exports-of-the-other
    python3 -I - "$1" "$2" <<'PY'
import re, subprocess, sys
pairs = []
symbols = open(sys.argv[1]).read().split()
# A name either image already defines (the core module declares the member
# too) is not aliased: it would be defined twice.
defined = set(symbols) | set(open(sys.argv[2]).read().split())
for symbol in symbols:
    match = re.match(r"^(_\$s7SwiftUI\d+[A-Za-z_0-9]*?[VCO])AAE(.+)$", symbol)
    if match and match.group(1) + match.group(2) not in defined:
        pairs.append((symbol, match.group(1) + match.group(2)))
def demangled(names):
    output = subprocess.run(["xcrun", "swift-demangle", "--compact"], input="\n".join(names),
                            capture_output=True, text=True).stdout
    return output.split("\n")[:len(names)]
original = demangled([a for a, _ in pairs])
alias = demangled([b for _, b in pairs])
for (a, b), x, y in zip(pairs, original, alias):
    if x.replace("(extension in SwiftUI):", "") == y:
        print(a, b)
# Members that take or return NSImage, declared with CompatNSImage (its
# runtime name is NSImage, but Swift mangles it by its own): each gets the
# name Mac apps bind, where it demangles to the same declaration.
appkit_names = ["_$s7SwiftUI5ImageV02nsC0ACSo7NSImageC_tcfC", "_$s7SwiftUI13ImageRendererC02nsC0So7NSImageCSgvg"]
compat = [s for s in symbols if "CompatNSImage" in s]
wanted = dict(zip(demangled(appkit_names), appkit_names))
for symbol, name in zip(compat, demangled(compat)):
    key = name.replace("(extension in SwiftUI):", "").replace("CompatNSImage", "NSImage")
    if key in wanted and wanted[key] not in defined:
        print(symbol, wanted[key])
PY
}
aliases "$work/core-exports.txt" "$work/ui-exports.txt" > "$work/core-aliases.txt"
aliases "$work/ui-exports.txt" "$work/core-exports.txt" > "$work/ui-aliases.txt"
[ ! -s "$work/core-aliases.txt" ] || link_core -Xlinker -alias_list -Xlinker "$work/core-aliases.txt"
[ ! -s "$work/ui-aliases.txt" ] || link_ui -Xlinker -alias_list -Xlinker "$work/ui-aliases.txt"
# The versioned macOS path, for loaders that don't fall back to the framework's.
for name in SwiftUICore SwiftUI; do
    mkdir -p "$out/$name.framework/Versions/A"
    ln -sfn "../../$name" "$out/$name.framework/Versions/A/$name"
done
echo "$core ($(wc -l < "$work/core-aliases.txt" | tr -d ' ') same-module aliases)"
echo "$ui ($(wc -l < "$work/ui-aliases.txt" | tr -d ' ') same-module aliases)"
