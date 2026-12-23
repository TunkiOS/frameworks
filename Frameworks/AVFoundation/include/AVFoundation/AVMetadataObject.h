#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVCaptureDevice.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMFormatDescription.h>
#import <CoreGraphics/CGGeometry.h>

/// What can be found in a picture.
typedef NSString *AVMetadataObjectType __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.10), ios(6.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
@class AVMetadataObjectInternal;
@class AVTimedMetadataGroup;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(6.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVMetadataObject : NSObject {
@private
    AVMetadataObjectInternal *_objectInternal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) CMTime time;
@property (readonly) CMTime duration;
@property (readonly) CGRect bounds;
@property (readonly) AVMetadataObjectType _Nonnull type;
@property (readonly) NSInteger groupID API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly) NSInteger objectID API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVMetadataObject(AVMetadataObjectCinematicVideoSupport)
@property (readonly) AVCaptureCinematicVideoFocusMode cinematicVideoFocusMode API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isFixedFocus) BOOL fixedFocus API_AVAILABLE(ios(26.0), macCatalyst(26.0), macos(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// Something of this kind in a picture: focus tracked object.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeFocusTrackedObject API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVMetadataFocusTrackedObject : AVMetadataObject <NSCopying>
@end

/// Something of this kind in a picture: cinematic video metadata.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeCinematicVideoMetadata API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(27.0), ios(27.0), macCatalyst(27.0), tvos(27.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVMetadataCinematicVideoMetadataObject : AVMetadataObject <NSCopying>
@property (readonly, nonatomic, class, nullable) CMFormatDescriptionRef cinematicVideoMetadataFormatDescription;
@property (readonly, nonatomic, nullable) AVTimedMetadataGroup *timedMetadataGroup;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVMetadataBodyObject : AVMetadataObject <NSCopying>
@property (readonly) NSInteger bodyID;
@end

/// Something of this kind in a picture: human body.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeHumanBody API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVMetadataHumanBodyObject : AVMetadataBodyObject <NSCopying>
@end

/// Something of this kind in a picture: human full body.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeHumanFullBody API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(14.0), ios(17.0), macCatalyst(17.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVMetadataHumanFullBodyObject : AVMetadataBodyObject <NSCopying>
@end

/// Something of this kind in a picture: cat head.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeCatHead API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVMetadataCatHeadObject : AVMetadataObject <NSCopying>
@end

/// Something of this kind in a picture: cat body.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeCatBody API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVMetadataCatBodyObject : AVMetadataBodyObject <NSCopying>
@end

/// Something of this kind in a picture: dog head.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeDogHead API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(26.0), ios(26.0), macCatalyst(26.0), tvos(26.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVMetadataDogHeadObject : AVMetadataObject <NSCopying>
@end

/// Something of this kind in a picture: dog body.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeDogBody API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVMetadataDogBodyObject : AVMetadataBodyObject <NSCopying>
@end

/// Something of this kind in a picture: salient object.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeSalientObject API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos);

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(visionos, watchos)
@interface AVMetadataSalientObject : AVMetadataObject <NSCopying>
@property (readonly) NSInteger objectID;
@end

/// Something of this kind in a picture: face.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeFace API_AVAILABLE(macos(10.10), ios(6.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
@class AVMetadataFaceObjectInternal;

API_AVAILABLE(macos(10.10), ios(6.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVMetadataFaceObject : AVMetadataObject <NSCopying> {
@private
    AVMetadataFaceObjectInternal *_internal;
}
@property (readonly) NSInteger faceID;
@property (readonly) BOOL hasRollAngle;
@property (readonly) CGFloat rollAngle;
@property (readonly) BOOL hasYawAngle;
@property (readonly) CGFloat yawAngle;
@end

/// Something of this kind in a picture: UPCE code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeUPCECode API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: code39 code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeCode39Code API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: code39 mod43 code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeCode39Mod43Code API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: EAN13 code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeEAN13Code API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: EAN8 code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeEAN8Code API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: code93 code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeCode93Code API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: code128 code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeCode128Code API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: PDF417 code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypePDF417Code API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: QR code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeQRCode API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: aztec code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeAztecCode API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: interleaved2of5 code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeInterleaved2of5Code API_AVAILABLE(macos(10.15), ios(8.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: ITF14 code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeITF14Code API_AVAILABLE(macos(10.15), ios(8.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: data matrix code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeDataMatrixCode API_AVAILABLE(macos(10.15), ios(8.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Something of this kind in a picture: codabar code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeCodabarCode __attribute__((swift_name("codabar"))) API_AVAILABLE(macos(12.3), ios(15.4), macCatalyst(15.4), tvos(15.4)) API_UNAVAILABLE(visionos, watchos);
/// Something of this kind in a picture: GS1 data bar code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeGS1DataBarCode __attribute__((swift_name("gs1DataBar"))) API_AVAILABLE(macos(12.3), ios(15.4), macCatalyst(15.4), tvos(15.4)) API_UNAVAILABLE(visionos, watchos);
/// Something of this kind in a picture: GS1 data bar expanded code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeGS1DataBarExpandedCode __attribute__((swift_name("gs1DataBarExpanded"))) API_AVAILABLE(macos(12.3), ios(15.4), macCatalyst(15.4), tvos(15.4)) API_UNAVAILABLE(visionos, watchos);
/// Something of this kind in a picture: GS1 data bar limited code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeGS1DataBarLimitedCode __attribute__((swift_name("gs1DataBarLimited"))) API_AVAILABLE(macos(12.3), ios(15.4), macCatalyst(15.4), tvos(15.4)) API_UNAVAILABLE(visionos, watchos);
/// Something of this kind in a picture: micro QR code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeMicroQRCode __attribute__((swift_name("microQR"))) API_AVAILABLE(macos(12.3), ios(15.4), macCatalyst(15.4), tvos(15.4)) API_UNAVAILABLE(visionos, watchos);
/// Something of this kind in a picture: micro PDF417 code.
extern const AVMetadataObjectType _Nonnull AVMetadataObjectTypeMicroPDF417Code __attribute__((swift_name("microPDF417"))) API_AVAILABLE(macos(12.3), ios(15.4), macCatalyst(15.4), tvos(15.4)) API_UNAVAILABLE(visionos, watchos);
@class AVMetadataMachineReadableCodeObjectInternal;

API_AVAILABLE(macos(10.15), ios(7.0), macCatalyst(14.0), tvos(9.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVMetadataMachineReadableCodeObject : AVMetadataObject {
@private
    AVMetadataMachineReadableCodeObjectInternal *_internal;
}
@property (readonly) NSArray<NSDictionary *> * _Nonnull corners;
@property (readonly, nullable) NSString *stringValue;
@end

@class CIBarcodeDescriptor;

API_AVAILABLE(ios(7.0), macCatalyst(14.0), macos(10.15), tvos(9.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVMetadataMachineReadableCodeObject(AVMetadataMachineReadableCodeDescriptor)
@property (readonly, nullable) CIBarcodeDescriptor *descriptor API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(10.15), tvos(11.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
