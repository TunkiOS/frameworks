#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) CMTagError : OSStatus;
/// What can go wrong with tags.
typedef enum CMTagError CMTagError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) CMTagError : OSStatus {
    /// An argument makes no sense.
    kCMTagError_ParamErr = -15730,
    /// There wasn't enough memory.
    kCMTagError_AllocationFailed = -15731
};
#else
/// What can go wrong with tags.
typedef OSStatus CMTagError;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) {
    /// An argument makes no sense.
    kCMTagError_ParamErr = -15730,
    /// There wasn't enough memory.
    kCMTagError_AllocationFailed = -15731
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMTagCategory : FourCharCode;
/// What a tag tells about.
typedef enum CMTagCategory CMTagCategory;

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMTagCategory : FourCharCode {
    kCMTagCategory_Undefined __attribute__((swift_private)) = 0,
    /// The tag tells of the media type.
    kCMTagCategory_MediaType = 'mdia',
    /// The tag tells of the media sub type.
    kCMTagCategory_MediaSubType = 'msub',
    /// The tag tells of the track ID.
    kCMTagCategory_TrackID = 'trak',
    /// The tag tells of the channel ID.
    kCMTagCategory_ChannelID = 'vchn',
    /// The tag tells of the video layer ID.
    kCMTagCategory_VideoLayerID = 'vlay',
    /// The tag tells of the pixel format.
    kCMTagCategory_PixelFormat = 'pixf',
    /// The tag tells of the packing type.
    kCMTagCategory_PackingType = 'pack',
    /// The tag tells of the projection type.
    kCMTagCategory_ProjectionType = 'proj',
    /// The tag tells of the stereo view.
    kCMTagCategory_StereoView = 'eyes',
    /// The tag tells of the stereo view interpretation.
    kCMTagCategory_StereoViewInterpretation = 'eyip'
};
#else
/// What a tag tells about.
typedef FourCharCode CMTagCategory;

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    kCMTagCategory_Undefined __attribute__((swift_private)) = 0,
    /// The tag tells of the media type.
    kCMTagCategory_MediaType = 'mdia',
    /// The tag tells of the media sub type.
    kCMTagCategory_MediaSubType = 'msub',
    /// The tag tells of the track ID.
    kCMTagCategory_TrackID = 'trak',
    /// The tag tells of the channel ID.
    kCMTagCategory_ChannelID = 'vchn',
    /// The tag tells of the video layer ID.
    kCMTagCategory_VideoLayerID = 'vlay',
    /// The tag tells of the pixel format.
    kCMTagCategory_PixelFormat = 'pixf',
    /// The tag tells of the packing type.
    kCMTagCategory_PackingType = 'pack',
    /// The tag tells of the projection type.
    kCMTagCategory_ProjectionType = 'proj',
    /// The tag tells of the stereo view.
    kCMTagCategory_StereoView = 'eyes',
    /// The tag tells of the stereo view interpretation.
    kCMTagCategory_StereoViewInterpretation = 'eyip'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMTagDataType : uint32_t;
/// The kind of value that a tag has.
typedef enum CMTagDataType CMTagDataType;

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMTagDataType : uint32_t {
    kCMTagDataType_Invalid __attribute__((swift_private)) = 0,
    /// A whole number.
    kCMTagDataType_SInt64 = 2,
    /// A number that can have a fraction.
    kCMTagDataType_Float64 = 3,
    /// A code of four characters.
    kCMTagDataType_OSType = 5,
    /// A set of bits.
    kCMTagDataType_Flags = 7
};
#else
/// The kind of value that a tag has.
typedef uint32_t CMTagDataType;

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    kCMTagDataType_Invalid __attribute__((swift_private)) = 0,
    /// A whole number.
    kCMTagDataType_SInt64 = 2,
    /// A number that can have a fraction.
    kCMTagDataType_Float64 = 3,
    /// A code of four characters.
    kCMTagDataType_OSType = 5,
    /// A set of bits.
    kCMTagDataType_Flags = 7
};
#endif
/// The bits of a tag's value.
typedef uint64_t CMTagValue __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));

