#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreVideo/CVPixelBuffer.h>
#import <CoreML/CoreML.h>
#import <CoreMedia/CoreMedia.h>
#import <simd/simd.h>
#import <Vision/VNTypes.h>
#import <Vision/VNGeometry.h>
#import <Vision/VNDetectedPoint.h>
#import <Vision/VNRequestRevisionProviding.h>

@class CIBarcodeDescriptor;
@class MLFeatureValue;
@class VNFaceLandmarks2D;
@class VNPixelBufferObservation;
@class VNImageRequestHandler;
@class VNRecognizedPoint3D;
@class VNHumanBodyRecognizedPoint3D;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNObservation : NSObject <NSCopying, NSSecureCoding, VNRequestRevisionProviding>
@property (readonly, nonatomic, strong) NSUUID * _Nonnull uuid;
@property (readonly, assign, nonatomic) VNConfidence confidence;
@property (readonly, assign, nonatomic) CMTimeRange timeRange API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNDetectedObjectObservation : VNObservation
+ (nonnull instancetype)observationWithBoundingBox:(CGRect)boundingBox;
+ (nonnull instancetype)observationWithRequestRevision:(NSUInteger)requestRevision boundingBox:(CGRect)boundingBox API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0));
@property (readonly, assign, nonatomic) CGRect boundingBox;
@property (readonly, nonatomic, nullable) VNPixelBufferObservation *globalSegmentationMask API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNFaceObservation : VNDetectedObjectObservation
+ (nonnull instancetype)faceObservationWithRequestRevision:(NSUInteger)requestRevision boundingBox:(CGRect)boundingBox roll:(nullable NSNumber *)roll yaw:(nullable NSNumber *)yaw API_DEPRECATED("No longer supported.", macos(10.14, 12.0), ios(12.0, 15.0), tvos(12.0, 15.0));
+ (nonnull instancetype)faceObservationWithRequestRevision:(NSUInteger)requestRevision boundingBox:(CGRect)boundingBox roll:(nullable NSNumber *)roll yaw:(nullable NSNumber *)yaw pitch:(nullable NSNumber *)pitch API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@property (readonly, nonatomic, strong, nullable) VNFaceLandmarks2D *landmarks;
@property (readonly, nonatomic, strong, nullable) NSNumber *faceCaptureQuality API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
@property (readonly, nonatomic, strong, nullable) NSNumber *roll API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0));
@property (readonly, nonatomic, strong, nullable) NSNumber *yaw API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0));
@property (readonly, nonatomic, strong, nullable) NSNumber *pitch API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNClassificationObservation : VNObservation
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0))
@interface VNClassificationObservation(PrecisionRecallAdditions)
@property (readonly, assign, nonatomic) BOOL hasPrecisionRecallCurve;
- (BOOL)hasMinimumRecall:(float)minimumRecall forPrecision:(float)precision;
- (BOOL)hasMinimumPrecision:(float)minimumPrecision forRecall:(float)recall;
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0))
@interface VNRecognizedObjectObservation : VNDetectedObjectObservation
@property (readonly, copy, nonatomic) NSArray<VNClassificationObservation *> * _Nonnull labels;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNCoreMLFeatureValueObservation : VNObservation
@property (readonly, copy, nonatomic) MLFeatureValue * _Nonnull featureValue;
@property (readonly, copy, nonatomic) NSString * _Nonnull featureName API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNPixelBufferObservation : VNObservation
@property (readonly, nonatomic) CVPixelBufferRef pixelBuffer;
@property (readonly, copy, nonatomic, nullable) NSString *featureName API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNRectangleObservation : VNDetectedObjectObservation
+ (nonnull instancetype)rectangleObservationWithRequestRevision:(NSUInteger)requestRevision topLeft:(CGPoint)topLeft bottomLeft:(CGPoint)bottomLeft bottomRight:(CGPoint)bottomRight topRight:(CGPoint)topRight API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), tvos(13.0, 17.0));
+ (nonnull instancetype)rectangleObservationWithRequestRevision:(NSUInteger)requestRevision topLeft:(CGPoint)topLeft topRight:(CGPoint)topRight bottomRight:(CGPoint)bottomRight bottomLeft:(CGPoint)bottomLeft API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
@property (readonly, assign, nonatomic) CGPoint topLeft;
@property (readonly, assign, nonatomic) CGPoint topRight;
@property (readonly, assign, nonatomic) CGPoint bottomLeft;
@property (readonly, assign, nonatomic) CGPoint bottomRight;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNTrajectoryObservation : VNObservation
@property (readonly, copy, nonatomic) NSArray<VNPoint *> * _Nonnull detectedPoints;
@property (readonly, copy, nonatomic) NSArray<VNPoint *> * _Nonnull projectedPoints;
@property (readonly, nonatomic) simd_float3 equationCoefficients;
@property (readonly, assign, nonatomic) CGFloat movingAverageRadius API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNTextObservation : VNRectangleObservation
@property (readonly, copy, nonatomic, nullable) NSArray<VNRectangleObservation *> *characterBoxes;
@end

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface VNRecognizedText : NSObject <NSCopying, NSSecureCoding, VNRequestRevisionProviding>
@property (readonly, copy, nonatomic) NSString * _Nonnull string;
@property (readonly, assign, nonatomic) VNConfidence confidence;
- (nullable VNRectangleObservation *)boundingBoxForRange:(NSRange)range error:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface VNRecognizedTextObservation : VNRectangleObservation
- (nonnull NSArray<VNRecognizedText *> *)topCandidates:(NSUInteger)maxCandidateCount;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNBarcodeObservation : VNRectangleObservation
@property (readonly, copy, nonatomic) VNBarcodeSymbology _Nonnull symbology;
@property (readonly, nonatomic, strong, nullable) CIBarcodeDescriptor *barcodeDescriptor;
@property (readonly, copy, nonatomic, nullable) NSString *payloadStringValue;
@property (readonly, copy, nonatomic, nullable) NSData *payloadData API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@property (readonly, nonatomic) BOOL isGS1DataCarrier API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@property (readonly, nonatomic) BOOL isColorInverted API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@property (readonly, nonatomic) VNBarcodeCompositeType supplementalCompositeType API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@property (readonly, copy, nonatomic, nullable) NSString *supplementalPayloadString API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@property (readonly, copy, nonatomic, nullable) NSData *supplementalPayloadData API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNHorizonObservation : VNObservation
@property (readonly, assign, nonatomic) CGAffineTransform transform;
@property (readonly, assign, nonatomic) CGFloat angle;
- (CGAffineTransform)transformForImageWidth:(size_t)width height:(size_t)height API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNImageAlignmentObservation : VNObservation
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNImageTranslationAlignmentObservation : VNImageAlignmentObservation
@property (readonly, assign, nonatomic) CGAffineTransform alignmentTransform;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNImageHomographicAlignmentObservation : VNImageAlignmentObservation
@property (readonly, assign, nonatomic) matrix_float3x3 warpTransform;
@end

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface VNSaliencyImageObservation : VNPixelBufferObservation
@property (readonly, nonatomic, nullable) NSArray<VNRectangleObservation *> *salientObjects;
@end

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface VNFeaturePrintObservation : VNObservation
@property (readonly, assign, atomic) VNElementType elementType;
@property (readonly, assign, atomic) NSUInteger elementCount;
@property (readonly, atomic, strong) NSData * _Nonnull data;
- (BOOL)computeDistance:(nonnull float *)outDistance toFeaturePrintObservation:(nonnull VNFeaturePrintObservation *)featurePrint error:(NSError * _Nullable * _Nullable)error;
@end

