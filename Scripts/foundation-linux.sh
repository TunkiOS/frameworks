# Sourced by Scripts/build-foundation.sh on Linux, where SwiftPM cannot build
# for a Darwin target against the sysroot: the C shims, ICU and the
# swift-collections modules Foundation is linked with are compiled here
# directly, with the settings their manifests give them (and those SwiftPM
# adds itself to a debug build, as the Mac's package build is), into
# $linux/objects and $linux/modules. The only macro Foundation expands is
# @Observable, whose plugin, libObservationMacros.so, the driver finds on
# the toolchain's own plugin path; Foundation's own macros are only
# declared, so swift-syntax and FoundationMacros are not built.
#
# It expects build-foundation.sh's variables: work, sdk, target, packages,
# foundation. It sets cpu, objects and modules for the final compile.

linux=$work/linux-$target
objects=() modules=$linux/modules
rm -rf "$linux"
mkdir -p "$linux/objects" "$modules"
# darwin_cpu (Scripts/darwin-toolchain.sh) pins the CPU of an arm64 target;
# the Swift runtime built for the sysroot needs no compatibility library.
cpu=()
case $target in arm64-*) cpu=(-disable-autolinking-runtime-compatibility) ;; esac

# Fails with a list of what is missing, before anything is compiled.
missing=()
for file in usr/include/c++/v1/__config usr/include/c++/v1/__config_site usr/include/c++/v1/__assertion_handler \
            usr/lib/libc++.dylib usr/include/TargetConditionals.h \
            System/Library/Frameworks/Foundation.framework/Modules/module.modulemap \
            System/Library/Frameworks/Combine.framework/Modules/Combine.swiftmodule; do
    [ -e "$sdk/$file" ] || missing+=("$file")
done
for module in Darwin ObjectiveC CoreFoundation Dispatch os Synchronization Observation; do
    [ -e "$sdk/usr/lib/swift/$module.swiftmodule" ] || missing+=("usr/lib/swift/$module.swiftmodule")
