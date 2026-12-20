#import <CoreImage/CoreImageDefines.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class CIQRCodeDescriptor;

/// Something a detector found in an image.
@interface CIFeature : NSObject

/// The kind of feature: one of the `CIFeatureType` names.
@property (readonly, retain) NSString *type;
/// The rectangle the feature covers, in the image's coordinates.
@property (readonly, assign) CGRect bounds;

@end

/// The `type` of a face feature.
extern NSString * const CIFeatureTypeFace;
/// The `type` of a qr code feature.
extern NSString * const CIFeatureTypeQRCode;
/// The `type` of a rectangle feature.
extern NSString * const CIFeatureTypeRectangle;
/// The `type` of a text feature.
extern NSString * const CIFeatureTypeText;

/// A face, with the positions of its eyes and mouth when they are known.
@interface CIFaceFeature : CIFeature

/// The rectangle the face covers.
@property (readonly, assign) CGRect bounds;
/// Whether the left eye's position is known.
@property (readonly, assign) BOOL hasLeftEyePosition;
/// The position of the left eye.
@property (readonly, assign) CGPoint leftEyePosition;
/// Whether the right eye's position is known.
@property (readonly, assign) BOOL hasRightEyePosition;
/// The position of the right eye.
@property (readonly, assign) CGPoint rightEyePosition;
/// Whether the mouth's position is known.
@property (readonly, assign) BOOL hasMouthPosition;
/// The position of the mouth.
@property (readonly, assign) CGPoint mouthPosition;
/// Whether the face has a tracking identifier.
@property (readonly, assign) BOOL hasTrackingID;
/// The identifier that follows the face from frame to frame.
@property (readonly, assign) int trackingID;
/// Whether the number of frames the face was followed is known.
@property (readonly, assign) BOOL hasTrackingFrameCount;
/// The number of frames the face was followed.
@property (readonly, assign) int trackingFrameCount;
/// Whether the angle of the face is known.
@property (readonly, assign) BOOL hasFaceAngle;
/// The angle of the face, in degrees.
@property (readonly, assign) float faceAngle;
/// Whether the face is smiling.
@property (readonly, assign) BOOL hasSmile;
/// Whether the left eye is closed.
@property (readonly, assign) BOOL leftEyeClosed;
/// Whether the right eye is closed.
@property (readonly, assign) BOOL rightEyeClosed;

@end

/// A rectangle found in an image, with its four corners.
@interface CIRectangleFeature : CIFeature

/// The rectangle that holds the feature.
@property (readonly) CGRect bounds;
/// The top left corner.
@property (readonly) CGPoint topLeft;
/// The top right corner.
@property (readonly) CGPoint topRight;
/// The bottom left corner.
@property (readonly) CGPoint bottomLeft;
/// The bottom right corner.
@property (readonly) CGPoint bottomRight;

@end

/// A QR code found in an image, with its four corners and its message.
@interface CIQRCodeFeature : CIFeature <NSSecureCoding, NSCopying>

/// The rectangle that holds the code.
@property (readonly) CGRect bounds;
/// The top left corner.
@property (readonly) CGPoint topLeft;
/// The top right corner.
@property (readonly) CGPoint topRight;
/// The bottom left corner.
@property (readonly) CGPoint bottomLeft;
/// The bottom right corner.
@property (readonly) CGPoint bottomRight;
/// The text the code holds, if it could be read.
@property (nullable, readonly) NSString *messageString;
/// The code's descriptor; descriptors are not made here, so nil.
@property (nullable, readonly) CIQRCodeDescriptor *symbolDescriptor;

@end

/// A region of text found in an image.
@interface CITextFeature : CIFeature

/// The rectangle that holds the text.
@property (readonly) CGRect bounds;
/// The top left corner.
@property (readonly) CGPoint topLeft;
/// The top right corner.
@property (readonly) CGPoint topRight;
/// The bottom left corner.
@property (readonly) CGPoint bottomLeft;
/// The bottom right corner.
@property (readonly) CGPoint bottomRight;
/// The parts of the text, such as words.
@property (nullable, readonly) NSArray *subFeatures;

@end

NS_ASSUME_NONNULL_END
