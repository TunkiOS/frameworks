#!/bin/bash
# Builds SwiftUICore.framework or SwiftUI.framework for macOS without a Mac,
# for Scripts/build-frameworks-linux.py: what Scripts/build-swiftui.sh does on
# a Mac, in that script's two steps. The package in Frameworks/SwiftUI is
# compiled by Scripts/package-linux.py, against the sysroot, and its objects
# are linked into the two libraries as on a Mac: SwiftUICore has the core
# module, its C helpers, the attribute graph and the renderer, and SwiftUI the
# rest. Each gets the install name it is given, re-exports CoreTransferable
# and DeveloperToolsSupport, and has the same-module aliases of
# Scripts/swiftui-aliases.py; SwiftUI re-exports SwiftUICore too.
#
# The frameworks they link are this repository's, by the sysroot's stubs:
# AppKit, UIFoundation and DeveloperToolsSupport among them, and the
# sysroot's libswiftDemangle. Each bundle has its headers, its module map and
# the textual interface of its Swift module, which is what the frameworks
# over SwiftUI import here.
#
# The package is compiled against a view of the sysroot that has no UIKit, as
# the SDK for macOS has none: with UIKit there, the sources would take the
# paths they have for iOS, and its headers and AppKit's can't be read together.
#
# Not as on a Mac: the bundle has no Versions folder, which the builder that
# copies it would fill twice; nothing links libAccessibility, which the
# sysroot has no stub of; and the other library's exports, for the aliases, are
# read from its stub in the sysroot. DeveloperToolsSupport and UIFoundation
# are built by whoever runs this.
#
# Usage: FRAMEWORK_STEP=compile|link [FRAMEWORK_TARGET=<triple>] [FRAMEWORK_INSTALL_NAME=<path>]
#        Scripts/build-swiftui-linux.sh SwiftUICore|SwiftUI <output directory>
#   "compile" compiles the package's targets, lays out the bundle and links a
#   library whose missing symbols are looked for when it runs, to list its own.
#   "link" links the same objects again and allows no missing symbol.
#   default target: arm64-apple-macos26.0, which Foundation's module needs.
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
[ $# -eq 2 ] || { echo "usage: $0 SwiftUICore|SwiftUI <output directory>" >&2; exit 1; }

name=$1
out=$2
step=${FRAMEWORK_STEP:-}
case $step in compile | link) ;; *) echo "FRAMEWORK_STEP is compile or link" >&2; exit 1 ;; esac
# The package's targets whose objects make each library.
case $name in
SwiftUICore) targets='SwiftUICore SwiftUI_SPI AttributeGraph AttributeGraphCxx AttributeGraphCxxSwiftSupport Platform Utilities RenderBox RenderBoxCxx' ;;
SwiftUI) targets='SwiftUI CSwiftUI ScrollPhysics' ;;
*) echo "$name: SwiftUICore or SwiftUI" >&2; exit 1 ;;
esac
root=$PWD
case $out in /*) ;; *) out=$root/$out ;; esac
target=${FRAMEWORK_TARGET:-arm64-apple-macos26.0}
case $target in *-macos*) ;; *) echo "$target: only macOS is built here" >&2; exit 1 ;; esac
sdk=$(darwin_sdk macosx)
triple=$(echo "$target" | sed -E 's/(macos)[0-9.]+/\1/')
install_name=${FRAMEWORK_INSTALL_NAME:-/System/Library/Frameworks/$name.framework/Versions/A/$name}
work=$root/.build/swiftui-linux/$target
bundle=$out/$name.framework
library=$bundle/$name
lists=$out/.swiftui/$name
mkdir -p "$lists"

if [ "$step" = compile ]; then
    . Scripts/swiftui-sources.sh
    # The modules of the packages that some frameworks' modules are over, where the builder shares them.
    shared=()
    [ ! -d "$out/.package-modules" ] || shared=(--modules "$out/.package-modules")
    # The sysroot again, in links, without the frameworks the SDK for macOS has only for Mac Catalyst.
    view=$root/.build/swiftui-linux/sdk-$target
    rm -rf "$view"
    mkdir -p "$view/System/Library/Frameworks"
    for each in "$sdk"/* "$sdk"/System/* "$sdk"/System/Library/* "$sdk"/System/Library/Frameworks/*; do
        case $each in
        "$sdk/System" | "$sdk/System/Library" | "$sdk/System/Library/Frameworks") ;;
        */UIKit.framework | */UIKitPrivate.framework) ;;
        *) ln -s "$each" "$view${each#"$sdk"}" ;;
        esac
    done
    python3 Scripts/package-linux.py "$name" --package Frameworks/SwiftUI --target "$target" --sdk "$view" \
        --scratch "$root/.build/swiftui-linux/packages" --output "$work" ${shared[@]+"${shared[@]}"} >&2
    FRAMEWORK_STEP=headers FRAMEWORK_TARGET=$target Scripts/build-implemented-framework.sh "$name" "$out" >/dev/null
    mkdir -p "$bundle/Modules/$name.swiftmodule"
    # What imports the framework reads its interface, which names none of the package's other modules. An
    # attribute that names several of the package's availability names, which stand for the same systems, is
    # printed with each system repeated, and the compiler refuses to read that back. The text types that the
    # package's sources take from a module of its own headers are AppKit's to whoever imports the framework.
    rm -f "$bundle/Modules/$name.swiftmodule/$triple.swiftmodule"
    python3 -I - "$work/modules/$name.swiftinterface" "$bundle/Modules/$name.swiftmodule/$triple.swiftinterface" <<'PY'
