# Builds Foundation with Xcode's SDKs on a Mac: swift-foundation at a pinned
# release, with Scripts/swift-foundation.patch, compiled as one module named
# Foundation, as Apple's Foundation.framework carries it. Its
# FoundationEssentials and FoundationInternationalization sources are
# compiled together with library evolution, so apps and SwiftUI built
# against Apple's SDK bind to it by the same Swift symbols
# ($s10Foundation...), and linked with ICU and swift-collections into
# libswiftFoundation.dylib in the directory given.
#
# The Swift module is built over the SDK's Objective-C Foundation headers,
# as Apple's Foundation overlay is, and takes in Overlays/Foundation/Sources: the
# bridging between the two, the part of Apple's Foundation that
# swift-foundation leaves to Apple's own build.
#
# swift-foundation, swift-collections, swift-foundation-icu and swift-syntax
# are Apache-2.0 (collections, ICU) and Apache-2.0 with the runtime
# exception, so they are fetched at pinned commits, not copied here.
#
# On Linux (docs/BUILDING-ON-LINUX.md) it builds for macOS alone, against the
# sysroot in DARWIN_SYSROOT, once the overlays Foundation imports are in its
# usr/lib/swift. SwiftPM is not used there: Scripts/foundation-linux.sh
# compiles the C shims, ICU and swift-collections directly, and @Observable
# expands with the Linux toolchain's own plugin, so swift-syntax is not
# fetched.
#
# Usage: [OVERLAY_PLATFORM=macosx] [OVERLAY_TARGET=<triple>] Scripts/build-foundation.sh [output directory]
#   default target: arm64-apple-ios26.0 (on Linux, none: name a macOS one,
#   arm64-apple-macos26.0); default output: .build/foundation/out
set -eu
cd "$(dirname "$0")/.."
. Scripts/darwin-toolchain.sh
if [ "$(uname)" != Darwin ]; then
    case ${OVERLAY_TARGET:-} in
    *-apple-macos*) ;;
    *) echo "on Linux, set OVERLAY_TARGET to a macOS target (arm64-apple-macos26.0)" >&2; exit 1 ;;
    esac
fi