@class VNContour;

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNContoursObservation : VNObservation
@property (readonly) NSInteger contourCount;
- (nullable VNContour *)contourAtIndex:(NSInteger)contourIndex error:(NSError * _Nullable * _Nullable)error;
@property (readonly) NSInteger topLevelContourCount;
@property (readonly) NSArray<VNContour *> * _Nonnull topLevelContours;
- (nullable VNContour *)contourAtIndexPath:(nonnull NSIndexPath *)indexPath error:(NSError * _Nullable * _Nullable)error;
@property (readonly) CGPathRef normalizedPath;
@end

__attribute__((visibility("default"))) extern const VNRecognizedPointGroupKey _Nonnull VNRecognizedPointGroupKeyAll API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNRecognizedPointsObservation : VNObservation
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy) NSArray<VNRecognizedPointKey> * _Nonnull availableKeys;
@property (readonly, copy) NSArray<VNRecognizedPointGroupKey> * _Nonnull availableGroupKeys;
- (nullable VNRecognizedPoint *)recognizedPointForKey:(nonnull VNRecognizedPointKey)pointKey error:(NSError * _Nullable * _Nullable)error;
- (nullable NSDictionary<VNRecognizedPointKey,VNRecognizedPoint *> *)recognizedPointsForGroupKey:(nonnull VNRecognizedPointGroupKey)groupKey error:(NSError * _Nullable * _Nullable)error;
- (nullable MLMultiArray *)keypointsMultiArrayAndReturnError:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0))
@interface VNHumanObservation : VNDetectedObjectObservation
@property (readonly, nonatomic) BOOL upperBodyOnly API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface VNInstanceMaskObservation : VNObservation
@property (readonly, nonatomic) CVPixelBufferRef instanceMask;
@property (readonly, copy) NSIndexSet * _Nonnull allInstances;
- (nullable CVPixelBufferRef)generateMaskForInstances:(nonnull NSIndexSet *)instances error:(NSError * _Nullable * _Nullable)error __attribute__((cf_returns_retained));
- (nullable CVPixelBufferRef)generateMaskedImageOfInstances:(nonnull NSIndexSet *)instances fromRequestHandler:(nonnull VNImageRequestHandler *)requestHandler croppedToInstancesExtent:(BOOL)cropResult error:(NSError * _Nullable * _Nullable)error __attribute__((cf_returns_retained));
- (nullable CVPixelBufferRef)generateScaledMaskForImageForInstances:(nonnull NSIndexSet *)instances fromRequestHandler:(nonnull VNImageRequestHandler *)requestHandler error:(NSError * _Nullable * _Nullable)error __attribute__((cf_returns_retained));
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface VNAnimalBodyPoseObservation : VNRecognizedPointsObservation
@property (readonly, copy) NSArray<VNAnimalBodyPoseObservationJointName> * _Nonnull availableJointNames;
@property (readonly, copy) NSArray<VNAnimalBodyPoseObservationJointsGroupName> * _Nonnull availableJointGroupNames;
- (nullable VNRecognizedPoint *)recognizedPointForJointName:(nonnull VNAnimalBodyPoseObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("recognizedPoint(_:)")));
- (nullable NSDictionary<VNAnimalBodyPoseObservationJointName,VNRecognizedPoint *> *)recognizedPointsForJointsGroupName:(nonnull VNAnimalBodyPoseObservationJointsGroupName)jointsGroupName error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("recognizedPoints(_:)")));
@end

