// Placeholder bodies for what Vision declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Vision/Vision.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreML\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Vision: %s is not implemented\n", name);
    abort();
}

NSUInteger VNElementTypeSize(VNElementType elementType) { Stop(__func__); }
CGPoint VNImagePointForFaceLandmarkPoint(vector_float2 faceLandmarkPoint, CGRect faceBoundingBox, size_t imageWidth, size_t imageHeight) { Stop(__func__); }
CGPoint VNImagePointForNormalizedPoint(CGPoint normalizedPoint, size_t imageWidth, size_t imageHeight) { Stop(__func__); }
CGPoint VNImagePointForNormalizedPointUsingRegionOfInterest(CGPoint normalizedPoint, size_t imageWidth, size_t imageHeight, CGRect roi) { Stop(__func__); }
CGRect VNImageRectForNormalizedRect(CGRect normalizedRect, size_t imageWidth, size_t imageHeight) { Stop(__func__); }
CGRect VNImageRectForNormalizedRectUsingRegionOfInterest(CGRect normalizedRect, size_t imageWidth, size_t imageHeight, CGRect roi) { Stop(__func__); }
CGPoint VNNormalizedFaceBoundingBoxPointForLandmarkPoint(vector_float2 faceLandmarkPoint, CGRect faceBoundingBox, size_t imageWidth, size_t imageHeight) { Stop(__func__); }
CGPoint VNNormalizedPointForImagePoint(CGPoint imagePoint, size_t imageWidth, size_t imageHeight) { Stop(__func__); }
CGPoint VNNormalizedPointForImagePointUsingRegionOfInterest(CGPoint imagePoint, size_t imageWidth, size_t imageHeight, CGRect roi) { Stop(__func__); }
CGRect VNNormalizedRectForImageRect(CGRect imageRect, size_t imageWidth, size_t imageHeight) { Stop(__func__); }
CGRect VNNormalizedRectForImageRectUsingRegionOfInterest(CGRect imageRect, size_t imageWidth, size_t imageHeight, CGRect roi) { Stop(__func__); }
bool VNNormalizedRectIsIdentityRect(CGRect normalizedRect) { Stop(__func__); }

@implementation VNAnimalBodyPoseObservation
- (NSArray<VNAnimalBodyPoseObservationJointName> *)availableJointNames { Stop(__func__); }
- (NSArray<VNAnimalBodyPoseObservationJointsGroupName> *)availableJointGroupNames { Stop(__func__); }
- (nullable VNRecognizedPoint *)recognizedPointForJointName:(nonnull VNAnimalBodyPoseObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSDictionary<VNAnimalBodyPoseObservationJointName,VNRecognizedPoint *> *)recognizedPointsForJointsGroupName:(nonnull VNAnimalBodyPoseObservationJointsGroupName)jointsGroupName error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VNBarcodeObservation
- (VNBarcodeSymbology)symbology { Stop(__func__); }
- (CIBarcodeDescriptor *)barcodeDescriptor { Stop(__func__); }
- (NSString *)payloadStringValue { Stop(__func__); }
- (NSData *)payloadData { Stop(__func__); }
- (BOOL)isGS1DataCarrier { Stop(__func__); }
- (BOOL)isColorInverted { Stop(__func__); }
- (VNBarcodeCompositeType)supplementalCompositeType { Stop(__func__); }
- (NSString *)supplementalPayloadString { Stop(__func__); }
- (NSData *)supplementalPayloadData { Stop(__func__); }
@end

@implementation VNCalculateImageAestheticsScoresRequest
- (NSArray<VNImageAestheticsScoresObservation *> *)results { Stop(__func__); }
@end

@implementation VNCircle
+ (VNCircle *)zeroCircle { Stop(__func__); }
- (nonnull instancetype)initWithCenter:(nonnull VNPoint *)center radius:(double)radius { Stop(__func__); }
- (nonnull instancetype)initWithCenter:(nonnull VNPoint *)center diameter:(double)diameter { Stop(__func__); }
- (BOOL)containsPoint:(nonnull VNPoint *)point { Stop(__func__); }
- (BOOL)containsPoint:(nonnull VNPoint *)point inCircumferentialRingOfWidth:(double)ringWidth { Stop(__func__); }
- (VNPoint *)center { Stop(__func__); }
- (double)radius { Stop(__func__); }
- (double)diameter { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation VNClassificationObservation
- (NSString *)identifier { Stop(__func__); }
- (BOOL)hasPrecisionRecallCurve { Stop(__func__); }
- (BOOL)hasMinimumRecall:(float)minimumRecall forPrecision:(float)precision { Stop(__func__); }
- (BOOL)hasMinimumPrecision:(float)minimumPrecision forRecall:(float)recall { Stop(__func__); }
@end

@implementation VNClassifyImageRequest
+ (nullable NSArray<VNClassificationObservation *> *)knownClassificationsForRevision:(NSUInteger)requestRevision error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSArray<NSString *> *)supportedIdentifiersAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSArray<VNClassificationObservation *> *)results { Stop(__func__); }
@end

