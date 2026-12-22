#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) CMTagError : OSStatus;
typedef enum CMTagError CMTagError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) CMTagError : OSStatus {
    kCMTagError_ParamErr = -15730,
    kCMTagError_AllocationFailed = -15731
};
#else
typedef OSStatus CMTagError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) {
    kCMTagError_ParamErr = -15730,
    kCMTagError_AllocationFailed = -15731
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMTagCategory : FourCharCode;
typedef enum CMTagCategory CMTagCategory;

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMTagCategory : FourCharCode {
    kCMTagCategory_Undefined __attribute__((swift_private)) = 0,
    kCMTagCategory_MediaType = 'mdia',
    kCMTagCategory_MediaSubType = 'msub',
    kCMTagCategory_TrackID = 'trak',
    kCMTagCategory_ChannelID = 'vchn',
    kCMTagCategory_VideoLayerID = 'vlay',
    kCMTagCategory_PixelFormat = 'pixf',
    kCMTagCategory_PackingType = 'pack',
    kCMTagCategory_ProjectionType = 'proj',
    kCMTagCategory_StereoView = 'eyes',
    kCMTagCategory_StereoViewInterpretation = 'eyip'
};
#else
typedef FourCharCode CMTagCategory;

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    kCMTagCategory_Undefined __attribute__((swift_private)) = 0,
    kCMTagCategory_MediaType = 'mdia',
    kCMTagCategory_MediaSubType = 'msub',
    kCMTagCategory_TrackID = 'trak',
    kCMTagCategory_ChannelID = 'vchn',
    kCMTagCategory_VideoLayerID = 'vlay',
    kCMTagCategory_PixelFormat = 'pixf',
    kCMTagCategory_PackingType = 'pack',
    kCMTagCategory_ProjectionType = 'proj',
    kCMTagCategory_StereoView = 'eyes',
    kCMTagCategory_StereoViewInterpretation = 'eyip'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMTagDataType : uint32_t;
typedef enum CMTagDataType CMTagDataType;

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMTagDataType : uint32_t {
    kCMTagDataType_Invalid __attribute__((swift_private)) = 0,
    kCMTagDataType_SInt64 = 2,
    kCMTagDataType_Float64 = 3,
    kCMTagDataType_OSType = 5,
    kCMTagDataType_Flags = 7
};
#else
typedef uint32_t CMTagDataType;

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    kCMTagDataType_Invalid __attribute__((swift_private)) = 0,
    kCMTagDataType_SInt64 = 2,
    kCMTagDataType_Float64 = 3,
    kCMTagDataType_OSType = 5,
    kCMTagDataType_Flags = 7
};
#endif
typedef uint64_t CMTagValue __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));

