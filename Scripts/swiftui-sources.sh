# Sourced by Scripts/build-swiftui.sh, with the repository's directory in $root.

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