@implementation VNContour
- (NSIndexPath *)indexPath { Stop(__func__); }
- (NSInteger)childContourCount { Stop(__func__); }
- (NSArray<VNContour *> *)childContours { Stop(__func__); }
- (nullable VNContour *)childContourAtIndex:(NSUInteger)childContourIndex error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSInteger)pointCount { Stop(__func__); }
- (const simd_float2 *)normalizedPoints { Stop(__func__); }
- (CGPathRef)normalizedPath { Stop(__func__); }
- (float)aspectRatio { Stop(__func__); }
- (nullable VNContour *)polygonApproximationWithEpsilon:(float)epsilon error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSUInteger)requestRevision { Stop(__func__); }
@end

@implementation VNContoursObservation
- (NSInteger)contourCount { Stop(__func__); }
- (nullable VNContour *)contourAtIndex:(NSInteger)contourIndex error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSInteger)topLevelContourCount { Stop(__func__); }
- (NSArray<VNContour *> *)topLevelContours { Stop(__func__); }
- (nullable VNContour *)contourAtIndexPath:(nonnull NSIndexPath *)indexPath error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (CGPathRef)normalizedPath { Stop(__func__); }
@end

@implementation VNCoreMLFeatureValueObservation
- (MLFeatureValue *)featureValue { Stop(__func__); }
- (NSString *)featureName { Stop(__func__); }
@end

@implementation VNCoreMLModel
+ (nullable instancetype)modelForMLModel:(nonnull MLModel *)model error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSString *)inputImageFeatureName { Stop(__func__); }
- (void)setInputImageFeatureName:(NSString *)value { Stop(__func__); }
- (id<MLFeatureProvider>)featureProvider { Stop(__func__); }
- (void)setFeatureProvider:(id<MLFeatureProvider>)value { Stop(__func__); }
@end

@implementation VNCoreMLRequest
- (VNCoreMLModel *)model { Stop(__func__); }
- (VNImageCropAndScaleOption)imageCropAndScaleOption { Stop(__func__); }
- (void)setImageCropAndScaleOption:(VNImageCropAndScaleOption)value { Stop(__func__); }
- (nonnull instancetype)initWithModel:(nonnull VNCoreMLModel *)model { Stop(__func__); }
- (nonnull instancetype)initWithModel:(nonnull VNCoreMLModel *)model completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
@end

