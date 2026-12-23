#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CoreImageDefines.h>
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// Something found in an image.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.7))
@interface CIFeature : NSObject
/// What kind of thing it is.
@property (readonly, retain) NSString * _Nonnull type;
/// Where it is in the image.
@property (readonly, assign) CGRect bounds;
@end

/// A face.
__attribute__((visibility("default"))) extern NSString *const _Nonnull CIFeatureTypeFace;
/// A rectangle.
__attribute__((visibility("default"))) extern NSString *const _Nonnull CIFeatureTypeRectangle;
/// A QR code.
__attribute__((visibility("default"))) extern NSString *const _Nonnull CIFeatureTypeQRCode;
/// Text.
__attribute__((visibility("default"))) extern NSString *const _Nonnull CIFeatureTypeText;

/// A face.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.7))
@interface CIFaceFeature : CIFeature {
@protected
    CGRect bounds;
    BOOL hasLeftEyePosition;
    CGPoint leftEyePosition;
    BOOL hasRightEyePosition;
    CGPoint rightEyePosition;
    BOOL hasMouthPosition;
    CGPoint mouthPosition;
    BOOL hasTrackingID;
    int trackingID;
    BOOL hasTrackingFrameCount;
    int trackingFrameCount;
    BOOL hasFaceAngle;
    float faceAngle;
    BOOL hasSmile;
    BOOL leftEyeClosed;
    BOOL rightEyeClosed;
}
/// Where it is in the image.
@property (readonly, assign) CGRect bounds;
/// Whether the left eye was found.
@property (readonly, assign) BOOL hasLeftEyePosition;
/// Where the left eye is.
@property (readonly, assign) CGPoint leftEyePosition;
/// Whether the right eye was found.
@property (readonly, assign) BOOL hasRightEyePosition;
/// Where the right eye is.
@property (readonly, assign) CGPoint rightEyePosition;
/// Whether the mouth was found.
@property (readonly, assign) BOOL hasMouthPosition;
/// Where the mouth is.
@property (readonly, assign) CGPoint mouthPosition;
/// Whether the face is being followed.
@property (readonly, assign) BOOL hasTrackingID;
/// The number of the face while it is followed.
@property (readonly, assign) int trackingID;
/// Whether the images it was in were counted.
@property (readonly, assign) BOOL hasTrackingFrameCount;
/// The number of images it was in.
@property (readonly, assign) int trackingFrameCount;
/// Whether the turn of the face is known.
@property (readonly, assign) BOOL hasFaceAngle;
/// The turn of the face, in degrees.
@property (readonly, assign) float faceAngle;
/// Whether the face smiles.
@property (readonly, assign) BOOL hasSmile;
/// Whether the left eye is closed.
@property (readonly, assign) BOOL leftEyeClosed;
/// Whether the right eye is closed.
@property (readonly, assign) BOOL rightEyeClosed;
@end

/// A rectangle, as it lies in the image.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface CIRectangleFeature : CIFeature {
@protected
    CGRect bounds;
    CGPoint topLeft;
    CGPoint topRight;
    CGPoint bottomLeft;
    CGPoint bottomRight;
}
/// Where it is in the image.
@property (readonly) CGRect bounds;
/// The upper left corner.
@property (readonly) CGPoint topLeft;
/// The upper right corner.
@property (readonly) CGPoint topRight;
/// The lower left corner.
@property (readonly) CGPoint bottomLeft;
/// The lower right corner.
@property (readonly) CGPoint bottomRight;
@end

@class CIQRCodeDescriptor;

/// A QR code.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface CIQRCodeFeature : CIFeature <NSSecureCoding, NSCopying> {
@protected
    CGRect bounds;
    CGPoint topLeft;
    CGPoint topRight;
    CGPoint bottomLeft;
    CGPoint bottomRight;
    CIQRCodeDescriptor *symbolDescriptor;
}
/// Where it is in the image.
@property (readonly) CGRect bounds;
/// The upper left corner.
@property (readonly) CGPoint topLeft;
/// The upper right corner.
@property (readonly) CGPoint topRight;
/// The lower left corner.
@property (readonly) CGPoint bottomLeft;
/// The lower right corner.
@property (readonly) CGPoint bottomRight;
/// The text it holds, or nil.
@property (readonly, nullable) NSString *messageString;
/// The code itself, or nil.
@property (readonly, nullable) CIQRCodeDescriptor *symbolDescriptor API_AVAILABLE(macos(10.13));
@end

/// A piece of text.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CITextFeature : CIFeature
/// Where it is in the image.
@property (readonly) CGRect bounds;
/// The upper left corner.
@property (readonly) CGPoint topLeft;
/// The upper right corner.
@property (readonly) CGPoint topRight;
/// The lower left corner.
@property (readonly) CGPoint bottomLeft;
/// The lower right corner.
@property (readonly) CGPoint bottomRight;
/// The parts it is made of, or nil.
@property (readonly, nullable) NSArray *subFeatures;
@end

#endif

#ifdef __cplusplus
}
#endif
