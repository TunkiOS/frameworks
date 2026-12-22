/// CTFontDescriptor: what a font is asked for by.
#ifndef __CTFONTDESCRIPTOR__
#define __CTFONTDESCRIPTOR__
#include <CoreText/CTFontTraits.h>
#include <CoreGraphics/CoreGraphics.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

#if TARGET_OS_IPHONE
/// A reference to a font descriptor.
typedef const struct CF_BRIDGED_TYPE(UIFontDescriptor) __CTFontDescriptor *CTFontDescriptorRef;

#else
/// A reference to a font descriptor.
typedef const struct CF_BRIDGED_TYPE(NSFontDescriptor) __CTFontDescriptor *CTFontDescriptorRef;
#endif

/// The Core Foundation type of font descriptors.
CT_EXPORT CFTypeID CTFontDescriptorGetTypeID(void)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font URL.
CT_EXPORT const CFStringRef kCTFontURLAttribute CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font name.
CT_EXPORT const CFStringRef kCTFontNameAttribute CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font display name.
CT_EXPORT const CFStringRef kCTFontDisplayNameAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font family name.
CT_EXPORT const CFStringRef kCTFontFamilyNameAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font style name.
CT_EXPORT const CFStringRef kCTFontStyleNameAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font traits.
CT_EXPORT const CFStringRef kCTFontTraitsAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font variation.
CT_EXPORT const CFStringRef kCTFontVariationAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font variation axes.
CT_EXPORT const CFStringRef kCTFontVariationAxesAttribute
    CT_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));

/// The descriptor attribute for font size.
CT_EXPORT const CFStringRef kCTFontSizeAttribute CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font matrix.
CT_EXPORT const CFStringRef kCTFontMatrixAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font cascade list.
CT_EXPORT const CFStringRef kCTFontCascadeListAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font character set.
CT_EXPORT const CFStringRef kCTFontCharacterSetAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font languages.
CT_EXPORT const CFStringRef kCTFontLanguagesAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font baseline adjust.
CT_EXPORT const CFStringRef kCTFontBaselineAdjustAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font macintosh encodings.
CT_EXPORT const CFStringRef kCTFontMacintoshEncodingsAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font features.
CT_EXPORT const CFStringRef kCTFontFeaturesAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font feature settings.
CT_EXPORT const CFStringRef kCTFontFeatureSettingsAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font fixed advance.
CT_EXPORT const CFStringRef kCTFontFixedAdvanceAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font orientation.
CT_EXPORT const CFStringRef kCTFontOrientationAttribute
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Values for font orientation.
typedef CF_ENUM(uint32_t, CTFontOrientation) {
    /// Font orientation default.
    kCTFontOrientationDefault = 0,
    /// Font orientation horizontal.
    kCTFontOrientationHorizontal = 1,
    /// Font orientation vertical.
    kCTFontOrientationVertical = 2,
    /// Font default orientation.
    kCTFontDefaultOrientation CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontOrientationDefault,
    /// Font horizontal orientation.
    kCTFontHorizontalOrientation CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontOrientationHorizontal,
    /// Font vertical orientation.
    kCTFontVerticalOrientation CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontOrientationVertical
};

/// The descriptor attribute for font format.
CT_EXPORT const CFStringRef kCTFontFormatAttribute
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// Values for font format.
typedef CF_ENUM(uint32_t, CTFontFormat) {
    /// Font format unrecognized.
    kCTFontFormatUnrecognized = 0,
    /// Font format open type post script.
    kCTFontFormatOpenTypePostScript = 1,
    /// Font format open type true type.
    kCTFontFormatOpenTypeTrueType = 2,
    /// Font format true type.
    kCTFontFormatTrueType = 3,
    /// Font format post script.
    kCTFontFormatPostScript = 4,
    /// Font format bitmap.
    kCTFontFormatBitmap = 5
};

/// The descriptor attribute for font registration scope.
CT_EXPORT const CFStringRef kCTFontRegistrationScopeAttribute
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font priority.
CT_EXPORT const CFStringRef kCTFontPriorityAttribute
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// Constants: font priority system and those like it.
enum {
    /// Font priority system.
    kCTFontPrioritySystem = 10000,
    /// Font priority network.
    kCTFontPriorityNetwork = 20000,
    /// Font priority computer.
    kCTFontPriorityComputer = 30000,
    /// Font priority user.
    kCTFontPriorityUser = 40000,
    /// Font priority dynamic.
    kCTFontPriorityDynamic = 50000,
    /// Font priority process.
    kCTFontPriorityProcess = 60000
};

/// The type of font priority.
typedef uint32_t CTFontPriority;

/// The descriptor attribute for font enabled.
CT_EXPORT const CFStringRef kCTFontEnabledAttribute
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font downloadable.
CT_EXPORT const CFStringRef kCTFontDownloadableAttribute
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font downloaded.
CT_EXPORT const CFStringRef kCTFontDownloadedAttribute
    CT_AVAILABLE(macos(10.12), ios(7.0), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font optical size.
CT_EXPORT const CFStringRef kCTFontOpticalSizeAttribute
    CT_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));

/// The descriptor attribute for font descriptor language.
CT_EXPORT const CFStringRef kCTFontDescriptorLanguageAttribute
    CT_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));

