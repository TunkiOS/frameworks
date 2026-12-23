#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMedia/CMFormatDescription.h>
#include <CoreMedia/CMBlockBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    /// There wasn't enough memory.
    kCMMetadataIdentifierError_AllocationFailed = -16300,
    /// Something that is needed was not given.
    kCMMetadataIdentifierError_RequiredParameterMissing = -16301,
    /// The error: bad key.
    kCMMetadataIdentifierError_BadKey = -16302,
    /// The error: bad key length.
    kCMMetadataIdentifierError_BadKeyLength = -16303,
    /// The error: bad key type.
    kCMMetadataIdentifierError_BadKeyType = -16304,
    /// The error: bad number key.
    kCMMetadataIdentifierError_BadNumberKey = -16305,
    /// The error: bad key space.
    kCMMetadataIdentifierError_BadKeySpace = -16306,
    /// The error: bad identifier.
    kCMMetadataIdentifierError_BadIdentifier = -16307,
    /// The error: no key value available.
    kCMMetadataIdentifierError_NoKeyValueAvailable = -16308
};
#else

enum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// There wasn't enough memory.
    kCMMetadataIdentifierError_AllocationFailed = -16300,
    /// Something that is needed was not given.
    kCMMetadataIdentifierError_RequiredParameterMissing = -16301,
    /// The error: bad key.
    kCMMetadataIdentifierError_BadKey = -16302,
    /// The error: bad key length.
    kCMMetadataIdentifierError_BadKeyLength = -16303,
    /// The error: bad key type.
    kCMMetadataIdentifierError_BadKeyType = -16304,
    /// The error: bad number key.
    kCMMetadataIdentifierError_BadNumberKey = -16305,
    /// The error: bad key space.
    kCMMetadataIdentifierError_BadKeySpace = -16306,
    /// The error: bad identifier.
    kCMMetadataIdentifierError_BadIdentifier = -16307,
    /// The error: no key value available.
    kCMMetadataIdentifierError_NoKeyValueAvailable = -16308
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    /// There wasn't enough memory.
    kCMMetadataDataTypeRegistryError_AllocationFailed = -16310,
    /// Something that is needed was not given.
    kCMMetadataDataTypeRegistryError_RequiredParameterMissing = -16311,
    /// The error: bad data type identifier.
    kCMMetadataDataTypeRegistryError_BadDataTypeIdentifier = -16312,
    /// The error: data type already registered.
    kCMMetadataDataTypeRegistryError_DataTypeAlreadyRegistered = -16313,
    /// The error: requires conforming base type.
    kCMMetadataDataTypeRegistryError_RequiresConformingBaseType = -16314,
    /// The error: multiple conforming base types.
    kCMMetadataDataTypeRegistryError_MultipleConformingBaseTypes = -16315
};
#else