@implementation VNDetectAnimalBodyPoseRequest
- (nullable NSArray<VNAnimalBodyPoseObservationJointName> *)supportedJointNamesAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSArray<VNAnimalBodyPoseObservationJointsGroupName> *)supportedJointsGroupNamesAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSArray<VNAnimalBodyPoseObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectBarcodesRequest
+ (NSArray<VNBarcodeSymbology> *)supportedSymbologies { Stop(__func__); }
- (nullable NSArray<VNBarcodeSymbology> *)supportedSymbologiesAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSArray<VNBarcodeSymbology> *)symbologies { Stop(__func__); }
- (void)setSymbologies:(NSArray<VNBarcodeSymbology> *)value { Stop(__func__); }
- (BOOL)coalesceCompositeSymbologies { Stop(__func__); }
- (void)setCoalesceCompositeSymbologies:(BOOL)value { Stop(__func__); }
- (NSArray<VNBarcodeObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectContoursRequest
- (float)contrastAdjustment { Stop(__func__); }
- (void)setContrastAdjustment:(float)value { Stop(__func__); }
- (NSNumber *)contrastPivot { Stop(__func__); }
- (void)setContrastPivot:(NSNumber *)value { Stop(__func__); }
- (BOOL)detectsDarkOnLight { Stop(__func__); }
- (void)setDetectsDarkOnLight:(BOOL)value { Stop(__func__); }
- (BOOL)detectDarkOnLight { Stop(__func__); }
- (void)setDetectDarkOnLight:(BOOL)value { Stop(__func__); }
- (NSUInteger)maximumImageDimension { Stop(__func__); }
- (void)setMaximumImageDimension:(NSUInteger)value { Stop(__func__); }
- (NSArray<VNContoursObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectDocumentSegmentationRequest
- (NSArray<VNRectangleObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectFaceCaptureQualityRequest
- (NSArray<VNFaceObservation *> *)results { Stop(__func__); }
- (NSArray<VNFaceObservation *> *)inputFaceObservations { Stop(__func__); }
- (void)setInputFaceObservations:(NSArray<VNFaceObservation *> *)value { Stop(__func__); }
@end

@implementation VNDetectFaceLandmarksRequest
+ (BOOL)revision:(NSUInteger)requestRevision supportsConstellation:(VNRequestFaceLandmarksConstellation)constellation { Stop(__func__); }
- (VNRequestFaceLandmarksConstellation)constellation { Stop(__func__); }
- (void)setConstellation:(VNRequestFaceLandmarksConstellation)value { Stop(__func__); }
- (NSArray<VNFaceObservation *> *)results { Stop(__func__); }
- (NSArray<VNFaceObservation *> *)inputFaceObservations { Stop(__func__); }
- (void)setInputFaceObservations:(NSArray<VNFaceObservation *> *)value { Stop(__func__); }
@end

@implementation VNDetectFaceRectanglesRequest
- (NSArray<VNFaceObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectHorizonRequest
- (NSArray<VNHorizonObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectHumanBodyPose3DRequest
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nullable NSArray<VNHumanBodyPose3DObservationJointName> *)supportedJointNamesAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSArray<VNHumanBodyPose3DObservationJointsGroupName> *)supportedJointsGroupNamesAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSArray<VNHumanBodyPose3DObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectHumanBodyPoseRequest
+ (nullable NSArray<VNHumanBodyPoseObservationJointName> *)supportedJointNamesForRevision:(NSUInteger)revision error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSArray<VNHumanBodyPoseObservationJointName> *)supportedJointNamesAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable NSArray<VNHumanBodyPoseObservationJointsGroupName> *)supportedJointsGroupNamesForRevision:(NSUInteger)revision error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSArray<VNHumanBodyPoseObservationJointsGroupName> *)supportedJointsGroupNamesAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSArray<VNHumanBodyPoseObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectHumanHandPoseRequest
+ (nullable NSArray<VNHumanHandPoseObservationJointName> *)supportedJointNamesForRevision:(NSUInteger)revision error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSArray<VNHumanHandPoseObservationJointName> *)supportedJointNamesAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable NSArray<VNHumanHandPoseObservationJointsGroupName> *)supportedJointsGroupNamesForRevision:(NSUInteger)revision error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSArray<VNHumanHandPoseObservationJointsGroupName> *)supportedJointsGroupNamesAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSUInteger)maximumHandCount { Stop(__func__); }
- (void)setMaximumHandCount:(NSUInteger)value { Stop(__func__); }
- (NSArray<VNHumanHandPoseObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectHumanRectanglesRequest
- (BOOL)upperBodyOnly { Stop(__func__); }
- (void)setUpperBodyOnly:(BOOL)value { Stop(__func__); }
- (NSArray<VNHumanObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectRectanglesRequest
- (VNAspectRatio)minimumAspectRatio { Stop(__func__); }
- (void)setMinimumAspectRatio:(VNAspectRatio)value { Stop(__func__); }
- (VNAspectRatio)maximumAspectRatio { Stop(__func__); }
- (void)setMaximumAspectRatio:(VNAspectRatio)value { Stop(__func__); }
- (VNDegrees)quadratureTolerance { Stop(__func__); }
- (void)setQuadratureTolerance:(VNDegrees)value { Stop(__func__); }
- (float)minimumSize { Stop(__func__); }
- (void)setMinimumSize:(float)value { Stop(__func__); }
- (VNConfidence)minimumConfidence { Stop(__func__); }
- (void)setMinimumConfidence:(VNConfidence)value { Stop(__func__); }
- (NSUInteger)maximumObservations { Stop(__func__); }
- (void)setMaximumObservations:(NSUInteger)value { Stop(__func__); }
- (NSArray<VNRectangleObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectTextRectanglesRequest
- (BOOL)reportCharacterBoxes { Stop(__func__); }
- (void)setReportCharacterBoxes:(BOOL)value { Stop(__func__); }
- (NSArray<VNTextObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectTrajectoriesRequest
- (nonnull instancetype)initWithFrameAnalysisSpacing:(CMTime)frameAnalysisSpacing trajectoryLength:(NSInteger)trajectoryLength completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (NSInteger)trajectoryLength { Stop(__func__); }
- (float)objectMinimumNormalizedRadius { Stop(__func__); }
- (void)setObjectMinimumNormalizedRadius:(float)value { Stop(__func__); }
- (float)minimumObjectSize { Stop(__func__); }
- (void)setMinimumObjectSize:(float)value { Stop(__func__); }
- (float)objectMaximumNormalizedRadius { Stop(__func__); }
- (void)setObjectMaximumNormalizedRadius:(float)value { Stop(__func__); }
- (float)maximumObjectSize { Stop(__func__); }
- (void)setMaximumObjectSize:(float)value { Stop(__func__); }
- (CMTime)targetFrameTime { Stop(__func__); }
- (void)setTargetFrameTime:(CMTime)value { Stop(__func__); }
- (NSArray<VNTrajectoryObservation *> *)results { Stop(__func__); }
@end

@implementation VNDetectedObjectObservation
+ (nonnull instancetype)observationWithBoundingBox:(CGRect)boundingBox { Stop(__func__); }
+ (nonnull instancetype)observationWithRequestRevision:(NSUInteger)requestRevision boundingBox:(CGRect)boundingBox { Stop(__func__); }
- (CGRect)boundingBox { Stop(__func__); }
- (VNPixelBufferObservation *)globalSegmentationMask { Stop(__func__); }
@end

@implementation VNDetectedPoint
- (VNConfidence)confidence { Stop(__func__); }
@end

@implementation VNFaceLandmarkRegion
- (NSUInteger)pointCount { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (NSUInteger)requestRevision { Stop(__func__); }
@end

@implementation VNFaceLandmarkRegion2D
- (const CGPoint *)normalizedPoints { Stop(__func__); }
- (nonnull const CGPoint *)pointsInImageOfSize:(CGSize)imageSize { Stop(__func__); }
- (NSArray<NSNumber *> *)precisionEstimatesPerPoint { Stop(__func__); }
- (VNPointsClassification)pointsClassification { Stop(__func__); }
@end

@implementation VNFaceLandmarks
- (VNConfidence)confidence { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (NSUInteger)requestRevision { Stop(__func__); }
@end

@implementation VNFaceLandmarks2D
- (VNFaceLandmarkRegion2D *)allPoints { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)faceContour { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)leftEye { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)rightEye { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)leftEyebrow { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)rightEyebrow { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)nose { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)noseCrest { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)medianLine { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)outerLips { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)innerLips { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)leftPupil { Stop(__func__); }
- (VNFaceLandmarkRegion2D *)rightPupil { Stop(__func__); }
@end

@implementation VNFaceObservation
+ (nonnull instancetype)faceObservationWithRequestRevision:(NSUInteger)requestRevision boundingBox:(CGRect)boundingBox roll:(nullable NSNumber *)roll yaw:(nullable NSNumber *)yaw { Stop(__func__); }
+ (nonnull instancetype)faceObservationWithRequestRevision:(NSUInteger)requestRevision boundingBox:(CGRect)boundingBox roll:(nullable NSNumber *)roll yaw:(nullable NSNumber *)yaw pitch:(nullable NSNumber *)pitch { Stop(__func__); }
- (VNFaceLandmarks2D *)landmarks { Stop(__func__); }
- (NSNumber *)faceCaptureQuality { Stop(__func__); }
- (NSNumber *)roll { Stop(__func__); }
- (NSNumber *)yaw { Stop(__func__); }
- (NSNumber *)pitch { Stop(__func__); }
@end

@implementation VNFeaturePrintObservation
- (VNElementType)elementType { Stop(__func__); }
- (NSUInteger)elementCount { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (BOOL)computeDistance:(nonnull float *)outDistance toFeaturePrintObservation:(nonnull VNFeaturePrintObservation *)featurePrint error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VNGenerateAttentionBasedSaliencyImageRequest
- (NSArray<VNSaliencyImageObservation *> *)results { Stop(__func__); }
@end

@implementation VNGenerateForegroundInstanceMaskRequest
- (NSArray<VNInstanceMaskObservation *> *)results { Stop(__func__); }
@end

@implementation VNGenerateImageFeaturePrintRequest
- (VNImageCropAndScaleOption)imageCropAndScaleOption { Stop(__func__); }
- (void)setImageCropAndScaleOption:(VNImageCropAndScaleOption)value { Stop(__func__); }
- (NSArray<VNFeaturePrintObservation *> *)results { Stop(__func__); }
@end

@implementation VNGenerateObjectnessBasedSaliencyImageRequest
- (NSArray<VNSaliencyImageObservation *> *)results { Stop(__func__); }
@end

@implementation VNGenerateOpticalFlowRequest
- (VNGenerateOpticalFlowRequestComputationAccuracy)computationAccuracy { Stop(__func__); }
- (void)setComputationAccuracy:(VNGenerateOpticalFlowRequestComputationAccuracy)value { Stop(__func__); }
- (OSType)outputPixelFormat { Stop(__func__); }
- (void)setOutputPixelFormat:(OSType)value { Stop(__func__); }
- (BOOL)keepNetworkOutput { Stop(__func__); }
- (void)setKeepNetworkOutput:(BOOL)value { Stop(__func__); }
- (NSArray<VNPixelBufferObservation *> *)results { Stop(__func__); }
@end

@implementation VNGeneratePersonInstanceMaskRequest
- (NSArray<VNInstanceMaskObservation *> *)results { Stop(__func__); }
@end

@implementation VNGeneratePersonSegmentationRequest
+ (nonnull instancetype)new { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (VNGeneratePersonSegmentationRequestQualityLevel)qualityLevel { Stop(__func__); }
- (void)setQualityLevel:(VNGeneratePersonSegmentationRequestQualityLevel)value { Stop(__func__); }
- (nullable NSArray<NSNumber *> *)supportedOutputPixelFormatsAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (OSType)outputPixelFormat { Stop(__func__); }
- (void)setOutputPixelFormat:(OSType)value { Stop(__func__); }
- (NSArray<VNPixelBufferObservation *> *)results { Stop(__func__); }
@end

@implementation VNGeometryUtils
+ (nullable VNCircle *)boundingCircleForContour:(nonnull VNContour *)contour error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable VNCircle *)boundingCircleForPoints:(nonnull NSArray<VNPoint *> *)points error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable VNCircle *)boundingCircleForSIMDPoints:(nonnull const simd_float2 *)points pointCount:(NSInteger)pointCount error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (BOOL)calculateArea:(nonnull double *)area forContour:(nonnull VNContour *)contour orientedArea:(BOOL)orientedArea error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (BOOL)calculatePerimeter:(nonnull double *)perimeter forContour:(nonnull VNContour *)contour error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VNHomographicImageRegistrationRequest
- (NSArray<VNImageHomographicAlignmentObservation *> *)results { Stop(__func__); }
@end

@implementation VNHorizonObservation
- (CGAffineTransform)transform { Stop(__func__); }
- (CGFloat)angle { Stop(__func__); }
- (CGAffineTransform)transformForImageWidth:(size_t)width height:(size_t)height { Stop(__func__); }
@end

@implementation VNHumanBodyPose3DObservation
- (VNHumanBodyPose3DObservationHeightEstimation)heightEstimation { Stop(__func__); }
- (simd_float4x4)cameraOriginMatrix { Stop(__func__); }
- (NSArray<VNHumanBodyPose3DObservationJointsGroupName> *)availableJointsGroupNames { Stop(__func__); }
- (NSArray<VNHumanBodyPose3DObservationJointName> *)availableJointNames { Stop(__func__); }
- (float)bodyHeight { Stop(__func__); }
- (nullable NSDictionary<VNHumanBodyPose3DObservationJointName,VNHumanBodyRecognizedPoint3D *> *)recognizedPointsForJointsGroupName:(nonnull VNHumanBodyPose3DObservationJointsGroupName)jointsGroupName error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable VNHumanBodyRecognizedPoint3D *)recognizedPointForJointName:(nonnull VNHumanBodyPose3DObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable VNPoint *)pointInImageForJointName:(nonnull VNHumanBodyPose3DObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable VNHumanBodyPose3DObservationJointName)parentJointNameForJointName:(nonnull VNHumanBodyPose3DObservationJointName)jointName { Stop(__func__); }
- (BOOL)getCameraRelativePosition:(nonnull simd_float4x4 *)modelPositionOut forJointName:(nonnull VNHumanBodyPose3DObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VNHumanBodyPoseObservation
- (NSArray<VNHumanBodyPoseObservationJointName> *)availableJointNames { Stop(__func__); }
- (NSArray<VNHumanBodyPoseObservationJointsGroupName> *)availableJointsGroupNames { Stop(__func__); }
- (nullable VNRecognizedPoint *)recognizedPointForJointName:(nonnull VNHumanBodyPoseObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSDictionary<VNHumanBodyPoseObservationJointName,VNRecognizedPoint *> *)recognizedPointsForJointsGroupName:(nonnull VNHumanBodyPoseObservationJointsGroupName)jointsGroupName error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VNHumanBodyRecognizedPoint3D
- (simd_float4x4)localPosition { Stop(__func__); }
- (VNHumanBodyPose3DObservationJointName)parentJoint { Stop(__func__); }
@end

@implementation VNHumanHandPoseObservation
- (NSArray<VNHumanHandPoseObservationJointName> *)availableJointNames { Stop(__func__); }
- (NSArray<VNHumanHandPoseObservationJointsGroupName> *)availableJointsGroupNames { Stop(__func__); }
- (nullable VNRecognizedPoint *)recognizedPointForJointName:(nonnull VNHumanHandPoseObservationJointName)jointName error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSDictionary<VNHumanHandPoseObservationJointName,VNRecognizedPoint *> *)recognizedPointsForJointsGroupName:(nonnull VNHumanHandPoseObservationJointsGroupName)jointsGroupName error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (VNChirality)chirality { Stop(__func__); }
@end

@implementation VNHumanObservation
- (BOOL)upperBodyOnly { Stop(__func__); }
@end

@implementation VNImageAestheticsScoresObservation
- (BOOL)isUtility { Stop(__func__); }
- (float)overallScore { Stop(__func__); }
@end

@implementation VNImageAlignmentObservation
@end

@implementation VNImageBasedRequest
- (CGRect)regionOfInterest { Stop(__func__); }
- (void)setRegionOfInterest:(CGRect)value { Stop(__func__); }
@end

@implementation VNImageHomographicAlignmentObservation
- (matrix_float3x3)warpTransform { Stop(__func__); }
@end

@implementation VNImageRegistrationRequest
@end

@implementation VNImageRequestHandler
- (nonnull instancetype)initWithCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer depthData:(nonnull AVDepthData *)depthData orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithCGImage:(nonnull CGImageRef)image options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithCGImage:(nonnull CGImageRef)image orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithCIImage:(nonnull CIImage *)image options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithCIImage:(nonnull CIImage *)image orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)imageURL options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)imageURL orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithData:(nonnull NSData *)imageData options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithData:(nonnull NSData *)imageData orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer depthData:(nonnull AVDepthData *)depthData orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VNImageTranslationAlignmentObservation
- (CGAffineTransform)alignmentTransform { Stop(__func__); }
@end

@implementation VNInstanceMaskObservation
- (CVPixelBufferRef)instanceMask { Stop(__func__); }
- (NSIndexSet *)allInstances { Stop(__func__); }
- (nullable CVPixelBufferRef)generateMaskForInstances:(nonnull NSIndexSet *)instances error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable CVPixelBufferRef)generateMaskedImageOfInstances:(nonnull NSIndexSet *)instances fromRequestHandler:(nonnull VNImageRequestHandler *)requestHandler croppedToInstancesExtent:(BOOL)cropResult error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable CVPixelBufferRef)generateScaledMaskForImageForInstances:(nonnull NSIndexSet *)instances fromRequestHandler:(nonnull VNImageRequestHandler *)requestHandler error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VNObservation
- (NSUUID *)uuid { Stop(__func__); }
- (VNConfidence)confidence { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (NSUInteger)requestRevision { Stop(__func__); }
@end

@implementation VNPixelBufferObservation
- (CVPixelBufferRef)pixelBuffer { Stop(__func__); }
- (NSString *)featureName { Stop(__func__); }
@end

@implementation VNPoint
+ (VNPoint *)zeroPoint { Stop(__func__); }
+ (nonnull VNPoint *)pointByApplyingVector:(nonnull VNVector *)vector toPoint:(nonnull VNPoint *)point { Stop(__func__); }
+ (double)distanceBetweenPoint:(nonnull VNPoint *)point1 point:(nonnull VNPoint *)point2 { Stop(__func__); }
- (double)distanceToPoint:(nonnull VNPoint *)point { Stop(__func__); }
- (nonnull instancetype)initWithX:(double)x y:(double)y { Stop(__func__); }
- (nonnull instancetype)initWithLocation:(CGPoint)location { Stop(__func__); }
- (CGPoint)location { Stop(__func__); }
- (double)x { Stop(__func__); }
- (double)y { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation VNPoint3D
- (nullable instancetype)initWithPosition:(simd_float4x4)position { Stop(__func__); }
- (simd_float4x4)position { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation VNRecognizeAnimalsRequest
+ (nullable NSArray<VNAnimalIdentifier> *)knownAnimalIdentifiersForRevision:(NSUInteger)requestRevision error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSArray<VNAnimalIdentifier> *)supportedIdentifiersAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSArray<VNRecognizedObjectObservation *> *)results { Stop(__func__); }
@end

@implementation VNRecognizeTextRequest
+ (nullable NSArray<NSString *> *)supportedRecognitionLanguagesForTextRecognitionLevel:(VNRequestTextRecognitionLevel)recognitionLevel revision:(NSUInteger)requestRevision error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSArray<NSString *> *)supportedRecognitionLanguagesAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSArray<NSString *> *)recognitionLanguages { Stop(__func__); }
- (void)setRecognitionLanguages:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)customWords { Stop(__func__); }
- (void)setCustomWords:(NSArray<NSString *> *)value { Stop(__func__); }
- (VNRequestTextRecognitionLevel)recognitionLevel { Stop(__func__); }
- (void)setRecognitionLevel:(VNRequestTextRecognitionLevel)value { Stop(__func__); }
- (BOOL)usesLanguageCorrection { Stop(__func__); }
- (void)setUsesLanguageCorrection:(BOOL)value { Stop(__func__); }
- (BOOL)automaticallyDetectsLanguage { Stop(__func__); }
- (void)setAutomaticallyDetectsLanguage:(BOOL)value { Stop(__func__); }
- (float)minimumTextHeight { Stop(__func__); }
- (void)setMinimumTextHeight:(float)value { Stop(__func__); }
- (NSArray<VNRecognizedTextObservation *> *)results { Stop(__func__); }
- (VNRequestProgressHandler)progressHandler { Stop(__func__); }
- (void)setProgressHandler:(VNRequestProgressHandler)value { Stop(__func__); }
- (BOOL)indeterminate { Stop(__func__); }
@end

