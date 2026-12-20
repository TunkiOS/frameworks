#import <CoreImage/CoreImageDefines.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class CIImage;
@class CIContext;
@class CIFeature;

/// Finds features in images: faces, rectangles, QR codes or text. There is
/// no recognizer behind this implementation, so a detector of a known type
/// finds nothing in any image: an empty array.
@interface CIDetector : NSObject

/// Makes a detector of a type; nil, with a message in the log, for a type that is not known.
+ (nullable CIDetector *)detectorOfType:(NSString *)type context:(nullable CIContext *)context
                                options:(nullable NSDictionary<NSString *, id> *)options;
/// The features in an image, best first; none are found here.
- (NSArray<CIFeature *> *)featuresInImage:(CIImage *)image;
/// The features in an image, best first, with options; none are found here.
- (NSArray<CIFeature *> *)featuresInImage:(CIImage *)image options:(nullable NSDictionary<NSString *, id> *)options;

@end

/// Option key: the trade-off between speed and accuracy.
extern NSString * const CIDetectorAccuracy;
/// Accuracy value: favor accuracy.
extern NSString * const CIDetectorAccuracyHigh;
/// Accuracy value: favor speed.
extern NSString * const CIDetectorAccuracyLow;
/// Option key: the aspect ratio of the rectangles to find.
extern NSString * const CIDetectorAspectRatio;
/// Option key: whether to look for closed eyes.
extern NSString * const CIDetectorEyeBlink;
/// Option key: the focal length of the lens, for rectangle detection.
extern NSString * const CIDetectorFocalLength;
/// Option key: the EXIF orientation of the image.
extern NSString * const CIDetectorImageOrientation;
/// Option key: the most features to report.
extern NSString * const CIDetectorMaxFeatureCount;
/// Option key: the smallest feature to look for, as a fraction of the image.
extern NSString * const CIDetectorMinFeatureSize;
/// Option key: how many rotations of the image text detection tries.
extern NSString * const CIDetectorNumberOfAngles;
/// Option key: whether text features also report their parts.
extern NSString * const CIDetectorReturnSubFeatures;
/// Option key: whether to look for smiles.
extern NSString * const CIDetectorSmile;
/// Option key: whether faces are followed from frame to frame.
extern NSString * const CIDetectorTracking;
/// Detector type: finds faces.
extern NSString * const CIDetectorTypeFace;
/// Detector type: finds QR codes.
extern NSString * const CIDetectorTypeQRCode;
/// Detector type: finds rectangles.
extern NSString * const CIDetectorTypeRectangle;
/// Detector type: finds regions of text.
extern NSString * const CIDetectorTypeText;

NS_ASSUME_NONNULL_END