enum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// There wasn't enough memory.
    kCMMetadataDataTypeRegistryError_AllocationFailed = -16310,
    /// Something that is needed was not given.
    kCMMetadataDataTypeRegistryError_RequiredParameterMissing = -16311,
    /// The error: bad data type identifier.
    kCMMetadataDataTypeRegistryError_BadDataTypeIdentifier = -16312,
    /// The error: data type already registered.
    kCMMetadataDataTypeRegistryError_DataTypeAlreadyRegistered = -16313,
    /// The error: requires conforming base type.
    kCMMetadataDataTypeRegistryError_RequiresConformingBaseType = -16314,
    /// The error: multiple conforming base types.
    kCMMetadataDataTypeRegistryError_MultipleConformingBaseTypes = -16315
};
#endif
/// The space of keys of QuickTimeUserData.
extern const CFStringRef _Nonnull kCMMetadataKeySpace_QuickTimeUserData API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The space of keys of ISOUserData.
extern const CFStringRef _Nonnull kCMMetadataKeySpace_ISOUserData API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The space of keys of QuickTimeMetadata.
extern const CFStringRef _Nonnull kCMMetadataKeySpace_QuickTimeMetadata API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The space of keys of iTunes.
extern const CFStringRef _Nonnull kCMMetadataKeySpace_iTunes API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The space of keys of ID3.
extern const CFStringRef _Nonnull kCMMetadataKeySpace_ID3 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The space of keys of Icy.
extern const CFStringRef _Nonnull kCMMetadataKeySpace_Icy API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The space of keys of HLSDateRange.
extern const CFStringRef _Nonnull kCMMetadataKeySpace_HLSDateRange API_AVAILABLE(macos(10.11.3), ios(9.3), tvos(9.3), watchos(6.0), visionos(1.0));
/// The identifier of the location ISO6709.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataLocation_ISO6709 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The identifier of the direction facing.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataDirection_Facing API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The identifier of the preferred affine transform.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataPreferredAffineTransform API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The identifier of the video orientation.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataVideoOrientation API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The identifier of the live photo still image transform.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataLivePhotoStillImageTransform API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// The identifier of the live photo still image transform reference dimensions.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataLivePhotoStillImageTransformReferenceDimensions API_AVAILABLE(macos(10.15.1), ios(13.2), tvos(13.2), watchos(6.1), visionos(1.0));
/// The identifier of the segment identifier.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataSegmentIdentifier API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// The identifier of the scene illuminance.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataSceneIlluminance API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// The identifier of the spatial audio mix.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataSpatialAudioMix API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The identifier of the display mask rectangle mono.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataDisplayMaskRectangleMono API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The identifier of the display mask rectangle stereo left.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataDisplayMaskRectangleStereoLeft API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The identifier of the display mask rectangle stereo right.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataDisplayMaskRectangleStereoRight API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The identifier of the presentation immersive media.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataPresentationImmersiveMedia API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The identifier of the ITUT t 35 metadata SMPTE2094 50.
extern const CFStringRef _Nonnull kCMMetadataIdentifier_ITUT_T35MetadataSMPTE2094_50 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
/// Makes an identifier of a key and the space it is in.
extern OSStatus CMMetadataCreateIdentifierForKeyAndKeySpace(CFAllocatorRef _Nullable allocator, CFTypeRef _Nonnull key, CFStringRef _Nonnull keySpace, __attribute__((cf_returns_retained)) CFStringRef _Nullable * _Nonnull identifierOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The key in an identifier, in the form its space has.
extern OSStatus CMMetadataCreateKeyFromIdentifier(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull identifier, __attribute__((cf_returns_retained)) CFTypeRef _Nullable * _Nonnull keyOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The bytes of the key in an identifier.
extern OSStatus CMMetadataCreateKeyFromIdentifierAsCFData(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull identifier, __attribute__((cf_returns_retained)) CFDataRef _Nullable * _Nonnull keyOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The space of the key in an identifier.
extern OSStatus CMMetadataCreateKeySpaceFromIdentifier(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull identifier, __attribute__((cf_returns_retained)) CFStringRef _Nullable * _Nonnull keySpaceOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form RawData.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_RawData API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form UTF8.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UTF8 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form UTF16.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UTF16 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form MacRoman.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_MacRoman API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
/// The type of values in the form ISOLatin1.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_ISOLatin1 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
/// The type of values in the form GIF.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_GIF API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form JPEG.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_JPEG API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form PNG.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_PNG API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form BMP.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_BMP API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form Float32.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_Float32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form Float64.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_Float64 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form SInt8.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_SInt8 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form SInt16.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_SInt16 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form SInt32.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_SInt32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form SInt64.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_SInt64 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form UInt8.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UInt8 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form UInt16.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UInt16 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form UInt32.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UInt32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form UInt64.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UInt64 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form PointF32.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_PointF32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form DimensionsF32.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_DimensionsF32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form RectF32.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_RectF32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form AffineTransformF64.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_AffineTransformF64 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form PolygonF32.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_PolygonF32 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form PolylineF32.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_PolylineF32 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form JSON.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_JSON API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form PerspectiveTransformF64.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_PerspectiveTransformF64 API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// The type of values in the form RasterRectangleValue.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_RasterRectangleValue API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The type of values in the form ExtendedRasterRectangleValue.
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_ExtendedRasterRectangleValue API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The type of values in the form Location ISO6709.
extern const CFStringRef _Nonnull kCMMetadataDataType_QuickTimeMetadataLocation_ISO6709 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form Direction.
extern const CFStringRef _Nonnull kCMMetadataDataType_QuickTimeMetadataDirection API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The type of values in the form UUID.
extern const CFStringRef _Nonnull kCMMetadataDataType_QuickTimeMetadataUUID API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// The type of values in the form MilliLux.
extern const CFStringRef _Nonnull kCMMetadataDataType_QuickTimeMetadataMilliLux API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// The type of values in the form SMPTE2094 50.
extern const CFStringRef _Nonnull kCMMetadataDataType_QuickTimeMetadataSMPTE2094_50 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
/// Defines a type of value that is a special case of others.
extern OSStatus CMMetadataDataTypeRegistryRegisterDataType(CFStringRef _Nonnull dataType, CFStringRef _Nonnull description, CFArrayRef _Nonnull conformingDataTypes) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether a type is known.
extern Boolean CMMetadataDataTypeRegistryDataTypeIsRegistered(CFStringRef _Nonnull dataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// What a type is for.
extern CFStringRef _Nonnull CMMetadataDataTypeRegistryGetDataTypeDescription(CFStringRef _Nonnull dataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The types that a type is a special case of.
extern CFArrayRef _Nonnull CMMetadataDataTypeRegistryGetConformingDataTypes(CFStringRef _Nonnull dataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether a type is the same as another or a special case of it.
extern Boolean CMMetadataDataTypeRegistryDataTypeConformsToDataType(CFStringRef _Nonnull dataType, CFStringRef _Nonnull conformsToDataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The basic types.
extern CFArrayRef _Nullable CMMetadataDataTypeRegistryGetBaseDataTypes(void) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether a type is a basic one.
extern Boolean CMMetadataDataTypeRegistryDataTypeIsBaseDataType(CFStringRef _Nonnull dataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The basic type that a type comes from.
extern CFStringRef _Nonnull CMMetadataDataTypeRegistryGetBaseDataTypeForConformingDataType(CFStringRef _Nonnull dataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