done
if [ ${#missing[@]} -gt 0 ]; then
    echo "the sysroot $sdk lacks what Foundation is built with:" >&2
    printf '  %s\n' "${missing[@]}" >&2
    exit 1
fi
# ICU is C++17 over the sysroot's libc++ headers, not the host's. They must
# keep macOS's libc++ ABI, version 1 in namespace std::__1: ICU's objects
# bind to the libc++.dylib of the Mac they run on, and a different one would
# link here and fail to load there.
cxx=(-std=c++17 -nostdinc++ -isystem "$sdk/usr/include/c++/v1")
grep -E '_LIBCPP_ABI' "$sdk/usr/include/c++/v1/__config_site" || true
printf '%s\n' '#include <string_view>' '#include <mutex>' '#include <cmath>' '#include <type_traits>' \
    '#if _LIBCPP_ABI_VERSION != 1' '#error "libc++ ABI version is not 1"' '#endif' \
    'static_assert(std::is_same<std::string_view, std::__1::string_view>::value, "libc++ ABI namespace is not __1");' |
    darwin_clangxx macosx -target "$target" -isysroot "$sdk" "${cxx[@]}" -fsyntax-only -x c++ - ||
    { echo "the sysroot's libc++ headers do not compile for $target with macOS's libc++ ABI (version 1, std::__1)" >&2; exit 1; }
# Headers whose presence changes what the shims (by __has_include) and
# Foundation (by canImport) compile to, for the log.
for header in libc_private.h mach/vm_page_size.h removefile.h fts.h sys/xattr.h sys/quota.h copyfile.h \
              sys/clonefile.h sysdir.h os/log.h os/signpost.h os/workgroup.h; do
    if [ -e "$sdk/usr/include/$header" ]; then echo "has $header"; else echo "no $header"; fi
done

# Up to one compile a processor at a time; the first failure stops the build.
parallel=$(nproc 2>/dev/null || echo 2) pids=()
spawn() {
    "$@" &
    pids+=($!)
    if [ ${#pids[@]} -ge "$parallel" ]; then
        wait "${pids[0]}" || exit 1
        pids=("${pids[@]:1}")
    fi
}
drain() {
    for pid in ${pids[@]+"${pids[@]}"}; do wait "$pid" || exit 1; done
    pids=()
}

# What SwiftPM gives every C and C++ file of a debug build.
spm_c=(-target "$target" -isysroot "$sdk" -O0 -g -fPIC -fblocks -DSWIFT_PACKAGE=1 -DDEBUG=1)

# _FoundationCShims: no settings of its own for Apple's platforms
# (swift-foundation's Package.swift), its include directory public.
shims_dir=$foundation/Sources/_FoundationCShims
for file in "$shims_dir"/*.c; do
    object=$linux/objects/_FoundationCShims_$(basename "${file%.c}").o
    spawn darwin_clang macosx "${spm_c[@]}" -I "$shims_dir/include" -c "$file" -o "$object"
    objects+=("$object")
done

# _FoundationICU: the manifest's macOS defines, in its order, with
# icuSources/include public and common, io and i18n searched (stubdata is
# excluded). Its data, four headers of 52 MB, is one file, compiled first
# and alone, for the memory it takes.
icu_dir=$packages/swift-foundation-icu/icuSources
icu_flags=("${spm_c[@]}" -I "$icu_dir/include"
    -DDEBUG=1 -DU_ATTRIBUTE_DEPRECATED= -DU_SHOW_CPLUSPLUS_API=1 -DU_SHOW_INTERNAL_API=1 -DU_STATIC_IMPLEMENTATION
    -DU_TIMEZONE=timezone '-DU_TIMEZONE_PACKAGE="icutz44l"' -DFORTIFY_SOURCE=2 -DSTD_INSPIRED
    -DMAC_OS_X_VERSION_MIN_REQUIRED=101500 -DU_HAVE_STRTOD_L=1 -DU_HAVE_XLOCALE_H=1 -DU_HAVE_STRING_VIEW=1
    -DU_DISABLE_RENAMING=1 -DU_COMBINED_IMPLEMENTATION -DU_COMMON_IMPLEMENTATION -DU_I18N_IMPLEMENTATION
    -DU_IO_IMPLEMENTATION '-DICU_DATA_DIR="/usr/share/icu/"' -DUSE_PACKAGE_DATA=1 -DAPPLE_ICU_CHANGES=1
    -DUCHAR_TYPE=char16_t -DU_PLATFORM_IS_DARWIN_BASED=0
    -I "$icu_dir/common" -I "$icu_dir/io" -I "$icu_dir/i18n" "${cxx[@]}")
icu_object() { # <source>: its object, by directory and name, as names repeat across directories
    local relative=${1#"$icu_dir"/}
    echo "$linux/objects/_FoundationICU_${relative//\//_}.o"
}
data=$icu_dir/common/icu_packaged_data.cpp
echo "compiling $data"
darwin_clangxx macosx "${icu_flags[@]}" -c "$data" -o "$(icu_object "$data")"
objects+=("$(icu_object "$data")")
icu_sources=()
while IFS= read -r -d '' file; do
    [ "$file" = "$data" ] || icu_sources+=("$file")
done < <(find "$icu_dir" -path "$icu_dir/stubdata" -prune -o -name '*.cpp' -print0 | sort -z)
echo "compiling ${#icu_sources[@]} more ICU sources, $parallel at a time"
for file in "${icu_sources[@]}"; do
    spawn darwin_clangxx macosx "${icu_flags[@]}" -c "$file" -o "$(icu_object "$file")"
    objects+=("$(icu_object "$file")")
done
drain

# swift-collections' modules Foundation uses, each over the one before it:
# the manifest's only define, COLLECTIONS_RANDOMIZED_TESTING, and SwiftPM's
# debug flags. _RopeModule's sources are in RopeModule. File names have
# spaces.
collections=$packages/swift-collections/Sources
for each in InternalCollectionsUtilities:InternalCollectionsUtilities DequeModule:DequeModule \
            OrderedCollections:OrderedCollections _RopeModule:RopeModule; do
    name=${each%%:*} sources=()
    while IFS= read -r -d '' file; do sources+=("$file"); done < <(find "$collections/${each#*:}" -name '*.swift' -print0 | sort -z)
    echo "compiling $name, ${#sources[@]} files"
    darwin_swiftc macosx -target "$target" -sdk "$sdk" ${cpu[@]+"${cpu[@]}"} \
        -module-name "$name" -parse-as-library -swift-version 5 -wmo \
        -Onone -g -enable-testing -D SWIFT_PACKAGE -D DEBUG -D SWIFT_MODULE_RESOURCE_BUNDLE_UNAVAILABLE \
        -D COLLECTIONS_RANDOMIZED_TESTING \
        -I "$modules" -emit-module -emit-module-path "$modules/$name.swiftmodule" \
        -c "${sources[@]}" -o "$linux/objects/$name.o"
    objects+=("$linux/objects/$name.o")
done

# The plugin @Observable expands with, and the server the driver runs it in.
host=$(dirname "$(dirname "$(darwin_find swiftc)")")/lib/swift/host
for file in "$host/plugins/libObservationMacros.so" "$host/libSwiftInProcPluginServer.so"; do
    [ -f "$file" ] || { echo "the toolchain has no $file, which Foundation's @Observable needs" >&2; exit 1; }
done
