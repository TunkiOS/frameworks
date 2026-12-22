// Placeholder bodies for what Cinematic declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Cinematic/Cinematic.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Cinematic: %s is not implemented\n", name);
    abort();
}


@implementation CNAssetInfo
+ (void)checkCinematicCapabilityForAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(CNCinematicCapability))completionHandler { Stop(__func__); }
+ (void)checkIfCinematic:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(BOOL))completionHandler { Stop(__func__); }
+ (void)loadFromAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(CNAssetInfo * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (AVAsset *)asset { Stop(__func__); }
- (NSArray<AVAssetTrack *> *)allCinematicTracks { Stop(__func__); }
- (AVAssetTrack *)cinematicVideoTrack { Stop(__func__); }
- (AVAssetTrack *)cinematicDisparityTrack { Stop(__func__); }
- (AVAssetTrack *)cinematicMetadataTrack { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (CGSize)naturalSize { Stop(__func__); }
- (CGSize)preferredSize { Stop(__func__); }
- (CGAffineTransform)preferredTransform { Stop(__func__); }
- (AVAssetTrack *)frameTimingTrack { Stop(__func__); }
- (NSArray<AVAssetTrack *> *)videoCompositionTracks { Stop(__func__); }
- (NSArray<NSNumber *> *)videoCompositionTrackIDs { Stop(__func__); }
- (NSArray<NSNumber *> *)sampleDataTrackIDs { Stop(__func__); }
+ (CNResourceStatus)resourceStatusForVersions:(nonnull NSSet<NSNumber *> *)resourceVersions { Stop(__func__); }
+ (nonnull NSProgress *)downloadResourcesForVersions:(nonnull NSSet<NSNumber *> *)resourceVersions timeout:(NSTimeInterval)downloadTimeout completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSProgress *)downloadResourcesWithTimeout:(NSTimeInterval)downloadTimeout completionHandler:(nonnull void (^)(CNAssetInfo * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSProgress *)preprocessAssetWithConfiguration:(nonnull CNAssetPreprocessConfiguration *)configuration completionHandler:(nonnull void (^)(CNAssetInfo * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (NSTimeInterval)defaultResourceDownloadTimeout { Stop(__func__); }
- (BOOL)isPreprocessed { Stop(__func__); }
- (CNCinematicCapability)cinematicCapability { Stop(__func__); }
- (CNResourceStatus)resourceStatus { Stop(__func__); }
@end

@implementation CNAssetPreprocessConfiguration
- (nonnull instancetype)initWithDestinationAssetURL:(nonnull NSURL *)destinationAssetURL { Stop(__func__); }
- (BOOL)referenceSourceAssetTracks { Stop(__func__); }
- (void)setReferenceSourceAssetTracks:(BOOL)value { Stop(__func__); }
- (NSURL *)destinationAssetURL { Stop(__func__); }
@end

@implementation CNAssetSpatialAudioInfo
+ (BOOL)isSupported { Stop(__func__); }
+ (void)checkIfContainsSpatialAudio:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(BOOL))completionHandler { Stop(__func__); }
+ (void)loadFromAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(CNAssetSpatialAudioInfo * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (AVAssetTrack *)defaultSpatialAudioTrack { Stop(__func__); }
- (float)defaultEffectIntensity { Stop(__func__); }
- (CNSpatialAudioRenderingStyle)defaultRenderingStyle { Stop(__func__); }
- (NSData *)spatialAudioMixMetadata { Stop(__func__); }
- (nonnull AVAudioMix *)audioMixWithEffectIntensity:(float)effectIntensity renderingStyle:(CNSpatialAudioRenderingStyle)renderingStyle { Stop(__func__); }
- (nonnull NSDictionary<NSString *,id> *)assetReaderOutputSettingsForContentType:(CNSpatialAudioContentType)contentType { Stop(__func__); }
- (nonnull NSDictionary<NSString *,id> *)assetWriterInputSettingsForContentType:(CNSpatialAudioContentType)contentType { Stop(__func__); }
@end

@implementation CNBoundsPrediction
- (CGRect)normalizedBounds { Stop(__func__); }
- (void)setNormalizedBounds:(CGRect)value { Stop(__func__); }
- (float)confidence { Stop(__func__); }
- (void)setConfidence:(float)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CNCompositionInfo
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofCinematicAssetInfo:(nonnull CNAssetInfo *)assetInfo atTime:(CMTime)startTime error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
@end

@implementation CNCustomDetectionTrack
- (nonnull instancetype)initWithDetections:(nonnull NSArray<CNDetection *> *)detections smooth:(BOOL)applySmoothing { Stop(__func__); }
- (NSArray<CNDetection *> *)allDetections { Stop(__func__); }
@end

@implementation CNDecision
- (nonnull instancetype)initWithTime:(CMTime)time detectionID:(CNDetectionID)detectionID strong:(BOOL)isStrong { Stop(__func__); }
- (nonnull instancetype)initWithTime:(CMTime)time detectionGroupID:(CNDetectionGroupID)detectionGroupID strong:(BOOL)isStrong { Stop(__func__); }
- (CMTime)time { Stop(__func__); }
- (CNDetectionID)detectionID { Stop(__func__); }
- (CNDetectionGroupID)detectionGroupID { Stop(__func__); }
- (BOOL)isUserDecision { Stop(__func__); }
- (BOOL)isGroupDecision { Stop(__func__); }
- (BOOL)isStrongDecision { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CNDetection
- (nonnull instancetype)initWithTime:(CMTime)time detectionType:(CNDetectionType)detectionType normalizedRect:(CGRect)normalizedRect focusDisparity:(float)focusDisparity { Stop(__func__); }
- (CMTime)time { Stop(__func__); }
- (CNDetectionType)detectionType { Stop(__func__); }
- (CGRect)normalizedRect { Stop(__func__); }
- (float)focusDisparity { Stop(__func__); }
- (CNDetectionID)detectionID { Stop(__func__); }
- (CNDetectionGroupID)detectionGroupID { Stop(__func__); }
+ (BOOL)isValidDetectionID:(CNDetectionID)detectionID { Stop(__func__); }
+ (BOOL)isValidDetectionGroupID:(CNDetectionGroupID)detectionGroupID { Stop(__func__); }
+ (nonnull NSString *)accessibilityLabelForDetectionType:(CNDetectionType)detectionType { Stop(__func__); }
+ (float)disparityInNormalizedRect:(CGRect)normalizedRect sourceDisparity:(nonnull CVPixelBufferRef)sourceDisparity detectionType:(CNDetectionType)detectionType priorDisparity:(float)priorDisparity { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CNDetectionTrack
- (CNDetectionType)detectionType { Stop(__func__); }
- (CNDetectionID)detectionID { Stop(__func__); }
- (CNDetectionGroupID)detectionGroupID { Stop(__func__); }
- (BOOL)isUserCreated { Stop(__func__); }
- (BOOL)isDiscrete { Stop(__func__); }
- (nullable CNDetection *)detectionAtOrBeforeTime:(CMTime)time { Stop(__func__); }
- (nullable CNDetection *)detectionNearestTime:(CMTime)time { Stop(__func__); }
- (nonnull NSArray<CNDetection *> *)detectionsInTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CNFixedDetectionTrack
- (nonnull instancetype)initWithFocusDisparity:(float)focusDisparity { Stop(__func__); }
- (nonnull instancetype)initWithOriginalDetection:(nonnull CNDetection *)originalDetection { Stop(__func__); }
- (float)focusDisparity { Stop(__func__); }
- (CNDetection *)originalDetection { Stop(__func__); }
@end

@implementation CNImageRenderingSession
- (CNImageRenderingSessionConfiguration *)configuration { Stop(__func__); }
- (nonnull instancetype)initWithConfiguration:(nonnull CNImageRenderingSessionConfiguration *)configuration { Stop(__func__); }
- (BOOL)encodeRenderToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceRGBA:(nonnull id<MTLTexture>)sourceRGBA sourceDisparity:(nonnull id<MTLTexture>)sourceDisparity destinationRGBA:(nonnull id<MTLTexture>)destinationRGBA fNumber:(float)fNumber focusDisparity:(float)focusDisparity { Stop(__func__); }
- (BOOL)encodeTileRenderToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTileRGBA:(nonnull id<MTLTexture>)sourceTileRGBA sourceDisparity:(nonnull id<MTLTexture>)sourceDisparity destinationTileRGBA:(nonnull id<MTLTexture>)destinationTileRGBA fNumber:(float)fNumber focusDisparity:(float)focusDisparity sourceRGBASize:(CGSize)sourceRGBASize tileOffset:(CGPoint)tileOffset tileExtendOffset:(CGPoint)tileExtendOffset { Stop(__func__); }
+ (CGRect)minimumTileExtendRectForTileRect:(CGRect)tileRect sourceRGBASize:(CGSize)sourceRGBASize { Stop(__func__); }
@end

@implementation CNImageRenderingSessionConfiguration
- (nonnull instancetype)initWithQuality:(CNRenderingQuality)quality { Stop(__func__); }
- (instancetype _Nullable)initWithQuality:(CNRenderingQuality)quality renderingVersion:(NSInteger)renderingVersion { Stop(__func__); }
- (CNRenderingQuality)quality { Stop(__func__); }
- (NSInteger)renderingVersion { Stop(__func__); }
+ (NSInteger)latestRenderingVersion { Stop(__func__); }
+ (BOOL)isRenderingVersionSupported:(NSInteger)renderingVersion { Stop(__func__); }
@end

@implementation CNObjectTracker
+ (BOOL)isSupported { Stop(__func__); }
- (nonnull instancetype)initWithCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue { Stop(__func__); }
- (nullable CNBoundsPrediction *)findObjectAtPoint:(CGPoint)point sourceImage:(nonnull CVPixelBufferRef)sourceImage { Stop(__func__); }
- (BOOL)startTrackingAt:(CMTime)time within:(CGRect)normalizedBounds sourceImage:(nonnull CVPixelBufferRef)sourceImage sourceDisparity:(nonnull CVPixelBufferRef)sourceDisparity { Stop(__func__); }
- (nullable CNBoundsPrediction *)continueTrackingAt:(CMTime)time sourceImage:(nonnull CVPixelBufferRef)sourceImage sourceDisparity:(nonnull CVPixelBufferRef)sourceDisparity { Stop(__func__); }
- (nonnull CNDetectionTrack *)finishDetectionTrack { Stop(__func__); }
- (void)resetDetectionTrack { Stop(__func__); }
@end

@implementation CNRenderingSession
- (nonnull instancetype)initWithCommandQueue:(nonnull id<MTLCommandQueue>)commandQueue sessionAttributes:(nonnull CNRenderingSessionAttributes *)sessionAttributes preferredTransform:(CGAffineTransform)preferredTransform quality:(CNRenderingQuality)quality { Stop(__func__); }
- (id<MTLCommandQueue>)commandQueue { Stop(__func__); }
- (CNRenderingSessionAttributes *)sessionAttributes { Stop(__func__); }
- (CGAffineTransform)preferredTransform { Stop(__func__); }
- (CNRenderingQuality)quality { Stop(__func__); }
- (BOOL)encodeRenderToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer frameAttributes:(nonnull CNRenderingSessionFrameAttributes *)frameAttributes sourceImage:(nonnull CVPixelBufferRef)sourceImage sourceDisparity:(CVPixelBufferRef _Nullable)sourceDisparity destinationImage:(nonnull CVPixelBufferRef)destinationImage { Stop(__func__); }
- (BOOL)encodeRenderToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer frameAttributes:(nonnull CNRenderingSessionFrameAttributes *)frameAttributes sourceImage:(nonnull CVPixelBufferRef)sourceImage sourceDisparity:(CVPixelBufferRef _Nullable)sourceDisparity destinationRGBA:(nonnull id<MTLTexture>)destinationRGBA { Stop(__func__); }
- (BOOL)encodeRenderToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer frameAttributes:(nonnull CNRenderingSessionFrameAttributes *)frameAttributes sourceImage:(nonnull CVPixelBufferRef)sourceImage sourceDisparity:(CVPixelBufferRef _Nullable)sourceDisparity destinationLuma:(nonnull id<MTLTexture>)destinationLuma destinationChroma:(nonnull id<MTLTexture>)destinationChroma { Stop(__func__); }
+ (NSArray<NSNumber *> *)sourcePixelFormatTypes { Stop(__func__); }
+ (NSArray<NSNumber *> *)destinationPixelFormatTypes { Stop(__func__); }
@end

@implementation CNRenderingSessionAttributes
+ (void)loadFromAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(CNRenderingSessionAttributes * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSInteger)renderingVersion { Stop(__func__); }
@end

@implementation CNRenderingSessionFrameAttributes
- (nullable instancetype)initWithSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer sessionAttributes:(nonnull CNRenderingSessionAttributes *)sessionAttributes { Stop(__func__); }
- (nullable instancetype)initWithTimedMetadataGroup:(nonnull AVTimedMetadataGroup *)metadataGroup sessionAttributes:(nonnull CNRenderingSessionAttributes *)sessionAttributes { Stop(__func__); }
- (float)focusDisparity { Stop(__func__); }
- (void)setFocusDisparity:(float)value { Stop(__func__); }
- (float)fNumber { Stop(__func__); }
- (void)setFNumber:(float)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CNScript
+ (void)loadFromAsset:(nonnull AVAsset *)asset changes:(nullable CNScriptChanges *)changes progress:(nullable NSProgress *)progress completionHandler:(nonnull void (^)(CNScript * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)reloadWithChanges:(nullable CNScriptChanges *)changes { Stop(__func__); }
- (nonnull CNScriptChanges *)changes { Stop(__func__); }
- (nonnull CNScriptChanges *)changesTrimmedByTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (nullable CNScriptFrame *)frameAtTime:(CMTime)time tolerance:(CMTime)tolerance { Stop(__func__); }
- (nonnull NSArray<CNScriptFrame *> *)framesInTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (nullable CNDecision *)decisionAtTime:(CMTime)time tolerance:(CMTime)tolerance { Stop(__func__); }
- (nonnull NSArray<CNDecision *> *)decisionsInTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (nullable CNDecision *)decisionAfterTime:(CMTime)time { Stop(__func__); }
- (nullable CNDecision *)decisionBeforeTime:(CMTime)time { Stop(__func__); }
- (nullable CNDecision *)primaryDecisionAtTime:(CMTime)time { Stop(__func__); }
- (nullable CNDecision *)secondaryDecisionAtTime:(CMTime)time { Stop(__func__); }
- (CMTimeRange)timeRangeOfTransitionAfterDecision:(nonnull CNDecision *)decision { Stop(__func__); }
- (CMTimeRange)timeRangeOfTransitionBeforeDecision:(nonnull CNDecision *)decision { Stop(__func__); }
- (nonnull NSArray<CNDecision *> *)userDecisionsInTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (nonnull NSArray<CNDecision *> *)baseDecisionsInTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (nullable CNDetectionTrack *)detectionTrackForID:(CNDetectionID)detectionID { Stop(__func__); }
- (nullable CNDetectionTrack *)detectionTrackForDecision:(nonnull CNDecision *)decision { Stop(__func__); }
- (float)fNumber { Stop(__func__); }
- (void)setFNumber:(float)value { Stop(__func__); }
- (BOOL)addUserDecision:(nonnull CNDecision *)decision { Stop(__func__); }
- (BOOL)removeUserDecision:(nonnull CNDecision *)decision { Stop(__func__); }
- (void)removeAllUserDecisions { Stop(__func__); }
- (CNDetectionID)addDetectionTrack:(nonnull CNDetectionTrack *)detectionTrack { Stop(__func__); }
- (BOOL)removeDetectionTrack:(nonnull CNDetectionTrack *)detectionTrack { Stop(__func__); }
- (NSArray<CNDetectionTrack *> *)addedDetectionTracks { Stop(__func__); }
@end

@implementation CNScriptChanges
- (nullable instancetype)initWithDataRepresentation:(nonnull NSData *)dataRepresentation { Stop(__func__); }
- (NSData *)dataRepresentation { Stop(__func__); }
- (float)fNumber { Stop(__func__); }
- (NSArray<CNDecision *> *)userDecisions { Stop(__func__); }
- (NSArray<CNDetectionTrack *> *)addedDetectionTracks { Stop(__func__); }
@end

@implementation CNScriptFrame
- (CMTime)time { Stop(__func__); }
- (float)focusDisparity { Stop(__func__); }
- (CNDetection *)focusDetection { Stop(__func__); }
- (NSArray<CNDetection *> *)allDetections { Stop(__func__); }
- (nullable CNDetection *)detectionForID:(CNDetectionID)detectionID { Stop(__func__); }
- (nullable CNDetection *)bestDetectionForGroupID:(CNDetectionGroupID)detectionGroupID { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMutableComposition (CinematicPlaceholders)
- (nonnull CNCompositionInfo *)addTracksForCinematicAssetInfo:(nonnull CNAssetInfo *)assetInfo preferredStartingTrackID:(CMPersistentTrackID)preferredStartingTrackID { Stop(__func__); }
@end
