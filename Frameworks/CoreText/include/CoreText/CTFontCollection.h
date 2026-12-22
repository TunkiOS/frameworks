/// CTFontCollection: groups of fonts, found by descriptors.
#ifndef __CTFONTCOLLECTION__
#define __CTFONTCOLLECTION__
#include <CoreText/CTFontDescriptor.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

#if TARGET_OS_IPHONE
/// A reference to a font collection.
typedef const struct CF_BRIDGED_TYPE(id) __CTFontCollection *CTFontCollectionRef;

#else
/// A reference to a font collection.
typedef const struct CF_BRIDGED_TYPE(NSFontCollection) __CTFontCollection *CTFontCollectionRef;
#endif

#if TARGET_OS_IPHONE
/// A reference to a mutable font collection.
typedef struct CF_BRIDGED_TYPE(id) __CTFontCollection *CTMutableFontCollectionRef;

#else
/// A reference to a mutable font collection.
typedef struct CF_BRIDGED_MUTABLE_TYPE(NSMutableFontCollection) __CTFontCollection *CTMutableFontCollectionRef;
#endif

/// The Core Foundation type of font collections.
CT_EXPORT CFTypeID CTFontCollectionGetTypeID(void)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The function for a font collection sort descriptors callback.
typedef CFComparisonResult (*CTFontCollectionSortDescriptorsCallback)(CTFontDescriptorRef first, CTFontDescriptorRef second, void *refCon);

/// The option for font collection remove duplicates.
CT_EXPORT const CFStringRef kCTFontCollectionRemoveDuplicatesOption
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The option for font collection include disabled fonts.
CT_EXPORT const CFStringRef kCTFontCollectionIncludeDisabledFontsOption
    CT_AVAILABLE(macos(10.7)) CT_UNAVAILABLE(ios, watchos, tvos);

/// The option for font collection disallow auto activation.
CT_EXPORT const CFStringRef kCTFontCollectionDisallowAutoActivationOption
    CT_AVAILABLE(macos(10.7)) CT_UNAVAILABLE(ios, watchos, tvos);

/// A collection of every font there is.
CT_EXPORT CTFontCollectionRef CTFontCollectionCreateFromAvailableFonts(CFDictionaryRef _Nullable options)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A collection of the fonts that match descriptors.
CT_EXPORT CTFontCollectionRef CTFontCollectionCreateWithFontDescriptors(CFArrayRef _Nullable queryDescriptors, CFDictionaryRef _Nullable options)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A copy of a collection with more descriptors to match.
CT_EXPORT CTFontCollectionRef CTFontCollectionCreateCopyWithFontDescriptors(CTFontCollectionRef original, CFArrayRef _Nullable queryDescriptors, CFDictionaryRef _Nullable options)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A copy of a collection that can be changed.
CT_EXPORT CTMutableFontCollectionRef CTFontCollectionCreateMutableCopy(CTFontCollectionRef original)
    CT_AVAILABLE(macos(10.7)) CT_UNAVAILABLE(ios, watchos, tvos);

/// The descriptors the collection matches.
CT_EXPORT CFArrayRef _Nullable CTFontCollectionCopyQueryDescriptors(CTFontCollectionRef collection)
    CT_AVAILABLE(macos(10.7)) CT_UNAVAILABLE(ios, watchos, tvos);

/// Replaces the descriptors the collection matches.
CT_EXPORT void CTFontCollectionSetQueryDescriptors(CTMutableFontCollectionRef collection, CFArrayRef _Nullable descriptors)
    CT_AVAILABLE(macos(10.7)) CT_UNAVAILABLE(ios, watchos, tvos);

/// The descriptors of fonts the collection leaves out.
CT_EXPORT CFArrayRef _Nullable CTFontCollectionCopyExclusionDescriptors(CTFontCollectionRef collection)
    CT_AVAILABLE(macos(10.7)) CT_UNAVAILABLE(ios, watchos, tvos);

/// Replaces the descriptors of fonts the collection leaves out.
CT_EXPORT void CTFontCollectionSetExclusionDescriptors(CTMutableFontCollectionRef collection, CFArrayRef _Nullable descriptors)
    CT_AVAILABLE(macos(10.7)) CT_UNAVAILABLE(ios, watchos, tvos);

/// Descriptors of the fonts in the collection.
CT_EXPORT CFArrayRef _Nullable CTFontCollectionCreateMatchingFontDescriptors(CTFontCollectionRef collection)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Descriptors of the fonts in the collection, in the order a function gives.
CT_EXPORT CFArrayRef _Nullable CTFontCollectionCreateMatchingFontDescriptorsSortedWithCallback(CTFontCollectionRef collection, CTFontCollectionSortDescriptorsCallback _Nullable sortCallback, void *_Nullable refCon)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Descriptors of the fonts in the collection, matched with other options than its own.
CT_EXPORT CFArrayRef _Nullable CTFontCollectionCreateMatchingFontDescriptorsWithOptions(CTFontCollectionRef collection, CFDictionaryRef _Nullable options)
    CT_AVAILABLE(macos(10.7), ios(12.0), watchos(5.0), tvos(12.0));

/// Descriptors of the collection's fonts in one family.
CT_EXPORT CFArrayRef _Nullable CTFontCollectionCreateMatchingFontDescriptorsForFamily(CTFontCollectionRef collection, CFStringRef familyName, CFDictionaryRef _Nullable options)
    CT_AVAILABLE(macos(10.7)) CT_UNAVAILABLE(ios, watchos, tvos);

/// Values for font collection copy options.
typedef CF_OPTIONS(uint32_t, CTFontCollectionCopyOptions) {
    /// Font collection copy default options.
    kCTFontCollectionCopyDefaultOptions = 0,
    /// Font collection copy unique.
    kCTFontCollectionCopyUnique = (1 << 0),
    /// Font collection copy standard sort.
    kCTFontCollectionCopyStandardSort = (1 << 1)
} CT_AVAILABLE(macos(10.7), ios(12.0), watchos(5.0), tvos(12.0));

/// One attribute of each font in the collection.
CT_EXPORT CFArrayRef CTFontCollectionCopyFontAttribute(CTFontCollectionRef collection, CFStringRef attributeName, CTFontCollectionCopyOptions options)
    CT_AVAILABLE(macos(10.7), ios(15.0), watchos(8.0), tvos(15.0));

/// A dictionary of some attributes of each font in the collection.
CT_EXPORT CFArrayRef CTFontCollectionCopyFontAttributes(CTFontCollectionRef collection, CFSetRef attributeNames, CTFontCollectionCopyOptions options)
    CT_AVAILABLE(macos(10.7), ios(15.0), watchos(8.0), tvos(15.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