struct __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMTag {
    CMTagCategory category;
    CMTagDataType dataType;
    CMTagValue value;
};
/// One thing told of media: a category and a value.
typedef struct CMTag CMTag __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// The kind of value that a tag has.
extern CMTagDataType CMTagGetValueDataType(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag that says nothing.
extern const CMTag kCMTagInvalid __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for video.
extern const CMTag kCMTagMediaTypeVideo __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for metadata with a table of keys.
extern const CMTag kCMTagMediaSubTypeMebx __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for audio.
extern const CMTag kCMTagMediaTypeAudio __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for metadata.
extern const CMTag kCMTagMediaTypeMetadata __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CMStereoViewComponents : uint64_t;
/// Which eyes there are pictures for.
typedef enum CMStereoViewComponents CMStereoViewComponents;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMStereoViewComponents : uint64_t {
    /// For no eye in particular.
    kCMStereoView_None = 0,
    /// For the left eye.
    kCMStereoView_LeftEye = 1UL << 0,
    /// For the right eye.
    kCMStereoView_RightEye = 1UL << 1
};
#else
/// Which eyes there are pictures for.
typedef uint64_t CMStereoViewComponents;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    /// For no eye in particular.
    kCMStereoView_None = 0,
    /// For the left eye.
    kCMStereoView_LeftEye = 1UL << 0,
    /// For the right eye.
    kCMStereoView_RightEye = 1UL << 1
};
#endif
/// A tag for pictures for the left eye.
extern const CMTag kCMTagStereoLeftEye __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for pictures for the right eye.
extern const CMTag kCMTagStereoRightEye __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for pictures for both eyes.
extern const CMTag kCMTagStereoLeftAndRightEye __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for pictures for no eye in particular.
extern const CMTag kCMTagStereoNone __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CMStereoViewInterpretationOptions : uint64_t;
/// How pictures for two eyes are to be read.
typedef enum CMStereoViewInterpretationOptions CMStereoViewInterpretationOptions;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMStereoViewInterpretationOptions : uint64_t {
    /// As usual.
    kCMStereoViewInterpretation_Default = 0,
    /// The right eye comes first.
    kCMStereoViewInterpretation_StereoOrderReversed = 1UL << 0,
    /// There are views besides those of the eyes.
    kCMStereoViewInterpretation_AdditionalViews = 1UL << 1
};
#else
/// How pictures for two eyes are to be read.
typedef uint64_t CMStereoViewInterpretationOptions;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    /// As usual.
    kCMStereoViewInterpretation_Default = 0,
    /// The right eye comes first.
    kCMStereoViewInterpretation_StereoOrderReversed = 1UL << 0,
    /// There are views besides those of the eyes.
    kCMStereoViewInterpretation_AdditionalViews = 1UL << 1
};
#endif
/// A tag for pictures of which the right eye's comes first.
extern const CMTag kCMTagStereoInterpretationOrderReversed __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMProjectionType : uint64_t;
/// How a picture is spread around the viewer.
typedef enum CMProjectionType CMProjectionType;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMProjectionType : uint64_t {
    /// The projection rectangular.
    kCMProjectionType_Rectangular = 'rect',
    /// The projection equirectangular.
    kCMProjectionType_Equirectangular = 'equi',
    /// The projection half equirectangular.
    kCMProjectionType_HalfEquirectangular = 'hequ',
    /// The projection fisheye.
    kCMProjectionType_Fisheye = 'fish',
    kCMProjectionType_ParametricImmersive API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) = 'prim'
};
#else
/// How a picture is spread around the viewer.
typedef uint64_t CMProjectionType;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    /// The projection rectangular.
    kCMProjectionType_Rectangular = 'rect',
    /// The projection equirectangular.
    kCMProjectionType_Equirectangular = 'equi',
    /// The projection half equirectangular.
    kCMProjectionType_HalfEquirectangular = 'hequ',
    /// The projection fisheye.
    kCMProjectionType_Fisheye = 'fish',
    kCMProjectionType_ParametricImmersive API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) = 'prim'
};
#endif
/// A tag for the projection rectangular.
extern const CMTag kCMTagProjectionTypeRectangular __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for the projection equirectangular.
extern const CMTag kCMTagProjectionTypeEquirectangular __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for the projection half equirectangular.
extern const CMTag kCMTagProjectionTypeHalfEquirectangular API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// A tag for the projection fisheye.
extern const CMTag kCMTagProjectionTypeFisheye __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for the projection parametric immersive.
extern const CMTag kCMTagProjectionTypeParametricImmersive __attribute__((swift_private)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMPackingType : uint64_t;
/// How the pictures for two eyes share one.
typedef enum CMPackingType CMPackingType;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) CMPackingType : uint64_t {
    /// The packing none.
    kCMPackingType_None = 'none',
    /// The packing side by side.
    kCMPackingType_SideBySide = 'side',
    /// The packing over under.
    kCMPackingType_OverUnder = 'over'
};
#else
/// How the pictures for two eyes share one.
typedef uint64_t CMPackingType;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    /// The packing none.
    kCMPackingType_None = 'none',
    /// The packing side by side.
    kCMPackingType_SideBySide = 'side',
    /// The packing over under.
    kCMPackingType_OverUnder = 'over'
};
#endif
/// A tag for the packing none.
extern const CMTag kCMTagPackingTypeNone __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for the packing side by side.
extern const CMTag kCMTagPackingTypeSideBySide __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A tag for the packing over under.
extern const CMTag kCMTagPackingTypeOverUnder __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Whether the value is a whole number.
extern Boolean CMTagHasSInt64Value(CMTag tag) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The value of a tag as a whole number.
extern int64_t CMTagGetSInt64Value(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Whether the value is a number that can have a fraction.
extern Boolean CMTagHasFloat64Value(CMTag tag) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The value of a tag as a number that can have a fraction.
extern Float64 CMTagGetFloat64Value(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Whether the value is a code of four characters.
extern Boolean CMTagHasOSTypeValue(CMTag tag) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The value of a tag as a code of four characters.
extern OSType CMTagGetOSTypeValue(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Whether the value is a set of bits.
extern Boolean CMTagHasFlagsValue(CMTag tag) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The value of a tag as a set of bits.
extern uint64_t CMTagGetFlagsValue(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Makes a tag with a whole number.
extern CMTag CMTagMakeWithSInt64Value(CMTagCategory category, int64_t value) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Makes a tag with a number that can have a fraction.
extern CMTag CMTagMakeWithFloat64Value(CMTagCategory category, Float64 value) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Makes a tag with a code of four characters.
extern CMTag CMTagMakeWithOSTypeValue(CMTagCategory category, OSType value) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Makes a tag with a set of bits.
extern CMTag CMTagMakeWithFlagsValue(CMTagCategory category, uint64_t flagsForTag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Whether two tags are the same.
extern Boolean CMTagEqualToTag(CMTag tag1, CMTag tag2) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Which of two tags comes first.
extern CFComparisonResult CMTagCompare(CMTag tag1, CMTag tag2) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// A number that is the same for tags that are the same.
extern CFHashCode CMTagHash(CMTag tag) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// A tag in words.
extern CFStringRef _Nullable CMTagCopyDescription(CFAllocatorRef _Nullable allocator, CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A dictionary that says the same as a tag.
extern CFDictionaryRef _Nullable CMTagCopyAsDictionary(CMTag tag, CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The tag that a dictionary tells of, or an invalid one.
extern CMTag CMTagMakeFromDictionary(CFDictionaryRef _Nonnull dict) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The name of the value in the dictionary of a tag.
extern const CFStringRef kCMTagValueKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The name of the category in the dictionary of a tag.
extern const CFStringRef kCMTagCategoryKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
/// The name of the data type in the dictionary of a tag.
extern const CFStringRef kCMTagDataTypeKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));

/// What a tag tells about.
static inline CMTagCategory CMTagGetCategory(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) { return tag.category; }
/// The bits of a tag's value.
static inline CMTagValue CMTagGetValue(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) { return tag.value; }
/// Whether a tag says something.
static inline Boolean CMTagIsValid(CMTag tag) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) { return tag.dataType != kCMTagDataType_Invalid; }
/// Whether a tag is of a category.
static inline Boolean CMTagHasCategory(CMTag tag, CMTagCategory category) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) { return tag.category == category; }
/// Whether two tags are of the same category.
static inline Boolean CMTagCategoryEqualToTagCategory(CMTag tag1, CMTag tag2) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) { return tag1.category == tag2.category; }
/// Whether two tags have the same category and value.
static inline Boolean CMTagCategoryValueEqualToValue(CMTag tag1, CMTag tag2) __attribute__((availability(swift, unavailable, message="Not available in Swift."))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    return tag1.category == tag2.category && tag1.dataType == tag2.dataType && tag1.value == tag2.value;
}
/// Whether a tag says something.
#define CMTAG_IS_VALID(tag) CMTagIsValid(tag)
/// Whether a tag says nothing.
#define CMTAG_IS_INVALID(tag) (!CMTagIsValid(tag))

#ifdef __cplusplus
}
#endif