@implementation VNRecognizedObjectObservation
- (NSArray<VNClassificationObservation *> *)labels { Stop(__func__); }
@end

@implementation VNRecognizedPoint
- (VNRecognizedPointKey)identifier { Stop(__func__); }
@end

@implementation VNRecognizedPoint3D
- (VNRecognizedPointKey)identifier { Stop(__func__); }
@end

@implementation VNRecognizedPoints3DObservation
- (NSArray<VNRecognizedPointKey> *)availableKeys { Stop(__func__); }
- (NSArray<VNRecognizedPointGroupKey> *)availableGroupKeys { Stop(__func__); }
- (nullable VNRecognizedPoint3D *)recognizedPointForKey:(nonnull VNRecognizedPointKey)pointKey error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSDictionary<VNRecognizedPointKey,VNRecognizedPoint3D *> *)recognizedPointsForGroupKey:(nonnull VNRecognizedPointGroupKey)groupKey error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VNRecognizedPointsObservation
- (NSArray<VNRecognizedPointKey> *)availableKeys { Stop(__func__); }
- (NSArray<VNRecognizedPointGroupKey> *)availableGroupKeys { Stop(__func__); }
- (nullable VNRecognizedPoint *)recognizedPointForKey:(nonnull VNRecognizedPointKey)pointKey error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSDictionary<VNRecognizedPointKey,VNRecognizedPoint *> *)recognizedPointsForGroupKey:(nonnull VNRecognizedPointGroupKey)groupKey error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable MLMultiArray *)keypointsMultiArrayAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VNRecognizedText
- (NSString *)string { Stop(__func__); }
- (VNConfidence)confidence { Stop(__func__); }
- (nullable VNRectangleObservation *)boundingBoxForRange:(NSRange)range error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (NSUInteger)requestRevision { Stop(__func__); }
@end