import re, sys
def once(match):
    return "@available(" + ", ".join(dict.fromkeys(match.group(1).split(", "))) + ")"
text = open(sys.argv[1]).read()
text = re.sub(r"\bUIFoundation_Private\b", "AppKit", text)
open(sys.argv[2], "w").write(re.sub(r"@available\(([^()\"]*, \*)\)", once, text))
PY
    python3 -I - "$work/$name/targets.json" $targets > "$lists/objects.txt" <<'PY'
import json, sys
wanted = sys.argv[2:]
found = {each['name']: each['objects'] for each in json.load(open(sys.argv[1]))}
missing = [name for name in wanted if name not in found]
if missing:
    sys.exit('not compiled: ' + ' '.join(missing))
print('\n'.join(path for name in wanted for path in found[name]))
PY
fi

link() { # install-name linker arguments...
    local installed=$1 over=() objects=() each
    shift
    while IFS= read -r each; do objects+=("$each"); done < "$lists/objects.txt"
    case $name in
    SwiftUICore) over=(-framework UIFoundation -lswiftDemangle) ;;
    SwiftUI) over=(-Xlinker -reexport_framework -Xlinker SwiftUICore -framework AppKit) ;;
    esac
    darwin_swiftc macosx -target "$target" -sdk "$sdk" -emit-library -module-name "$name" \
        "${objects[@]}" "$@" "${over[@]}" \
        -framework CoreServices -framework QuartzCore -framework CoreText -lc++ \
        -Xlinker -reexport_framework -Xlinker CoreTransferable -Xlinker -reexport_framework -Xlinker DeveloperToolsSupport \
        -Xlinker -install_name -Xlinker "$installed" -Xlinker -headerpad_max_install_names \
        -Xlinker -not_for_dyld_shared_cache -Xlinker -ObjC -o "$library"
}

if [ "$step" = compile ]; then
    # Apple's linker lets no library with a name of the system's leave symbols for later.
    link "@rpath/$name.framework/$name" -Xlinker -undefined -Xlinker dynamic_lookup
    echo "$bundle"
    exit 0
fi

link "$install_name"
if [ "$name" = SwiftUICore ] && "$(darwin_find otool)" -L "$library" | grep -E '/(UIKit|UIKitCore|AppKit|SwiftUI)\.framework/' >&2; then
    echo "SwiftUICore links a framework that is over it" >&2
    exit 1
fi
# The names programs built against the SDK bind, where Swift gives the members
# of the other module's types another (Scripts/build-swiftui.sh says why). The
# other library's exports are those its stub in the sysroot lists.
case $name in SwiftUICore) other=SwiftUI ;; *) other=SwiftUICore ;; esac
"$(darwin_find nm)" -gU "$library" | awk '{print $NF}' > "$lists/exports.txt"
python3 -I - "$sdk/System/Library/Frameworks/$other.framework/$other.tbd" > "$lists/other-exports.txt" <<'PY'
import json, os, sys
if os.path.exists(sys.argv[1]):
    for group in json.load(open(sys.argv[1]))['main_library'].get('exported_symbols', []):
        for kind in ('data', 'text'):
            print('\n'.join(group.get(kind, {}).get('global', [])))
PY
python3 -I Scripts/swiftui-aliases.py "$lists/exports.txt" "$lists/other-exports.txt" "$(darwin_find swift-demangle)" > "$lists/aliases.txt"
[ ! -s "$lists/aliases.txt" ] || link "$install_name" -Xlinker -alias_list -Xlinker "$lists/aliases.txt"
echo "$library ($(wc -l < "$lists/aliases.txt" | tr -d ' ') same-module aliases)" >&2
echo "$bundle"