root=$PWD
work=$root/.build/foundation
out=${1:-$work/out}
case $out in /*) ;; *) out=$root/$out ;; esac
if [ "$(uname)" = Darwin ]; then
platform=${OVERLAY_PLATFORM:-iphoneos}
sdk=$(xcrun --sdk "$platform" --show-sdk-path)
target=${OVERLAY_TARGET:-arm64-apple-ios26.0}
else
platform=macosx
sdk=$(darwin_sdk macosx)
target=$OVERLAY_TARGET
fi
mkdir -p "$work" "$out"

# swift-foundation and its packages, side by side as its manifest expects
# with SWIFTCI_USE_LOCAL_DEPS.
fetch() { # directory url commit
    [ -e "$1/.commit" ] && [ "$(cat "$1/.commit")" = "$3" ] && return
    rm -rf "$1"; mkdir -p "$1"
    git -C "$1" init -q
    git -C "$1" fetch -q --depth 1 "$2" "$3"
    git -C "$1" checkout -q FETCH_HEAD
    echo "$3" > "$1/.commit"
}
packages=$work/packages
# swift-foundation 6.4.4.
fetch "$packages/swift-foundation" \
    https://github.com/swiftlang/swift-foundation.git 3b2296d9ed86ccc4e653fe8190de568d75c94b47
fetch "$packages/swift-collections" \
    https://github.com/apple/swift-collections.git c11818f3cae0780656baa430b49e7f163f08dffd
fetch "$packages/swift-foundation-icu" \
    https://github.com/swiftlang/swift-foundation-icu.git f986d0728da0766cf81f371521b909d4a11681d2
if [ "$(uname)" = Darwin ]; then
fetch "$packages/swift-syntax" \
    https://github.com/swiftlang/swift-syntax.git 050f1a346fbbac0ca2cfb15a95274f7bd1cf0ccf
fi
foundation=$packages/swift-foundation
patch=$root/Scripts/swift-foundation.patch
if git -C "$foundation" apply --check "$patch" 2>/dev/null; then
    git -C "$foundation" apply "$patch"
elif ! git -C "$foundation" apply --reverse --check "$patch" 2>/dev/null; then
    echo "Scripts/swift-foundation.patch does not apply to $foundation" >&2
    exit 1
fi

if [ "$(uname)" = Darwin ]; then
# The package build gives the C shims, ICU and swift-collections as objects
# for the target, and the Foundation macros as a plugin for this Mac. The
# native build system separates host and target products and keeps ARM
# CPU flags out of host macro compilations. Each target's objects are in
# its own <Target>.build directory.
export SWIFTCI_USE_LOCAL_DEPS=1
# Keep ARM target CPU flags separate from the macOS macro tools.
spm=(--build-system native --scratch-path "$work/spm-$target")
# An arm64 target's code is for apple-a7, plain Armv8.0, as
# Scripts/darwin-toolchain.sh builds the overlays, and the modules SwiftPM precompiles for it with it. SwiftPM's build system
# gives -Xswiftc, -Xcc and -Xcxx to the target's compiles alone, not the
# macros' (a destination file would be taken for a macOS build instead).
spm_target=(--triple "$target" --sdk "$sdk") cpu=()
case $target in arm64-*)
    # The compatibility archive from Xcode uses Armv8.1 atomics; the
    # framework and its dependencies use the source-built Swift runtime.
    spm_target+=(-Xswiftc -target-cpu -Xswiftc apple-a7 -Xswiftc -disable-autolinking-runtime-compatibility
                -Xcc -mcpu=apple-a7 -Xcxx -mcpu=apple-a7)
    cpu=(-target-cpu apple-a7 -disable-autolinking-runtime-compatibility) ;;
esac
(cd "$foundation" && swift build "${spm[@]}" "${spm_target[@]}" --product FoundationInternationalization)
products=$(cd "$foundation" && swift build "${spm[@]}" "${spm_target[@]}" --show-bin-path)
host=$(cd "$foundation" && swift build "${spm[@]}" --show-bin-path)
objects=() modules=$products/Modules
for each in _FoundationCShims _FoundationICU _RopeModule DequeModule OrderedCollections InternalCollectionsUtilities; do
    while IFS= read -r file; do objects+=("$file"); done < <(find "$products/$each.build" -name '*.o' | sort)
done
macros=$host/FoundationMacros
[ -x "$macros" ] || macros=$host/FoundationMacros-tool
[ -x "$macros" ] || macros=$(dirname "$products")/Debug/FoundationMacros
else
. Scripts/foundation-linux.sh
fi

# One module: Internationalization's imports of Essentials go, and names
# qualified by either module are qualified by Foundation.
merged=$work/merged
rm -rf "$merged"; mkdir -p "$merged"
cp -R "$foundation/Sources/FoundationEssentials" "$foundation/Sources/FoundationInternationalization" "$merged/"
# Stand-ins for Objective-C classes the SDK's headers bring in for real.
rm "$merged/FoundationEssentials/Bundle+Stub.swift"
grep -rlE 'import (FoundationEssentials|FoundationInternationalization)$|(FoundationEssentials|FoundationInternationalization)\.' "$merged" \
    | while IFS= read -r file; do
        perl -i -pe 's/^\s*(?:(?:internal|package|public|\@_exported|\@preconcurrency|\@_implementationOnly)\s+)*import (?:FoundationEssentials|FoundationInternationalization)\s*$/\n/; s/\b(FoundationEssentials|FoundationInternationalization)\./Foundation./g' "$file"
    done

# FileManager, NotificationCenter, ProcessInfo and Progress are the SDK's
# Objective-C classes, as in Apple's Foundation, and so are the types of their
# members (FileAttributeKey, OperatingSystemVersion). A public class of the
# same name here would hide them from whatever imports the module. The patch
# leaves swift-foundation's own out but for its file manager, which its Data
# and URL are written over: that one stays, inside the module, as
# _SwiftFileManager, and takes the SDK's types.
grep -rlE '\b(FileManager|FileManagerDelegate|ProcessInfo)\b' --include='*.swift' "$merged" | while IFS= read -r file; do
    perl -i -pe 's/\bFileManagerDelegate\b/_SwiftFileManagerDelegate/g;
        s/\bFileManager\b(?!\.(?:SearchPathDirectory|SearchPathDomainMask|URLRelationship)\b)/_SwiftFileManager/g;
        s/^(?:open|public) (?=(?:class|protocol) _SwiftFileManager)/internal /;
        s/\bProcessInfo\.processInfo\b/_ProcessInfo.processInfo/g' "$file"
done

# Measurement, Dimension, UnitDuration and Measurement.FormatStyle:
# swift-foundation stubs them for its format styles; they are
# Overlays/Foundation's Measurement and its format style
# (Sources/MeasurementFormatStyle.swift) and the SDK's NSDimension and
# NSUnitDuration.
rm "$merged/FoundationInternationalization/Formatting/Measurement+FormatStyle+Stub.swift"

# The JSON coders' dates formatted by a DateFormatter, which swift-foundation
# keeps for Apple's build: NSDateFormatter is here as there.
perl -i -pe 's/^#if FOUNDATION_FRAMEWORK && !NO_FORMATTERS\b/#if (FOUNDATION_FRAMEWORK || FOUNDATION_OBJC_TYPES) && !NO_FORMATTERS/' \
    "$merged/FoundationEssentials/JSON/JSONDecoder.swift" "$merged/FoundationEssentials/JSON/JSONEncoder.swift"

# Predicates with localizedStandardContains: swift-foundation keeps them for
# Apple's build too, over NSString's method.
perl -i -pe 's/^#if FOUNDATION_FRAMEWORK$/#if FOUNDATION_FRAMEWORK || FOUNDATION_OBJC_TYPES/' \
    "$merged/FoundationInternationalization/Predicate/LocalizedString.swift"

# Attributes whose values are archivable objects encode as archives, which
# swift-foundation keeps for Apple's build: UIKit's and AppKit's attributes
# (their fonts, colors and paragraph styles) are Codable by it.
perl -0777 -i -pe 's/^#if FOUNDATION_FRAMEWORK\n(?=\@available[^\n]*\nextension EncodableAttributedStringKey where)/#if FOUNDATION_FRAMEWORK || FOUNDATION_OBJC_TYPES\n/m' \
    "$merged/FoundationEssentials/AttributedString/AttributedStringCodable.swift"

# The property list coders' format is NSPropertyListFormat, as in Apple's
# Foundation, whose symbols apps bind to (PropertyListEncoder.outputFormat).
perl -0777 -i -pe 's/^#if FOUNDATION_FRAMEWORK\n(\s*public typealias PropertyListFormat = PropertyListSerialization)/#if FOUNDATION_FRAMEWORK || FOUNDATION_OBJC_TYPES\n$1/m' \
    "$merged/FoundationEssentials/PropertyList/PlistDecoder.swift"

# The settings swift-foundation's manifest gives its targets.
settings=()
for version in 6.0.2 6.1 6.2 6.3 6.4 6.4.2; do
    settings+=(-enable-experimental-feature "AvailabilityMacro=FoundationPreview $version:macOS 26, iOS 26, tvOS 26, watchOS 26, visionOS 26")
done
for feature in VariadicGenerics Lifetimes LifetimeDependence AddressableTypes AllowUnsafeAttribute BuiltinModule \
    AccessLevelOnImport StrictConcurrency ImportMacroAliases DebugDescriptionMacro; do
    settings+=(-enable-experimental-feature "$feature")
done
settings+=(-enable-upcoming-feature InferSendableFromCaptures -enable-upcoming-feature MemberImportVisibility)

sources=()
while IFS= read -r file; do sources+=("$file"); done < <(find "$merged" "$root/Overlays/Foundation/Sources" -name '*.swift' | sort)
shims=$foundation/Sources/_FoundationCShims/include
icu=$packages/swift-foundation-icu/icuSources/include
# DATA_LEGACY_ABI: swift-foundation's manifest defines it for Apple's
# platforms. With it Data is the two words the SDK's interface fixes; without
# it Data is three, and every argument after one arrives a register late.
if [ "$(uname)" = Darwin ]; then
xcrun --sdk "$platform" swiftc -target "$target" -sdk "$sdk" ${cpu[@]+"${cpu[@]}"} \
    -module-name Foundation -package-name swift_foundation -parse-as-library \
    -enable-library-evolution -swift-version 5 -O -wmo -import-underlying-module -D FOUNDATION_OBJC_TYPES -D DATA_LEGACY_ABI \
    -emit-library -emit-module -emit-module-path "$out/Foundation.swiftmodule" \
    -I "$modules" \
    -Xcc -fmodule-map-file="$shims/module.modulemap" -Xcc -I"$shims" \
    -Xcc -fmodule-map-file="$icu/_foundation_unicode/module.modulemap" -Xcc -I"$icu" \
    -load-plugin-executable "$macros#FoundationMacros" \
    "${settings[@]}" "${sources[@]}" \
    "${objects[@]}" -lc++ -framework Foundation \
    -Xlinker -install_name -Xlinker /usr/lib/swift/libswiftFoundation.dylib \
    -o "$out/libswiftFoundation.dylib"
else
# The same compile on Linux, but for the macros (Scripts/foundation-linux.sh),
# and with the members the hand-written NSDecimalNumber.h leaves to Swift.
# The module names its library, so what imports it from the sysroot links
# to it, as what imports the SDK's does.
darwin_swiftc macosx -target "$target" -sdk "$sdk" ${cpu[@]+"${cpu[@]}"} \
    -module-name Foundation -module-link-name swiftFoundation -package-name swift_foundation -parse-as-library \
    -enable-library-evolution -swift-version 5 -O -wmo -import-underlying-module -D FOUNDATION_OBJC_TYPES -D DATA_LEGACY_ABI -D FOUNDATION_DECIMAL_REFINED \
    -emit-library -emit-module -emit-module-path "$out/Foundation.swiftmodule" \
    -I "$modules" \
    -Xcc -fmodule-map-file="$shims/module.modulemap" -Xcc -I"$shims" \
    -Xcc -fmodule-map-file="$icu/_foundation_unicode/module.modulemap" -Xcc -I"$icu" \
    "${settings[@]}" "${sources[@]}" \
    "${objects[@]}" -lc++ -framework Foundation \
    -Xlinker -install_name -Xlinker /usr/lib/swift/libswiftFoundation.dylib \
    -o "$out/libswiftFoundation.dylib"
fi
echo "$out/libswiftFoundation.dylib"
