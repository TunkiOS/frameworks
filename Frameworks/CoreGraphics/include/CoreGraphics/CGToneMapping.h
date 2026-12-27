#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFString.h>

/// How brighter content is fitted to the range of what shows it.
typedef CF_ENUM(uint32_t, CGToneMapping) {
    kCGToneMappingDefault = 0,
    kCGToneMappingImageSpecificLumaScaling = 1,
    kCGToneMappingReferenceWhiteBased = 2,
    kCGToneMappingITURecommended CF_SWIFT_NAME(ituRecommended) = 3,
    kCGToneMappingEXRGamma CF_SWIFT_NAME(exrGamma) = 4,
    kCGToneMappingNone = 5
} API_AVAILABLE(macos(15.0), ios(18.0));

/// A method of tone mapping and its options.
typedef struct {
    CGToneMapping method;
    CFDictionaryRef _Nullable options;
} CGContentToneMappingInfo CF_REFINED_FOR_SWIFT;


/// The option for the dynamic range wanted, and its values.
CG_EXTERN const CFStringRef _Nonnull kCGPreferredDynamicRange CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0));
CG_EXTERN const CFStringRef _Nonnull kCGDynamicRangeHigh CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0));
CG_EXTERN const CFStringRef _Nonnull kCGDynamicRangeConstrained CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0));
CG_EXTERN const CFStringRef _Nonnull kCGDynamicRangeStandard CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0));

/// The options for the content's average brightness, relative and in nits.
CG_EXTERN const CFStringRef _Nonnull kCGContentAverageLightLevel CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0));
CG_EXTERN const CFStringRef _Nonnull kCGContentAverageLightLevelNits CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0));