__attribute__((visibility("default"))) extern const VNRecognizedPointGroupKey _Nonnull VNRecognizedPoint3DGroupKeyAll API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNRecognizedPoints3DObservation : VNObservation
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy) NSArray<VNRecognizedPointKey> * _Nonnull availableKeys;
@property (readonly, copy) NSArray<VNRecognizedPointGroupKey> * _Nonnull availableGroupKeys;
- (nullable VNRecognizedPoint3D *)recognizedPointForKey:(nonnull VNRecognizedPointKey)pointKey error:(NSError * _Nullable * _Nullable)error;
- (nullable NSDictionary<VNRecognizedPointKey,VNRecognizedPoint3D *> *)recognizedPointsForGroupKey:(nonnull VNRecognizedPointGroupKey)groupKey error:(NSError * _Nullable * _Nullable)error;
@end

enum __attribute__((enum_extensibility(open))) VNHumanBodyPose3DObservationHeightEstimation : NSInteger;
typedef enum VNHumanBodyPose3DObservationHeightEstimation VNHumanBodyPose3DObservationHeightEstimation;

enum __attribute__((swift_name("VNHumanBodyPose3DObservation.HeightEstimation"))) VNHumanBodyPose3DObservationHeightEstimation : NSInteger {
    VNHumanBodyPose3DObservationHeightEstimationReference = 0,
    VNHumanBodyPose3DObservationHeightEstimationMeasured
};

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface VNHumanBodyPose3DObservation : VNRecognizedPoints3DObservation
@property (readonly) VNHumanBodyPose3DObservationHeightEstimation heightEstimation;
@property (readonly, nonatomic) simd_float4x4 cameraOriginMatrix;
@property (readonly, copy) NSArray<VNHumanBodyPose3DObservationJointsGroupName> * _Nonnull availableJointsGroupNames;
@property (readonly, copy) NSArray<VNHumanBodyPose3DObservationJointName> * _Nonnull availableJointNames;
@property (readonly, nonatomic) float bodyHeight;
- (nullable NSDictionary<VNHumanBodyPose3DObservationJointName,VNHumanBodyRecognizedPoint3D *> *)recognizedPointsForJointsGroupName:(nonnull VNHumanBodyPose3DObservationJointsGroupName)jointsGroupName error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("recognizedPoints(_:)")));
- (nullable VNHumanBodyRecognizedPoint3D *)recognizedPointForJointName:(nonnull VNHumanBodyPose3DObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("recognizedPoint(_:)")));
- (nullable VNPoint *)pointInImageForJointName:(nonnull VNHumanBodyPose3DObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("pointInImage(_:)")));
- (nullable VNHumanBodyPose3DObservationJointName)parentJointNameForJointName:(nonnull VNHumanBodyPose3DObservationJointName)jointName __attribute__((swift_name("parentJointName(_:)")));
- (BOOL)getCameraRelativePosition:(nonnull simd_float4x4 *)modelPositionOut forJointName:(nonnull VNHumanBodyPose3DObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0))
@interface VNImageAestheticsScoresObservation : VNObservation
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, assign, nonatomic) BOOL isUtility;
@property (readonly, assign, nonatomic) float overallScore;
@end

#ifdef __cplusplus
}
#endif
