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
    kCMMetadataIdentifierError_AllocationFailed = -16300,
    kCMMetadataIdentifierError_RequiredParameterMissing = -16301,
    kCMMetadataIdentifierError_BadKey = -16302,
    kCMMetadataIdentifierError_BadKeyLength = -16303,
    kCMMetadataIdentifierError_BadKeyType = -16304,
    kCMMetadataIdentifierError_BadNumberKey = -16305,
    kCMMetadataIdentifierError_BadKeySpace = -16306,
    kCMMetadataIdentifierError_BadIdentifier = -16307,
    kCMMetadataIdentifierError_NoKeyValueAvailable = -16308
};
#else

enum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMMetadataIdentifierError_AllocationFailed = -16300,
    kCMMetadataIdentifierError_RequiredParameterMissing = -16301,
    kCMMetadataIdentifierError_BadKey = -16302,
    kCMMetadataIdentifierError_BadKeyLength = -16303,
    kCMMetadataIdentifierError_BadKeyType = -16304,
    kCMMetadataIdentifierError_BadNumberKey = -16305,
    kCMMetadataIdentifierError_BadKeySpace = -16306,
    kCMMetadataIdentifierError_BadIdentifier = -16307,
    kCMMetadataIdentifierError_NoKeyValueAvailable = -16308
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    kCMMetadataDataTypeRegistryError_AllocationFailed = -16310,
    kCMMetadataDataTypeRegistryError_RequiredParameterMissing = -16311,
    kCMMetadataDataTypeRegistryError_BadDataTypeIdentifier = -16312,
    kCMMetadataDataTypeRegistryError_DataTypeAlreadyRegistered = -16313,
    kCMMetadataDataTypeRegistryError_RequiresConformingBaseType = -16314,
    kCMMetadataDataTypeRegistryError_MultipleConformingBaseTypes = -16315
};
#else

enum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMMetadataDataTypeRegistryError_AllocationFailed = -16310,
    kCMMetadataDataTypeRegistryError_RequiredParameterMissing = -16311,
    kCMMetadataDataTypeRegistryError_BadDataTypeIdentifier = -16312,
    kCMMetadataDataTypeRegistryError_DataTypeAlreadyRegistered = -16313,
    kCMMetadataDataTypeRegistryError_RequiresConformingBaseType = -16314,
    kCMMetadataDataTypeRegistryError_MultipleConformingBaseTypes = -16315
};
#endif
extern const CFStringRef _Nonnull kCMMetadataKeySpace_QuickTimeUserData API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataKeySpace_ISOUserData API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataKeySpace_QuickTimeMetadata API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataKeySpace_iTunes API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataKeySpace_ID3 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataKeySpace_Icy API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataKeySpace_HLSDateRange API_AVAILABLE(macos(10.11.3), ios(9.3), tvos(9.3), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataLocation_ISO6709 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataDirection_Facing API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataPreferredAffineTransform API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataVideoOrientation API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataLivePhotoStillImageTransform API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataLivePhotoStillImageTransformReferenceDimensions API_AVAILABLE(macos(10.15.1), ios(13.2), tvos(13.2), watchos(6.1), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataSegmentIdentifier API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataSceneIlluminance API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataSpatialAudioMix API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataDisplayMaskRectangleMono API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataDisplayMaskRectangleStereoLeft API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataDisplayMaskRectangleStereoRight API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_QuickTimeMetadataPresentationImmersiveMedia API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMMetadataIdentifier_ITUT_T35MetadataSMPTE2094_50 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
extern OSStatus CMMetadataCreateIdentifierForKeyAndKeySpace(CFAllocatorRef _Nullable allocator, CFTypeRef _Nonnull key, CFStringRef _Nonnull keySpace, __attribute__((cf_returns_retained)) CFStringRef _Nullable * _Nonnull identifierOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMMetadataCreateKeyFromIdentifier(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull identifier, __attribute__((cf_returns_retained)) CFTypeRef _Nullable * _Nonnull keyOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMMetadataCreateKeyFromIdentifierAsCFData(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull identifier, __attribute__((cf_returns_retained)) CFDataRef _Nullable * _Nonnull keyOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMMetadataCreateKeySpaceFromIdentifier(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull identifier, __attribute__((cf_returns_retained)) CFStringRef _Nullable * _Nonnull keySpaceOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_RawData API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UTF8 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UTF16 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_MacRoman API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_ISOLatin1 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_GIF API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_JPEG API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_PNG API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_BMP API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_Float32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_Float64 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_SInt8 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_SInt16 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_SInt32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_SInt64 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UInt8 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UInt16 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UInt32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_UInt64 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_PointF32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_DimensionsF32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_RectF32 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_AffineTransformF64 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_PolygonF32 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_PolylineF32 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_JSON API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_PerspectiveTransformF64 API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_RasterRectangleValue API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMMetadataBaseDataType_ExtendedRasterRectangleValue API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMMetadataDataType_QuickTimeMetadataLocation_ISO6709 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataDataType_QuickTimeMetadataDirection API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataDataType_QuickTimeMetadataUUID API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
extern const CFStringRef _Nonnull kCMMetadataDataType_QuickTimeMetadataMilliLux API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
extern const CFStringRef _Nonnull kCMMetadataDataType_QuickTimeMetadataSMPTE2094_50 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
extern OSStatus CMMetadataDataTypeRegistryRegisterDataType(CFStringRef _Nonnull dataType, CFStringRef _Nonnull description, CFArrayRef _Nonnull conformingDataTypes) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMMetadataDataTypeRegistryDataTypeIsRegistered(CFStringRef _Nonnull dataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFStringRef _Nonnull CMMetadataDataTypeRegistryGetDataTypeDescription(CFStringRef _Nonnull dataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFArrayRef _Nonnull CMMetadataDataTypeRegistryGetConformingDataTypes(CFStringRef _Nonnull dataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMMetadataDataTypeRegistryDataTypeConformsToDataType(CFStringRef _Nonnull dataType, CFStringRef _Nonnull conformsToDataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFArrayRef _Nullable CMMetadataDataTypeRegistryGetBaseDataTypes(void) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMMetadataDataTypeRegistryDataTypeIsBaseDataType(CFStringRef _Nonnull dataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFStringRef _Nonnull CMMetadataDataTypeRegistryGetBaseDataTypeForConformingDataType(CFStringRef _Nonnull dataType) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