struct __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMTag {
    CMTagCategory category;
    CMTagDataType dataType;
    CMTagValue value;
};
typedef struct CMTag CMTag __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern CMTagDataType CMTagGetValueDataType(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagInvalid __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagMediaTypeVideo __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagMediaSubTypeMebx __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagMediaTypeAudio __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagMediaTypeMetadata __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CMStereoViewComponents : uint64_t;
typedef enum CMStereoViewComponents CMStereoViewComponents;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMStereoViewComponents : uint64_t {
    kCMStereoView_None = 0,
    kCMStereoView_LeftEye = 1UL << 0,
    kCMStereoView_RightEye = 1UL << 1
};
#else
typedef uint64_t CMStereoViewComponents;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    kCMStereoView_None = 0,
    kCMStereoView_LeftEye = 1UL << 0,
    kCMStereoView_RightEye = 1UL << 1
};
#endif
extern const CMTag kCMTagStereoLeftEye __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagStereoRightEye __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagStereoLeftAndRightEye __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagStereoNone __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CMStereoViewInterpretationOptions : uint64_t;
typedef enum CMStereoViewInterpretationOptions CMStereoViewInterpretationOptions;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMStereoViewInterpretationOptions : uint64_t {
    kCMStereoViewInterpretation_Default = 0,
    kCMStereoViewInterpretation_StereoOrderReversed = 1UL << 0,
    kCMStereoViewInterpretation_AdditionalViews = 1UL << 1
};
#else
typedef uint64_t CMStereoViewInterpretationOptions;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    kCMStereoViewInterpretation_Default = 0,
    kCMStereoViewInterpretation_StereoOrderReversed = 1UL << 0,
    kCMStereoViewInterpretation_AdditionalViews = 1UL << 1
};
#endif
extern const CMTag kCMTagStereoInterpretationOrderReversed __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMProjectionType : uint64_t;
typedef enum CMProjectionType CMProjectionType;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMProjectionType : uint64_t {
    kCMProjectionType_Rectangular = 'rect',
    kCMProjectionType_Equirectangular = 'equi',
    kCMProjectionType_HalfEquirectangular = 'hequ',
    kCMProjectionType_Fisheye = 'fish',
    kCMProjectionType_ParametricImmersive API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) = 'prim'
};
#else
typedef uint64_t CMProjectionType;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    kCMProjectionType_Rectangular = 'rect',
    kCMProjectionType_Equirectangular = 'equi',
    kCMProjectionType_HalfEquirectangular = 'hequ',
    kCMProjectionType_Fisheye = 'fish',
    kCMProjectionType_ParametricImmersive API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) = 'prim'
};
#endif
extern const CMTag kCMTagProjectionTypeRectangular __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagProjectionTypeEquirectangular __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagProjectionTypeHalfEquirectangular API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
extern const CMTag kCMTagProjectionTypeFisheye __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagProjectionTypeParametricImmersive __attribute__((swift_private)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMPackingType : uint64_t;
typedef enum CMPackingType CMPackingType;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMPackingType : uint64_t {
    kCMPackingType_None = 'none',
    kCMPackingType_SideBySide = 'side',
    kCMPackingType_OverUnder = 'over'
};
#else
typedef uint64_t CMPackingType;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    kCMPackingType_None = 'none',
    kCMPackingType_SideBySide = 'side',
    kCMPackingType_OverUnder = 'over'
};
#endif
extern const CMTag kCMTagPackingTypeNone __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagPackingTypeSideBySide __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CMTag kCMTagPackingTypeOverUnder __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern Boolean CMTagHasSInt64Value(CMTag tag) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern int64_t CMTagGetSInt64Value(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern Boolean CMTagHasFloat64Value(CMTag tag) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern Float64 CMTagGetFloat64Value(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern Boolean CMTagHasOSTypeValue(CMTag tag) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern OSType CMTagGetOSTypeValue(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern Boolean CMTagHasFlagsValue(CMTag tag) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern uint64_t CMTagGetFlagsValue(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern CMTag CMTagMakeWithSInt64Value(CMTagCategory category, int64_t value) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern CMTag CMTagMakeWithFloat64Value(CMTagCategory category, Float64 value) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern CMTag CMTagMakeWithOSTypeValue(CMTagCategory category, OSType value) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern CMTag CMTagMakeWithFlagsValue(CMTagCategory category, uint64_t flagsForTag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern Boolean CMTagEqualToTag(CMTag tag1, CMTag tag2) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern CFComparisonResult CMTagCompare(CMTag tag1, CMTag tag2) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern CFHashCode CMTagHash(CMTag tag) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern CFStringRef _Nullable CMTagCopyDescription(CFAllocatorRef _Nullable allocator, CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern CFDictionaryRef _Nullable CMTagCopyAsDictionary(CMTag tag, CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern CMTag CMTagMakeFromDictionary(CFDictionaryRef _Nonnull dict) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern const CFStringRef kCMTagValueKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern const CFStringRef kCMTagCategoryKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern const CFStringRef kCMTagDataTypeKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));

#ifdef __cplusplus
}
#endif