@implementation VNRecognizedTextObservation
- (nonnull NSArray<VNRecognizedText *> *)topCandidates:(NSUInteger)maxCandidateCount { Stop(__func__); }
@end

@implementation VNRectangleObservation
+ (nonnull instancetype)rectangleObservationWithRequestRevision:(NSUInteger)requestRevision topLeft:(CGPoint)topLeft bottomLeft:(CGPoint)bottomLeft bottomRight:(CGPoint)bottomRight topRight:(CGPoint)topRight { Stop(__func__); }
+ (nonnull instancetype)rectangleObservationWithRequestRevision:(NSUInteger)requestRevision topLeft:(CGPoint)topLeft topRight:(CGPoint)topRight bottomRight:(CGPoint)bottomRight bottomLeft:(CGPoint)bottomLeft { Stop(__func__); }
- (CGPoint)topLeft { Stop(__func__); }
- (CGPoint)topRight { Stop(__func__); }
- (CGPoint)bottomLeft { Stop(__func__); }
- (CGPoint)bottomRight { Stop(__func__); }
@end

@implementation VNRequest
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (BOOL)preferBackgroundProcessing { Stop(__func__); }
- (void)setPreferBackgroundProcessing:(BOOL)value { Stop(__func__); }
- (BOOL)usesCPUOnly { Stop(__func__); }
- (void)setUsesCPUOnly:(BOOL)value { Stop(__func__); }
- (NSArray<__kindof VNObservation *> *)results { Stop(__func__); }
- (VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (NSUInteger)revision { Stop(__func__); }
- (void)setRevision:(NSUInteger)value { Stop(__func__); }
+ (NSIndexSet *)supportedRevisions { Stop(__func__); }
+ (NSUInteger)defaultRevision { Stop(__func__); }
+ (NSUInteger)currentRevision { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (nullable NSDictionary<VNComputeStage,NSArray<id<MLComputeDeviceProtocol>> *> *)supportedComputeStageDevicesAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable id<MLComputeDeviceProtocol>)computeDeviceForComputeStage:(nonnull VNComputeStage)computeStage { Stop(__func__); }
- (void)setComputeDevice:(nullable id<MLComputeDeviceProtocol>)computeDevice forComputeStage:(nonnull VNComputeStage)computeStage { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VNSaliencyImageObservation
- (NSArray<VNRectangleObservation *> *)salientObjects { Stop(__func__); }
@end

@implementation VNSequenceRequestHandler
- (nonnull instancetype)init { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCGImage:(nonnull CGImageRef)image error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCGImage:(nonnull CGImageRef)image orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCIImage:(nonnull CIImage *)image error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCIImage:(nonnull CIImage *)image orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onImageURL:(nonnull NSURL *)imageURL error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onImageURL:(nonnull NSURL *)imageURL orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onImageData:(nonnull NSData *)imageData error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onImageData:(nonnull NSData *)imageData orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)performRequests:(nonnull NSArray<VNRequest *> *)requests onCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer orientation:(CGImagePropertyOrientation)orientation error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation VNStatefulRequest
- (nonnull instancetype)initWithFrameAnalysisSpacing:(CMTime)frameAnalysisSpacing completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (NSInteger)minimumLatencyFrameCount { Stop(__func__); }
- (CMTime)frameAnalysisSpacing { Stop(__func__); }
@end

@implementation VNTargetedImageRequest
- (nonnull instancetype)initWithTargetedCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCVPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCGImage:(nonnull CGImageRef)cgImage options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCGImage:(nonnull CGImageRef)cgImage options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCGImage:(nonnull CGImageRef)cgImage orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCGImage:(nonnull CGImageRef)cgImage orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCIImage:(nonnull CIImage *)ciImage options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCIImage:(nonnull CIImage *)ciImage options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCIImage:(nonnull CIImage *)ciImage orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCIImage:(nonnull CIImage *)ciImage orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithTargetedImageURL:(nonnull NSURL *)imageURL options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedImageURL:(nonnull NSURL *)imageURL options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithTargetedImageURL:(nonnull NSURL *)imageURL orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedImageURL:(nonnull NSURL *)imageURL orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithTargetedImageData:(nonnull NSData *)imageData options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedImageData:(nonnull NSData *)imageData options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithTargetedImageData:(nonnull NSData *)imageData orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedImageData:(nonnull NSData *)imageData orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithTargetedCMSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer orientation:(CGImagePropertyOrientation)orientation options:(nonnull NSDictionary<VNImageOption,id> *)options completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
@end

@implementation VNTextObservation
- (NSArray<VNRectangleObservation *> *)characterBoxes { Stop(__func__); }
@end

@implementation VNTrackHomographicImageRegistrationRequest
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (NSArray<VNImageHomographicAlignmentObservation *> *)results { Stop(__func__); }
@end

@implementation VNTrackObjectRequest
- (nonnull instancetype)initWithDetectedObjectObservation:(nonnull VNDetectedObjectObservation *)observation { Stop(__func__); }
- (nonnull instancetype)initWithDetectedObjectObservation:(nonnull VNDetectedObjectObservation *)observation completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
@end

@implementation VNTrackOpticalFlowRequest
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (VNTrackOpticalFlowRequestComputationAccuracy)computationAccuracy { Stop(__func__); }
- (void)setComputationAccuracy:(VNTrackOpticalFlowRequestComputationAccuracy)value { Stop(__func__); }
- (OSType)outputPixelFormat { Stop(__func__); }
- (void)setOutputPixelFormat:(OSType)value { Stop(__func__); }
- (BOOL)keepNetworkOutput { Stop(__func__); }
- (void)setKeepNetworkOutput:(BOOL)value { Stop(__func__); }
- (NSArray<VNPixelBufferObservation *> *)results { Stop(__func__); }
@end

@implementation VNTrackRectangleRequest
- (nonnull instancetype)initWithRectangleObservation:(nonnull VNRectangleObservation *)observation { Stop(__func__); }
- (nonnull instancetype)initWithRectangleObservation:(nonnull VNRectangleObservation *)observation completionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
@end

@implementation VNTrackTranslationalImageRegistrationRequest
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler { Stop(__func__); }
- (NSArray<VNImageTranslationAlignmentObservation *> *)results { Stop(__func__); }
@end

@implementation VNTrackingRequest
- (NSUInteger)supportedNumberOfTrackersAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (VNDetectedObjectObservation *)inputObservation { Stop(__func__); }
- (void)setInputObservation:(VNDetectedObjectObservation *)value { Stop(__func__); }
- (VNRequestTrackingLevel)trackingLevel { Stop(__func__); }
- (void)setTrackingLevel:(VNRequestTrackingLevel)value { Stop(__func__); }
- (BOOL)isLastFrame { Stop(__func__); }
- (void)setLastFrame:(BOOL)value { Stop(__func__); }
@end

@implementation VNTrajectoryObservation
- (NSArray<VNPoint *> *)detectedPoints { Stop(__func__); }
- (NSArray<VNPoint *> *)projectedPoints { Stop(__func__); }
- (simd_float3)equationCoefficients { Stop(__func__); }
- (CGFloat)movingAverageRadius { Stop(__func__); }
@end

@implementation VNTranslationalImageRegistrationRequest
- (NSArray<VNImageTranslationAlignmentObservation *> *)results { Stop(__func__); }
@end

@implementation VNVector
+ (VNVector *)zeroVector { Stop(__func__); }
+ (nonnull VNVector *)unitVectorForVector:(nonnull VNVector *)vector { Stop(__func__); }
+ (nonnull VNVector *)vectorByMultiplyingVector:(nonnull VNVector *)vector byScalar:(double)scalar { Stop(__func__); }
+ (nonnull VNVector *)vectorByAddingVector:(nonnull VNVector *)v1 toVector:(nonnull VNVector *)v2 { Stop(__func__); }
+ (nonnull VNVector *)vectorBySubtractingVector:(nonnull VNVector *)v1 fromVector:(nonnull VNVector *)v2 { Stop(__func__); }
+ (double)dotProductOfVector:(nonnull VNVector *)v1 vector:(nonnull VNVector *)v2 { Stop(__func__); }
- (nonnull instancetype)initWithXComponent:(double)x yComponent:(double)y { Stop(__func__); }
- (nonnull instancetype)initWithR:(double)r theta:(double)theta { Stop(__func__); }
- (nonnull instancetype)initWithVectorHead:(nonnull VNPoint *)head tail:(nonnull VNPoint *)tail { Stop(__func__); }
- (double)x { Stop(__func__); }
- (double)y { Stop(__func__); }
- (double)r { Stop(__func__); }
- (double)theta { Stop(__func__); }
- (double)length { Stop(__func__); }
- (double)squaredLength { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation VNVideoProcessor
- (nonnull instancetype)initWithURL:(nonnull NSURL *)videoURL { Stop(__func__); }
- (BOOL)addRequest:(nonnull VNRequest *)request processingOptions:(nonnull VNVideoProcessorRequestProcessingOptions *)processingOptions error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)addRequest:(nonnull VNRequest *)request withProcessingOptions:(nonnull NSDictionary<VNVideoProcessingOption,id> *)processingOptions error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)removeRequest:(nonnull VNRequest *)request error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)analyzeTimeRange:(CMTimeRange)timeRange error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)analyzeWithTimeRange:(CMTimeRange)timeRange error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation VNVideoProcessorCadence
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VNVideoProcessorFrameRateCadence
- (nonnull instancetype)initWithFrameRate:(NSInteger)frameRate { Stop(__func__); }
- (NSInteger)frameRate { Stop(__func__); }
@end

@implementation VNVideoProcessorRequestProcessingOptions
- (VNVideoProcessorCadence *)cadence { Stop(__func__); }
- (void)setCadence:(VNVideoProcessorCadence *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation VNVideoProcessorTimeIntervalCadence
- (nonnull instancetype)initWithTimeInterval:(CFTimeInterval)timeInterval { Stop(__func__); }
- (CFTimeInterval)timeInterval { Stop(__func__); }
@end