/// A descriptor of a PostScript name and size.
CT_EXPORT CTFontDescriptorRef CTFontDescriptorCreateWithNameAndSize(CFStringRef name, CGFloat size)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A descriptor of attributes.
CT_EXPORT CTFontDescriptorRef CTFontDescriptorCreateWithAttributes(CFDictionaryRef attributes)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A copy of a descriptor with attributes added over its own.
CT_EXPORT CTFontDescriptorRef CTFontDescriptorCreateCopyWithAttributes(CTFontDescriptorRef original, CFDictionaryRef attributes)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A copy of a descriptor in another family, if a font matches.
CT_EXPORT CTFontDescriptorRef _Nullable CTFontDescriptorCreateCopyWithFamily(CTFontDescriptorRef original, CFStringRef family)
    CT_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));

/// A copy of a descriptor with the masked traits set as given, if a font matches.
CT_EXPORT CTFontDescriptorRef _Nullable CTFontDescriptorCreateCopyWithSymbolicTraits(CTFontDescriptorRef original, CTFontSymbolicTraits symTraitValue, CTFontSymbolicTraits symTraitMask)
    CT_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));

/// A copy of a descriptor at a place on one variation axis.
CT_EXPORT CTFontDescriptorRef CTFontDescriptorCreateCopyWithVariation(CTFontDescriptorRef original, CFNumberRef variationIdentifier, CGFloat variationValue)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A copy of a descriptor with one feature set.
CT_EXPORT CTFontDescriptorRef CTFontDescriptorCreateCopyWithFeature(CTFontDescriptorRef original, CFNumberRef featureTypeIdentifier, CFNumberRef featureSelectorIdentifier)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Descriptors of the fonts that match, best first; the mandatory attributes must match exactly.
CT_EXPORT CFArrayRef _Nullable CTFontDescriptorCreateMatchingFontDescriptors(CTFontDescriptorRef descriptor, CFSetRef _Nullable mandatoryAttributes)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The descriptor of the font that matches best.
CT_EXPORT CTFontDescriptorRef _Nullable CTFontDescriptorCreateMatchingFontDescriptor(CTFontDescriptorRef descriptor, CFSetRef _Nullable mandatoryAttributes)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Values for font descriptor matching state.
typedef CF_ENUM(uint32_t, CTFontDescriptorMatchingState) {
    /// Font descriptor matching did begin.
    kCTFontDescriptorMatchingDidBegin,
    /// Font descriptor matching did finish.
    kCTFontDescriptorMatchingDidFinish,
    /// Font descriptor matching will begin querying.
    kCTFontDescriptorMatchingWillBeginQuerying,
    /// Font descriptor matching stalled.
    kCTFontDescriptorMatchingStalled,
    /// Font descriptor matching will begin downloading.
    kCTFontDescriptorMatchingWillBeginDownloading,
    /// Font descriptor matching downloading.
    kCTFontDescriptorMatchingDownloading,
    /// Font descriptor matching did finish downloading.
    kCTFontDescriptorMatchingDidFinishDownloading,
    /// Font descriptor matching did match.
    kCTFontDescriptorMatchingDidMatch,
    /// Font descriptor matching did fail with error.
    kCTFontDescriptorMatchingDidFailWithError
};

/// Font descriptor matching source descriptor.
CT_EXPORT const CFStringRef kCTFontDescriptorMatchingSourceDescriptor
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Font descriptor matching descriptors.
CT_EXPORT const CFStringRef kCTFontDescriptorMatchingDescriptors
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Font descriptor matching result.
CT_EXPORT const CFStringRef kCTFontDescriptorMatchingResult
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Font descriptor matching percentage.
CT_EXPORT const CFStringRef kCTFontDescriptorMatchingPercentage
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Font descriptor matching current asset size.
CT_EXPORT const CFStringRef kCTFontDescriptorMatchingCurrentAssetSize
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Font descriptor matching total downloaded size.
CT_EXPORT const CFStringRef kCTFontDescriptorMatchingTotalDownloadedSize
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Font descriptor matching total asset size.
CT_EXPORT const CFStringRef kCTFontDescriptorMatchingTotalAssetSize
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Font descriptor matching error.
CT_EXPORT const CFStringRef kCTFontDescriptorMatchingError
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

#if defined(__BLOCKS__)
/// The function for a font descriptor progress handler.
typedef bool (^CTFontDescriptorProgressHandler)(CTFontDescriptorMatchingState state, CFDictionaryRef progressParameter);

/// Matches descriptors and reports each step to a block, which can stop it.
CT_EXPORT bool CTFontDescriptorMatchFontDescriptorsWithProgressHandler(CFArrayRef descriptors, CFSetRef _Nullable mandatoryAttributes, CTFontDescriptorProgressHandler progressBlock)
    CT_AVAILABLE(macos(10.9), ios(6.0), watchos(2.0), tvos(9.0));
#endif

/// The attributes the descriptor was given.
CT_EXPORT CFDictionaryRef CTFontDescriptorCopyAttributes(CTFontDescriptorRef descriptor)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The value of an attribute, from the descriptor or the font it matches.
CT_EXPORT CFTypeRef _Nullable CTFontDescriptorCopyAttribute(CTFontDescriptorRef descriptor, CFStringRef attribute)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// An attribute's value in the user's language, and the language it is in.
CT_EXPORT CFTypeRef _Nullable CTFontDescriptorCopyLocalizedAttribute(CTFontDescriptorRef descriptor, CFStringRef attribute, CFStringRef _Nullable *_Nullable language)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
