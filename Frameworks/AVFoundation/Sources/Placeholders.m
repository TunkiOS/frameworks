// Placeholder bodies for what AVFoundation declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AVFoundation/AVFoundation.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFAudio\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");
__asm__(".linker_option \"-framework\", \"MediaToolbox\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");
__asm__(".linker_option \"-framework\", \"VideoToolbox\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AVFoundation: %s is not implemented\n", name);
    abort();
}

AVCaptionDimension AVCaptionDimensionMake(CGFloat value, AVCaptionUnitsType units) { Stop(__func__); }
AVCaptionPoint AVCaptionPointMake(AVCaptionDimension x, AVCaptionDimension y) { Stop(__func__); }
AVCaptionSize AVCaptionSizeMake(AVCaptionDimension width, AVCaptionDimension height) { Stop(__func__); }
NSString * _Nonnull AVCaptureReactionSystemImageNameForType(AVCaptureReactionType _Nonnull reactionType) { Stop(__func__); }
AVCaptureTimecode AVCaptureTimecodeAdvancedByFrames(AVCaptureTimecode timecode, int64_t framesToAdd) { Stop(__func__); }
CMSampleBufferRef _Nullable AVCaptureTimecodeCreateMetadataSampleBufferAssociatedWithPresentationTimeStamp(AVCaptureTimecode timecode, CMTime presentationTimeStamp) { Stop(__func__); }
CMSampleBufferRef _Nullable AVCaptureTimecodeCreateMetadataSampleBufferForDuration(AVCaptureTimecode timecode, CMTime duration) { Stop(__func__); }
BOOL AVSampleBufferAttachContentKey(CMSampleBufferRef _Nonnull sbuf, AVContentKey * _Nonnull contentKey, NSError * _Nullable * _Nullable outError) { Stop(__func__); }
OSStatus CMTagCollectionCreateWithVideoOutputPreset(CFAllocatorRef _Nullable allocator, CMTagCollectionVideoOutputPreset preset, CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) { Stop(__func__); }

@implementation AVAggregateAssetDownloadTask
- (AVURLAsset *)URLAsset { Stop(__func__); }
- (NSURLRequest *)originalRequest { Stop(__func__); }
- (NSURLRequest *)currentRequest { Stop(__func__); }
- (NSURLResponse *)response { Stop(__func__); }
@end

@implementation AVAssetDownloadConfiguration
+ (nonnull instancetype)downloadConfigurationWithAsset:(nonnull AVURLAsset *)asset title:(nonnull NSString *)title { Stop(__func__); }
- (NSData *)artworkData { Stop(__func__); }
- (void)setArtworkData:(NSData *)value { Stop(__func__); }
- (AVAssetDownloadContentConfiguration *)primaryContentConfiguration { Stop(__func__); }
- (NSArray<AVAssetDownloadContentConfiguration *> *)auxiliaryContentConfigurations { Stop(__func__); }
- (void)setAuxiliaryContentConfigurations:(NSArray<AVAssetDownloadContentConfiguration *> *)value { Stop(__func__); }
- (BOOL)optimizesAuxiliaryContentConfigurations { Stop(__func__); }
- (void)setOptimizesAuxiliaryContentConfigurations:(BOOL)value { Stop(__func__); }
- (BOOL)downloadsInterstitialAssets { Stop(__func__); }
- (void)setDownloadsInterstitialAssets:(BOOL)value { Stop(__func__); }
- (void)setInterstitialMediaSelectionCriteria:(nonnull NSArray<AVPlayerMediaSelectionCriteria *> *)criteria forMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
@end

@implementation AVAssetDownloadContentConfiguration
- (NSArray<AVAssetVariantQualifier *> *)variantQualifiers { Stop(__func__); }
- (void)setVariantQualifiers:(NSArray<AVAssetVariantQualifier *> *)value { Stop(__func__); }
- (NSArray<AVMediaSelection *> *)mediaSelections { Stop(__func__); }
- (void)setMediaSelections:(NSArray<AVMediaSelection *> *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVAssetDownloadStorageManagementPolicy
- (AVAssetDownloadedAssetEvictionPriority)priority { Stop(__func__); }
- (NSDate *)expirationDate { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVAssetDownloadStorageManager
+ (nonnull AVAssetDownloadStorageManager *)sharedDownloadStorageManager { Stop(__func__); }
- (void)setStorageManagementPolicy:(nonnull AVAssetDownloadStorageManagementPolicy *)storageManagementPolicy forURL:(nonnull NSURL *)downloadStorageURL { Stop(__func__); }
- (nullable AVAssetDownloadStorageManagementPolicy *)storageManagementPolicyForURL:(nonnull NSURL *)downloadStorageURL { Stop(__func__); }
@end

@implementation AVAssetDownloadTask
- (AVURLAsset *)URLAsset { Stop(__func__); }
- (NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (NSArray<NSValue *> *)loadedTimeRanges { Stop(__func__); }
- (NSURLRequest *)originalRequest { Stop(__func__); }
- (NSURLRequest *)currentRequest { Stop(__func__); }
- (NSURLResponse *)response { Stop(__func__); }
@end

@implementation AVAssetDownloadURLSession
+ (nonnull AVAssetDownloadURLSession *)sessionWithConfiguration:(nonnull NSURLSessionConfiguration *)configuration assetDownloadDelegate:(nullable id<AVAssetDownloadDelegate>)delegate delegateQueue:(nullable NSOperationQueue *)delegateQueue { Stop(__func__); }
- (nullable AVAssetDownloadTask *)assetDownloadTaskWithURLAsset:(nonnull AVURLAsset *)URLAsset assetTitle:(nonnull NSString *)title assetArtworkData:(nullable NSData *)artworkData options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (nullable AVAggregateAssetDownloadTask *)aggregateAssetDownloadTaskWithURLAsset:(nonnull AVURLAsset *)URLAsset mediaSelections:(nonnull NSArray<AVMediaSelection *> *)mediaSelections assetTitle:(nonnull NSString *)title assetArtworkData:(nullable NSData *)artworkData options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (nonnull AVAssetDownloadTask *)assetDownloadTaskWithConfiguration:(nonnull AVAssetDownloadConfiguration *)downloadConfiguration { Stop(__func__); }
@end

@implementation AVAssetExportSessionResumptionState
- (BOOL)isResumptionConfigured { Stop(__func__); }
- (BOOL)isResumingFromPreviousState { Stop(__func__); }
- (AVAssetExportSessionResumptionFailureReason)configurationFailureReason { Stop(__func__); }
@end

@implementation AVAssetPlaybackAssistant
+ (nonnull instancetype)assetPlaybackAssistantWithAsset:(nonnull AVAsset *)asset { Stop(__func__); }
- (void)loadPlaybackConfigurationOptionsWithCompletionHandler:(nonnull void (^)(NSArray<AVAssetPlaybackConfigurationOption> * _Nonnull))completionHandler { Stop(__func__); }
@end

@implementation AVAssetReaderOutputCaptionAdaptor
+ (nonnull instancetype)assetReaderOutputCaptionAdaptorWithAssetReaderTrackOutput:(nonnull AVAssetReaderTrackOutput *)trackOutput { Stop(__func__); }
- (nonnull instancetype)initWithAssetReaderTrackOutput:(nonnull AVAssetReaderTrackOutput *)trackOutput { Stop(__func__); }
- (AVAssetReaderTrackOutput *)assetReaderTrackOutput { Stop(__func__); }
- (nullable AVCaptionGroup *)nextCaptionGroup { Stop(__func__); }
- (nonnull NSArray<AVCaption *> *)captionsNotPresentInPreviousGroupsInCaptionGroup:(nonnull AVCaptionGroup *)captionGroup { Stop(__func__); }
- (id<AVAssetReaderCaptionValidationHandling>)validationDelegate { Stop(__func__); }
- (void)setValidationDelegate:(id<AVAssetReaderCaptionValidationHandling>)value { Stop(__func__); }
@end

@implementation AVAssetReaderOutputMetadataAdaptor
+ (nonnull instancetype)assetReaderOutputMetadataAdaptorWithAssetReaderTrackOutput:(nonnull AVAssetReaderTrackOutput *)trackOutput { Stop(__func__); }
- (nonnull instancetype)initWithAssetReaderTrackOutput:(nonnull AVAssetReaderTrackOutput *)trackOutput { Stop(__func__); }
- (AVAssetReaderTrackOutput *)assetReaderTrackOutput { Stop(__func__); }
- (nullable AVTimedMetadataGroup *)nextTimedMetadataGroup { Stop(__func__); }
@end

@implementation AVAssetReaderSampleReferenceOutput
+ (nonnull instancetype)assetReaderSampleReferenceOutputWithTrack:(nonnull AVAssetTrack *)track { Stop(__func__); }
- (nonnull instancetype)initWithTrack:(nonnull AVAssetTrack *)track { Stop(__func__); }
- (AVAssetTrack *)track { Stop(__func__); }
@end

@implementation AVAssetReaderVideoCompositionOutput
+ (nonnull instancetype)assetReaderVideoCompositionOutputWithVideoTracks:(nonnull NSArray<AVAssetTrack *> *)videoTracks videoSettings:(nullable NSDictionary<NSString *,id> *)videoSettings { Stop(__func__); }
- (nonnull instancetype)initWithVideoTracks:(nonnull NSArray<AVAssetTrack *> *)videoTracks videoSettings:(nullable NSDictionary<NSString *,id> *)videoSettings { Stop(__func__); }
- (NSArray<AVAssetTrack *> *)videoTracks { Stop(__func__); }
- (NSDictionary<NSString *,id> *)videoSettings { Stop(__func__); }
- (AVVideoComposition *)videoComposition { Stop(__func__); }
- (void)setVideoComposition:(AVVideoComposition *)value { Stop(__func__); }
- (id<AVVideoCompositing>)customVideoCompositor { Stop(__func__); }
@end

@implementation AVAssetResourceRenewalRequest
@end

@implementation AVAssetSegmentReport
- (AVAssetSegmentType)segmentType { Stop(__func__); }
- (NSArray<AVAssetSegmentTrackReport *> *)trackReports { Stop(__func__); }
@end

@implementation AVAssetSegmentReportSampleInformation
- (CMTime)presentationTimeStamp { Stop(__func__); }
- (NSInteger)offset { Stop(__func__); }
- (NSInteger)length { Stop(__func__); }
- (BOOL)isSyncSample { Stop(__func__); }
@end

@implementation AVAssetSegmentTrackReport
- (CMPersistentTrackID)trackID { Stop(__func__); }
- (AVMediaType)mediaType { Stop(__func__); }
- (CMTime)earliestPresentationTimeStamp { Stop(__func__); }
- (CMTime)duration { Stop(__func__); }
- (AVAssetSegmentReportSampleInformation *)firstVideoSampleInformation { Stop(__func__); }
@end

@implementation AVAssetTrackPlan
- (CMPersistentTrackID)assemblyTrackID { Stop(__func__); }
- (AVMediaType)mediaType { Stop(__func__); }
- (NSArray<AVPlannedSegmentConfiguration *> *)segmentConfigurations { Stop(__func__); }
- (nonnull instancetype)initWithMediaType:(nonnull AVMediaType)mediaType segmentConfigurations:(nonnull NSArray<AVPlannedSegmentConfiguration *> *)segmentConfigurations assemblyTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
@end

@implementation AVAssetVariant
- (double)peakBitRate { Stop(__func__); }
- (double)averageBitRate { Stop(__func__); }
- (AVAssetVariantVideoAttributes *)videoAttributes { Stop(__func__); }
- (AVAssetVariantAudioAttributes *)audioAttributes { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
@end

@implementation AVAssetVariantAudioAttributes
- (NSArray<NSNumber *> *)formatIDs { Stop(__func__); }
- (nullable AVAssetVariantAudioRenditionSpecificAttributes *)renditionSpecificAttributesForMediaOption:(nonnull AVMediaSelectionOption *)mediaSelectionOption { Stop(__func__); }
@end

@implementation AVAssetVariantAudioRenditionSpecificAttributes
- (NSInteger)channelCount { Stop(__func__); }
- (BOOL)isBinaural { Stop(__func__); }
- (BOOL)isImmersive { Stop(__func__); }
- (BOOL)isDownmix { Stop(__func__); }
@end

@implementation AVAssetVariantQualifier
+ (nonnull instancetype)assetVariantQualifierWithPredicate:(nonnull NSPredicate *)predicate { Stop(__func__); }
+ (nonnull instancetype)assetVariantQualifierWithVariant:(nonnull AVAssetVariant *)variant { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForChannelCount:(NSInteger)channelCount mediaSelectionOption:(nullable AVMediaSelectionOption *)mediaSelectionOption operatorType:(NSPredicateOperatorType)operatorType { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForBinauralAudio:(BOOL)isBinauralAudio mediaSelectionOption:(nullable AVMediaSelectionOption *)mediaSelectionOption { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForImmersiveAudio:(BOOL)isImmersiveAudio mediaSelectionOption:(nullable AVMediaSelectionOption *)mediaSelectionOption { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForDownmixAudio:(BOOL)isDownmixAudio mediaSelectionOption:(nullable AVMediaSelectionOption *)mediaSelectionOption { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForPresentationWidth:(CGFloat)width operatorType:(NSPredicateOperatorType)operatorType { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForPresentationHeight:(CGFloat)height operatorType:(NSPredicateOperatorType)operatorType { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForAudioSampleRate:(double)sampleRate mediaSelectionOption:(nullable AVMediaSelectionOption *)mediaSelectionOption operatorType:(NSPredicateOperatorType)operatorType { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForChannelCount:(NSInteger)channelCount operatorType:(NSPredicateOperatorType)operatorType { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForBinauralAudio:(BOOL)isBinauralAudio { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForImmersiveAudio:(BOOL)isImmersiveAudio { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForDownmixAudio:(BOOL)isDownmixAudio { Stop(__func__); }
+ (nonnull NSPredicate *)predicateForAudioSampleRate:(double)sampleRate operatorType:(NSPredicateOperatorType)operatorType { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVAssetVariantVideoAttributes
- (AVVideoRange)videoRange { Stop(__func__); }
- (NSArray<NSNumber *> *)codecTypes { Stop(__func__); }
- (CGSize)presentationSize { Stop(__func__); }
- (double)nominalFrameRate { Stop(__func__); }
- (NSArray<AVAssetVariantVideoLayoutAttributes *> *)videoLayoutAttributes { Stop(__func__); }
@end

@implementation AVAssetVariantVideoLayoutAttributes
- (CMStereoViewComponents)stereoViewComponents { Stop(__func__); }
- (CMProjectionType)projectionType { Stop(__func__); }
@end

@implementation AVAssetVideoTrackPlan
- (AVVideoCodecType)videoCodecType { Stop(__func__); }
- (nonnull instancetype)initWithVideoCodecType:(nonnull AVVideoCodecType)videoCodecType encoderSpecification:(nullable NSDictionary *)encoderSpecification mediaType:(nonnull AVMediaType)mediaType segmentConfigurations:(nonnull NSArray<AVPlannedSegmentConfiguration *> *)segmentConfigurations assemblyTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
@end

@implementation AVAssetWriterInputCaptionAdaptor
+ (nonnull instancetype)assetWriterInputCaptionAdaptorWithAssetWriterInput:(nonnull AVAssetWriterInput *)input { Stop(__func__); }
- (nonnull instancetype)initWithAssetWriterInput:(nonnull AVAssetWriterInput *)input { Stop(__func__); }
- (AVAssetWriterInput *)assetWriterInput { Stop(__func__); }
- (BOOL)appendCaption:(nonnull AVCaption *)caption { Stop(__func__); }
- (BOOL)appendCaptionGroup:(nonnull AVCaptionGroup *)captionGroup { Stop(__func__); }
@end

@implementation AVAssetWriterInputMetadataAdaptor
+ (nonnull instancetype)assetWriterInputMetadataAdaptorWithAssetWriterInput:(nonnull AVAssetWriterInput *)input { Stop(__func__); }
- (nonnull instancetype)initWithAssetWriterInput:(nonnull AVAssetWriterInput *)input { Stop(__func__); }
- (AVAssetWriterInput *)assetWriterInput { Stop(__func__); }
- (BOOL)appendTimedMetadataGroup:(nonnull AVTimedMetadataGroup *)timedMetadataGroup { Stop(__func__); }
@end

@implementation AVAssetWriterInputTaggedPixelBufferGroupAdaptor
+ (nonnull instancetype)assetWriterInputTaggedPixelBufferGroupAdaptorWithAssetWriterInput:(nonnull AVAssetWriterInput *)input sourcePixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)sourcePixelBufferAttributes { Stop(__func__); }
- (nonnull instancetype)initWithAssetWriterInput:(nonnull AVAssetWriterInput *)input sourcePixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)sourcePixelBufferAttributes { Stop(__func__); }
- (AVAssetWriterInput *)assetWriterInput { Stop(__func__); }
- (NSDictionary<NSString *,id> *)sourcePixelBufferAttributes { Stop(__func__); }
- (CVPixelBufferPoolRef)pixelBufferPool { Stop(__func__); }
- (BOOL)appendTaggedPixelBufferGroup:(nonnull CMTaggedBufferGroupRef)taggedPixelBufferGroup withPresentationTime:(CMTime)presentationTime { Stop(__func__); }
@end

@implementation AVAssetWritingPlanner
- (nonnull instancetype)initWithDirectoryForTemporaryFiles:(nonnull NSURL *)directoryForTemporaryFiles { Stop(__func__); }
- (AVAssetWritingPlannerProgress *)progress { Stop(__func__); }
+ (AVPlannedVideoSegmentBoundaryGuidelines)segmentBoundaryGuidelinesForVideoCodecType:(nonnull AVVideoCodecType)videoCodecType videoEncoderSpecification:(nonnull NSDictionary *)videoEncoderSpecification { Stop(__func__); }
+ (nonnull NSArray<AVPlannedVideoSegmentConfiguration *> *)segmentBoundaryRecommendationsForVideoAVAssetTrack:(nonnull AVAssetTrack *)videoAssetTrack minimumSegmentDuration:(CMTime)minimumSegmentDuration minimumSegmentFrameCount:(NSInteger)minimumSegmentFrameCount { Stop(__func__); }
- (void)planTrack:(nonnull AVAssetTrackPlan *)trackPlan withSegmentsGeneratedBy:(nonnull void (^)(AVPlannedSegmentWritingRequest * _Nonnull))writingSegmentCallbackBlock { Stop(__func__); }
- (void)executePlanWithCompletionHandler:(nonnull void (^)(AVComposition * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)executePlanOnQueue:(nonnull dispatch_queue_t)executionQueue withCompletionHandler:(nonnull void (^)(AVComposition * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation AVAssetWritingPlannerProgress
- (float)progressForTrack:(CMPersistentTrackID)assemblyTrackID { Stop(__func__); }
- (float)overallProgress { Stop(__func__); }
@end

@implementation AVAsynchronousCIImageFilteringRequest
- (CGSize)renderSize { Stop(__func__); }
- (CMTime)compositionTime { Stop(__func__); }
- (CIImage *)sourceImage { Stop(__func__); }
- (void)finishWithImage:(nonnull CIImage *)filteredImage context:(nullable CIContext *)context { Stop(__func__); }
- (void)finishWithError:(nonnull NSError *)error { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVAsynchronousVideoCompositionRequest
- (AVVideoCompositionRenderContext *)renderContext { Stop(__func__); }
- (CMTime)compositionTime { Stop(__func__); }
- (NSArray<NSNumber *> *)sourceTrackIDs { Stop(__func__); }
- (NSArray<NSNumber *> *)sourceSampleDataTrackIDs { Stop(__func__); }
- (id<AVVideoCompositionInstruction>)videoCompositionInstruction { Stop(__func__); }
- (nullable CVPixelBufferRef)sourceFrameByTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
- (nullable CMSampleBufferRef)sourceSampleBufferByTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
- (nullable AVTimedMetadataGroup *)sourceTimedMetadataByTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
- (void)finishWithComposedVideoFrame:(nonnull CVPixelBufferRef)composedVideoFrame { Stop(__func__); }
- (void)finishWithError:(nonnull NSError *)error { Stop(__func__); }
- (void)finishCancelledRequest { Stop(__func__); }
- (nullable CMTaggedBufferGroupRef)sourceTaggedBufferGroupByTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
- (void)finishWithComposedTaggedBufferGroup:(nonnull CMTaggedBufferGroupRef)taggedBufferGroup { Stop(__func__); }
- (void)attachSpatialVideoConfiguration:(nullable AVSpatialVideoConfiguration *)spatialVideoConfiguration toPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVCameraCalibrationData
- (matrix_float3x3)intrinsicMatrix { Stop(__func__); }
- (CGSize)intrinsicMatrixReferenceDimensions { Stop(__func__); }
- (matrix_float4x3)extrinsicMatrix { Stop(__func__); }
- (float)pixelSize { Stop(__func__); }
- (NSData *)lensDistortionLookupTable { Stop(__func__); }
- (NSData *)inverseLensDistortionLookupTable { Stop(__func__); }
- (CGPoint)lensDistortionCenter { Stop(__func__); }
@end

@implementation AVCaption
- (nonnull instancetype)initWithText:(nonnull NSString *)text timeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (NSString *)text { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (nullable CGColorRef)textColorAtIndex:(NSInteger)index range:(nullable NSRange *)outRange { Stop(__func__); }
- (nullable CGColorRef)backgroundColorAtIndex:(NSInteger)index range:(nullable NSRange *)outRange { Stop(__func__); }
- (AVCaptionFontWeight)fontWeightAtIndex:(NSInteger)index range:(nullable NSRange *)outRange { Stop(__func__); }
- (AVCaptionFontStyle)fontStyleAtIndex:(NSInteger)index range:(nullable NSRange *)outRange { Stop(__func__); }
- (AVCaptionDecoration)decorationAtIndex:(NSInteger)index range:(nullable NSRange *)outRange { Stop(__func__); }
- (AVCaptionTextCombine)textCombineAtIndex:(NSInteger)index range:(nullable NSRange *)outRange { Stop(__func__); }
- (nullable AVCaptionRuby *)rubyAtIndex:(NSInteger)index range:(nullable NSRange *)outRange { Stop(__func__); }
- (AVCaptionRegion *)region { Stop(__func__); }
- (AVCaptionTextAlignment)textAlignment { Stop(__func__); }
- (AVCaptionAnimation)animation { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AVCaptionConversionAdjustment
- (AVCaptionConversionAdjustmentType)adjustmentType { Stop(__func__); }
@end

@implementation AVCaptionConversionTimeRangeAdjustment
- (CMTime)startTimeOffset { Stop(__func__); }
- (CMTime)durationOffset { Stop(__func__); }
@end

@implementation AVCaptionConversionValidator
+ (nonnull instancetype)captionConversionValidatorWithCaptions:(nonnull NSArray<AVCaption *> *)captions timeRange:(CMTimeRange)timeRange conversionSettings:(nonnull NSDictionary<AVCaptionSettingsKey,id> *)conversionSettings { Stop(__func__); }
- (nonnull instancetype)initWithCaptions:(nonnull NSArray<AVCaption *> *)captions timeRange:(CMTimeRange)timeRange conversionSettings:(nonnull NSDictionary<AVCaptionSettingsKey,id> *)conversionSettings { Stop(__func__); }
- (AVCaptionConversionValidatorStatus)status { Stop(__func__); }
- (NSArray<AVCaption *> *)captions { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (void)validateCaptionConversionWithWarningHandler:(nonnull void (^)(AVCaptionConversionWarning * _Nullable))handler { Stop(__func__); }
- (void)stopValidating { Stop(__func__); }
- (NSArray<AVCaptionConversionWarning *> *)warnings { Stop(__func__); }
@end

@implementation AVCaptionConversionWarning
- (AVCaptionConversionWarningType)warningType { Stop(__func__); }
- (NSRange)rangeOfCaptions { Stop(__func__); }
- (AVCaptionConversionAdjustment *)adjustment { Stop(__func__); }
@end

@implementation AVCaptionFormatConformer
+ (nonnull instancetype)captionFormatConformerWithConversionSettings:(nonnull NSDictionary<AVCaptionSettingsKey,id> *)conversionSettings { Stop(__func__); }
- (nonnull instancetype)initWithConversionSettings:(nonnull NSDictionary<AVCaptionSettingsKey,id> *)conversionSettings { Stop(__func__); }
- (BOOL)conformsCaptionsToTimeRange { Stop(__func__); }
- (void)setConformsCaptionsToTimeRange:(BOOL)value { Stop(__func__); }
- (nullable AVCaption *)conformedCaptionForCaption:(nonnull AVCaption *)caption error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
@end

@implementation AVCaptionGroup
- (nonnull instancetype)initWithCaptions:(nonnull NSArray<AVCaption *> *)captions timeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (nonnull instancetype)initWithTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (NSArray<AVCaption *> *)captions { Stop(__func__); }
@end

@implementation AVCaptionGrouper
- (void)addCaption:(nonnull AVCaption *)input { Stop(__func__); }
- (nonnull NSArray<AVCaptionGroup *> *)flushAddedCaptionsIntoGroupsUpToTime:(CMTime)upToTime { Stop(__func__); }
@end

@implementation AVCaptionRegion
+ (AVCaptionRegion *)appleITTTopRegion { Stop(__func__); }
+ (AVCaptionRegion *)appleITTBottomRegion { Stop(__func__); }
+ (AVCaptionRegion *)appleITTLeftRegion { Stop(__func__); }
+ (AVCaptionRegion *)appleITTRightRegion { Stop(__func__); }
+ (AVCaptionRegion *)subRipTextBottomRegion { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (AVCaptionPoint)origin { Stop(__func__); }
- (AVCaptionSize)size { Stop(__func__); }
- (AVCaptionRegionScroll)scroll { Stop(__func__); }
- (AVCaptionRegionDisplayAlignment)displayAlignment { Stop(__func__); }
- (AVCaptionRegionWritingMode)writingMode { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)encoder { Stop(__func__); }
- (BOOL)isEqual:(nonnull id)object { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AVCaptionRenderer
- (nonnull instancetype)init { Stop(__func__); }
- (NSArray<AVCaption *> *)captions { Stop(__func__); }
- (void)setCaptions:(NSArray<AVCaption *> *)value { Stop(__func__); }
- (CGRect)bounds { Stop(__func__); }
- (void)setBounds:(CGRect)value { Stop(__func__); }
- (nonnull NSArray<AVCaptionRendererScene *> *)captionSceneChangesInRange:(CMTimeRange)consideredTimeRange { Stop(__func__); }
- (void)renderInContext:(nonnull CGContextRef)ctx forTime:(CMTime)time { Stop(__func__); }
+ (nonnull NSAttributedString *)captionPreviewForProfileID:(nonnull NSString *)profileID extendedLanguageTag:(nullable NSString *)extendedLanguageTag renderSize:(CGSize)renderSize { Stop(__func__); }
@end

@implementation AVCaptionRendererScene
- (CMTimeRange)timeRange { Stop(__func__); }
- (BOOL)hasActiveCaptions { Stop(__func__); }
- (BOOL)needsPeriodicRefresh { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVCaptionRuby
- (nonnull instancetype)initWithText:(nonnull NSString *)text { Stop(__func__); }
- (nonnull instancetype)initWithText:(nonnull NSString *)text position:(AVCaptionRubyPosition)position alignment:(AVCaptionRubyAlignment)alignment { Stop(__func__); }
- (NSString *)text { Stop(__func__); }
- (AVCaptionRubyPosition)position { Stop(__func__); }
- (AVCaptionRubyAlignment)alignment { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AVCaptureAncillaryDataEncoder
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (NSDictionary<AVCaptureAncillaryDataUserKey,id> *)currentUserDefinedAncillaryData { Stop(__func__); }
- (int16_t)userDefinedAncillaryDataSizeRemaining { Stop(__func__); }
- (void)setUserInstanceUID:(nonnull NSUUID *)uuid forUserUDAMVersion:(nonnull NSNumber *)version { Stop(__func__); }
- (BOOL)setRDD18AncillaryData:(nonnull NSData *)data forTag:(uint16_t)tag error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)setRDD18AncillaryDataString:(nonnull NSString *)string forTag:(uint16_t)tag error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)removeRDD18AncillaryDataForTag:(uint16_t)tag { Stop(__func__); }
@end

@implementation AVCaptureAudioChannel
- (float)averagePowerLevel { Stop(__func__); }
- (float)peakHoldLevel { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
@end

@implementation AVCaptureBroadcastVideoOutput
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (id<AVCaptureBroadcastVideoOutputDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)delegateCallbackQueue { Stop(__func__); }
- (void)setDelegate:(nullable id<AVCaptureBroadcastVideoOutputDelegate>)delegate queue:(nullable dispatch_queue_t)delegateCallbackQueue { Stop(__func__); }
- (NSDictionary<NSString *,id> *)videoSettings { Stop(__func__); }
- (NSInteger)maxBufferedFrameCount { Stop(__func__); }
- (void)setMaxBufferedFrameCount:(NSInteger)value { Stop(__func__); }
+ (NSInteger)maxSupportedBufferedFrameCount { Stop(__func__); }
- (void)resetFrameBuffer { Stop(__func__); }
- (AVCaptureAncillaryDataEncoder *)ancillaryDataEncoder { Stop(__func__); }
- (AVCaptureBroadcastVideoOutputDroppedFrameReplacementPolicy)droppedFrameReplacementPolicy { Stop(__func__); }
- (void)setDroppedFrameReplacementPolicy:(AVCaptureBroadcastVideoOutputDroppedFrameReplacementPolicy)value { Stop(__func__); }
@end

@implementation AVCaptureControl
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
@end

@implementation AVCaptureDeskViewApplication
- (void)presentWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)presentWithLaunchConfiguration:(nonnull AVCaptureDeskViewApplicationLaunchConfiguration *)launchConfiguration completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation AVCaptureDeskViewApplicationLaunchConfiguration
- (CGRect)mainWindowFrame { Stop(__func__); }
- (void)setMainWindowFrame:(CGRect)value { Stop(__func__); }
- (BOOL)requiresSetUpModeCompletion { Stop(__func__); }
- (void)setRequiresSetUpModeCompletion:(BOOL)value { Stop(__func__); }
@end

@implementation AVCaptureDeviceFormat
- (AVMediaType)mediaType { Stop(__func__); }
- (CMFormatDescriptionRef)formatDescription { Stop(__func__); }
- (NSArray<AVFrameRateRange *> *)videoSupportedFrameRateRanges { Stop(__func__); }
- (AVZoomRange *)systemRecommendedVideoZoomRange { Stop(__func__); }
- (AVExposureBiasRange *)systemRecommendedExposureBiasRange { Stop(__func__); }
- (BOOL)isHighPhotoQualitySupported { Stop(__func__); }
- (AVCaptureAutoFocusSystem)autoFocusSystem { Stop(__func__); }
- (NSArray<NSNumber *> *)supportedColorSpaces { Stop(__func__); }
- (NSArray<AVZoomRange *> *)supportedVideoZoomRangesForDepthDataDelivery { Stop(__func__); }
- (BOOL)zoomFactorsOutsideOfVideoZoomRangesForDepthDeliverySupported { Stop(__func__); }
- (NSArray<NSValue *> *)supportedMaxPhotoDimensions { Stop(__func__); }
- (NSArray<NSNumber *> *)secondaryNativeResolutionZoomFactors { Stop(__func__); }
- (BOOL)isAutoVideoFrameRateSupported { Stop(__func__); }
- (BOOL)isSpatialVideoCaptureSupported { Stop(__func__); }
- (BOOL)isCenterStageSupported { Stop(__func__); }
- (CGFloat)videoMinZoomFactorForCenterStage { Stop(__func__); }
- (CGFloat)videoMaxZoomFactorForCenterStage { Stop(__func__); }
- (AVFrameRateRange *)videoFrameRateRangeForCenterStage { Stop(__func__); }
- (BOOL)isPortraitEffectSupported { Stop(__func__); }
- (AVFrameRateRange *)videoFrameRateRangeForPortraitEffect { Stop(__func__); }
- (BOOL)isStudioLightSupported { Stop(__func__); }
- (AVFrameRateRange *)videoFrameRateRangeForStudioLight { Stop(__func__); }
- (BOOL)reactionEffectsSupported { Stop(__func__); }
- (AVFrameRateRange *)videoFrameRateRangeForReactionEffectsInProgress { Stop(__func__); }
- (BOOL)isBackgroundReplacementSupported { Stop(__func__); }
- (AVFrameRateRange *)videoFrameRateRangeForBackgroundReplacement { Stop(__func__); }
- (BOOL)isEdgeLightSupported { Stop(__func__); }
- (BOOL)isCinematicVideoCaptureSupported { Stop(__func__); }
- (float)defaultSimulatedAperture { Stop(__func__); }
- (float)minSimulatedAperture { Stop(__func__); }
- (float)maxSimulatedAperture { Stop(__func__); }
- (CGFloat)videoMinZoomFactorForCinematicVideo { Stop(__func__); }
- (CGFloat)videoMaxZoomFactorForCinematicVideo { Stop(__func__); }
- (AVFrameRateRange *)videoFrameRateRangeForCinematicVideo { Stop(__func__); }
- (BOOL)isCinematicVideoMetadataCaptureSupported { Stop(__func__); }
- (BOOL)isCameraLensSmudgeDetectionSupported { Stop(__func__); }
- (BOOL)isContinuousAutoFocusTrackingSupported { Stop(__func__); }
- (BOOL)isLowLightVideoNoiseReductionSupported { Stop(__func__); }
@end

@implementation AVCaptureDeviceInputSource
- (NSString *)inputSourceID { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
@end

@implementation AVCaptureDeviceRotationCoordinator
- (nonnull instancetype)initWithDevice:(nonnull AVCaptureDevice *)device previewLayer:(nullable CALayer *)previewLayer { Stop(__func__); }
- (AVCaptureDevice *)device { Stop(__func__); }
- (CALayer *)previewLayer { Stop(__func__); }
- (CGFloat)videoRotationAngleForHorizonLevelPreview { Stop(__func__); }
- (CGFloat)videoRotationAngleForHorizonLevelCapture { Stop(__func__); }
@end

@implementation AVCaptureExternalDisplayConfiguration
- (BOOL)shouldMatchFrameRate { Stop(__func__); }
- (void)setShouldMatchFrameRate:(BOOL)value { Stop(__func__); }
- (BOOL)bypassColorSpaceConversion { Stop(__func__); }
- (void)setBypassColorSpaceConversion:(BOOL)value { Stop(__func__); }
- (CMVideoDimensions)preferredResolution { Stop(__func__); }
- (void)setPreferredResolution:(CMVideoDimensions)value { Stop(__func__); }
@end

@implementation AVCaptureExternalDisplayConfigurator
- (nonnull instancetype)initWithDevice:(nonnull AVCaptureDevice *)device previewLayer:(nonnull CALayer *)previewLayer configuration:(nonnull AVCaptureExternalDisplayConfiguration *)configuration { Stop(__func__); }
- (AVCaptureDevice *)device { Stop(__func__); }
- (CALayer *)previewLayer { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (double)activeExternalDisplayFrameRate { Stop(__func__); }
+ (BOOL)isMatchingFrameRateSupported { Stop(__func__); }
+ (BOOL)isBypassingColorSpaceConversionSupported { Stop(__func__); }
+ (BOOL)isPreferredResolutionSupported { Stop(__func__); }
@end

@implementation AVCaptureIndexPicker
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName numberOfIndexes:(NSInteger)numberOfIndexes { Stop(__func__); }
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName numberOfIndexes:(NSInteger)numberOfIndexes localizedTitleTransform:(nonnull NSString * _Nonnull (^)(NSInteger))localizedTitleTransform { Stop(__func__); }
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName localizedIndexTitles:(nonnull NSArray<NSString *> *)localizedIndexTitles { Stop(__func__); }
- (NSInteger)selectedIndex { Stop(__func__); }
- (void)setSelectedIndex:(NSInteger)value { Stop(__func__); }
- (NSString *)localizedTitle { Stop(__func__); }
- (NSString *)symbolName { Stop(__func__); }
- (NSInteger)numberOfIndexes { Stop(__func__); }
- (NSArray<NSString *> *)localizedIndexTitles { Stop(__func__); }
- (NSString *)accessibilityIdentifier { Stop(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { Stop(__func__); }
- (void)setActionQueue:(nonnull dispatch_queue_t)actionQueue action:(nonnull void (^)(NSInteger))action { Stop(__func__); }
@end

@implementation AVCaptureInputPort
- (AVCaptureInput *)input { Stop(__func__); }
- (AVMediaType)mediaType { Stop(__func__); }
- (CMFormatDescriptionRef)formatDescription { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (CMClockRef)clock { Stop(__func__); }
@end

@implementation AVCapturePhoto
- (CMTime)timestamp { Stop(__func__); }
- (CVPixelBufferRef)pixelBuffer { Stop(__func__); }
- (AVCaptureResolvedPhotoSettings *)resolvedSettings { Stop(__func__); }
- (NSInteger)photoCount { Stop(__func__); }
- (CVPixelBufferRef)constantColorConfidenceMap { Stop(__func__); }
- (float)constantColorCenterWeightedMeanConfidenceLevel { Stop(__func__); }
- (BOOL)isConstantColorFallbackPhoto { Stop(__func__); }
- (nullable NSData *)fileDataRepresentation { Stop(__func__); }
- (nullable CGImageRef)CGImageRepresentation { Stop(__func__); }
@end

@implementation AVCapturePhotoOutputReadinessCoordinator
- (nonnull instancetype)initWithPhotoOutput:(nonnull AVCapturePhotoOutput *)photoOutput { Stop(__func__); }
- (id<AVCapturePhotoOutputReadinessCoordinatorDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVCapturePhotoOutputReadinessCoordinatorDelegate>)value { Stop(__func__); }
- (AVCapturePhotoOutputCaptureReadiness)captureReadiness { Stop(__func__); }
- (void)startTrackingCaptureRequestUsingPhotoSettings:(nonnull AVCapturePhotoSettings *)settings { Stop(__func__); }
- (void)stopTrackingCaptureRequestUsingPhotoSettingsUniqueID:(int64_t)settingsUniqueID { Stop(__func__); }
@end

@implementation AVCaptureReactionEffectState
- (AVCaptureReactionType)reactionType { Stop(__func__); }
- (CMTime)startTime { Stop(__func__); }
- (CMTime)endTime { Stop(__func__); }
@end

@implementation AVCaptureResolvedPhotoSettings
- (int64_t)uniqueID { Stop(__func__); }
- (CMVideoDimensions)photoDimensions { Stop(__func__); }
- (NSUInteger)expectedPhotoCount { Stop(__func__); }
- (BOOL)isFastCapturePrioritizationEnabled { Stop(__func__); }
@end

@implementation AVCaptureSlider
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName minValue:(float)minValue maxValue:(float)maxValue { Stop(__func__); }
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName minValue:(float)minValue maxValue:(float)maxValue step:(float)step { Stop(__func__); }
- (nonnull instancetype)initWithLocalizedTitle:(nonnull NSString *)localizedTitle symbolName:(nonnull NSString *)symbolName values:(nonnull NSArray<NSNumber *> *)values { Stop(__func__); }
- (float)value { Stop(__func__); }
- (void)setValue:(float)value { Stop(__func__); }
- (NSString *)localizedValueFormat { Stop(__func__); }
- (void)setLocalizedValueFormat:(NSString *)value { Stop(__func__); }
- (NSArray<NSNumber *> *)prominentValues { Stop(__func__); }
- (void)setProminentValues:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (NSString *)localizedTitle { Stop(__func__); }
- (NSString *)symbolName { Stop(__func__); }
- (NSString *)accessibilityIdentifier { Stop(__func__); }
- (void)setAccessibilityIdentifier:(NSString *)value { Stop(__func__); }
- (void)setActionQueue:(nonnull dispatch_queue_t)actionQueue action:(nonnull void (^)(float))action { Stop(__func__); }
@end

@implementation AVCaptureSystemExposureBiasSlider
- (nonnull instancetype)initWithDevice:(nonnull AVCaptureDevice *)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull AVCaptureDevice *)device action:(nonnull void (^)(float))action { Stop(__func__); }
@end

@implementation AVCaptureSystemZoomSlider
- (nonnull instancetype)initWithDevice:(nonnull AVCaptureDevice *)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull AVCaptureDevice *)device action:(nonnull void (^)(CGFloat))action { Stop(__func__); }
@end

@implementation AVCaptureTimecodeGenerator
- (NSArray<AVCaptureTimecodeSource *> *)availableSources { Stop(__func__); }
- (AVCaptureTimecodeSource *)currentSource { Stop(__func__); }
- (id<AVCaptureTimecodeGeneratorDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)delegateCallbackQueue { Stop(__func__); }
- (void)setDelegate:(nullable id<AVCaptureTimecodeGeneratorDelegate>)delegate queue:(nullable dispatch_queue_t)callbackQueue { Stop(__func__); }
- (NSTimeInterval)synchronizationTimeout { Stop(__func__); }
- (void)setSynchronizationTimeout:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)timecodeAlignmentOffset { Stop(__func__); }
- (void)setTimecodeAlignmentOffset:(NSTimeInterval)value { Stop(__func__); }
- (CMTime)timecodeFrameDuration { Stop(__func__); }
- (void)setTimecodeFrameDuration:(CMTime)value { Stop(__func__); }
- (void)startSynchronizationWithTimecodeSource:(nonnull AVCaptureTimecodeSource *)source { Stop(__func__); }
- (AVCaptureTimecode)generateInitialTimecode { Stop(__func__); }
+ (AVCaptureTimecodeSource *)frameCountSource { Stop(__func__); }
+ (AVCaptureTimecodeSource *)realTimeClockSource { Stop(__func__); }
@end

@implementation AVCaptureTimecodeSource
- (NSString *)displayName { Stop(__func__); }
- (AVCaptureTimecodeSourceType)type { Stop(__func__); }
- (NSUUID *)uuid { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVContentKey
- (AVContentKeySpecifier *)contentKeySpecifier { Stop(__func__); }
- (AVExternalContentProtectionStatus)externalContentProtectionStatus { Stop(__func__); }
- (void)revoke { Stop(__func__); }
@end

@implementation AVContentKeyRequest
- (AVContentKeyRequestStatus)status { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (id)identifier { Stop(__func__); }
- (NSData *)initializationData { Stop(__func__); }
- (NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (BOOL)canProvidePersistableContentKey { Stop(__func__); }
- (AVContentKeySpecifier *)contentKeySpecifier { Stop(__func__); }
- (AVContentKey *)contentKey { Stop(__func__); }
- (id<AVContentKeyRecipient>)originatingRecipient { Stop(__func__); }
- (void)makeStreamingContentKeyRequestDataForApp:(nonnull NSData *)appIdentifier contentIdentifier:(nullable NSData *)contentIdentifier options:(nullable NSDictionary<NSString *,id> *)options completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (void)processContentKeyResponse:(nonnull AVContentKeyResponse *)keyResponse { Stop(__func__); }
- (void)processContentKeyResponseError:(nonnull NSError *)error { Stop(__func__); }
- (BOOL)respondByRequestingPersistableContentKeyRequestAndReturnError:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)renewsExpiringResponseData { Stop(__func__); }
@end

@implementation AVContentKeyResponse
+ (nonnull instancetype)contentKeyResponseWithFairPlayStreamingKeyResponseData:(nonnull NSData *)keyResponseData { Stop(__func__); }
+ (nonnull instancetype)contentKeyResponseWithClearKeyData:(nonnull NSData *)keyData initializationVector:(nullable NSData *)initializationVector { Stop(__func__); }
+ (nonnull instancetype)contentKeyResponseWithAuthorizationTokenData:(nonnull NSData *)authorizationTokenData { Stop(__func__); }
@end

@implementation AVContentKeySession
+ (nonnull instancetype)contentKeySessionWithKeySystem:(nonnull AVContentKeySystem)keySystem { Stop(__func__); }
+ (nonnull instancetype)contentKeySessionWithKeySystem:(nonnull AVContentKeySystem)keySystem storageDirectoryAtURL:(nonnull NSURL *)storageURL { Stop(__func__); }
- (void)setDelegate:(nullable id<AVContentKeySessionDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue { Stop(__func__); }
- (id<AVContentKeySessionDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)delegateQueue { Stop(__func__); }
- (NSURL *)storageURL { Stop(__func__); }
- (AVContentKeySystem)keySystem { Stop(__func__); }
- (void)expire { Stop(__func__); }
- (NSData *)contentProtectionSessionIdentifier { Stop(__func__); }
- (void)processContentKeyRequestWithIdentifier:(nullable id)identifier initializationData:(nullable NSData *)initializationData options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (void)renewExpiringResponseDataForContentKeyRequest:(nonnull AVContentKeyRequest *)contentKeyRequest { Stop(__func__); }
- (void)makeSecureTokenForExpirationDateOfPersistableContentKey:(nonnull NSData *)persistableContentKeyData completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (void)invalidatePersistableContentKey:(nonnull NSData *)persistableContentKeyData options:(nullable NSDictionary<AVContentKeySessionServerPlaybackContextOption,id> *)options completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (void)invalidateAllPersistableContentKeysForApp:(nonnull NSData *)appIdentifier options:(nullable NSDictionary<AVContentKeySessionServerPlaybackContextOption,id> *)options completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (void)addContentKeyRecipient:(nonnull id<AVContentKeyRecipient>)recipient { Stop(__func__); }
- (void)removeContentKeyRecipient:(nonnull id<AVContentKeyRecipient>)recipient { Stop(__func__); }
- (NSArray<id<AVContentKeyRecipient>> *)contentKeyRecipients { Stop(__func__); }
+ (nonnull NSArray<NSData *> *)pendingExpiredSessionReportsWithAppIdentifier:(nonnull NSData *)appIdentifier storageDirectoryAtURL:(nonnull NSURL *)storageURL { Stop(__func__); }
+ (void)removePendingExpiredSessionReports:(nonnull NSArray<NSData *> *)expiredSessionReports withAppIdentifier:(nonnull NSData *)appIdentifier storageDirectoryAtURL:(nonnull NSURL *)storageURL { Stop(__func__); }
@end

@implementation AVContentKeySpecifier
+ (nonnull instancetype)contentKeySpecifierForKeySystem:(nonnull AVContentKeySystem)keySystem identifier:(nonnull id)contentKeyIdentifier options:(nonnull NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (nonnull instancetype)initForKeySystem:(nonnull AVContentKeySystem)keySystem identifier:(nonnull id)contentKeyIdentifier options:(nonnull NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (AVContentKeySystem)keySystem { Stop(__func__); }
- (id)identifier { Stop(__func__); }
- (NSDictionary<NSString *,id> *)options { Stop(__func__); }
@end

@implementation AVCoordinatedPlaybackParticipant
- (NSArray<AVCoordinatedPlaybackSuspensionReason> *)suspensionReasons { Stop(__func__); }
- (BOOL)isReadyToPlay { Stop(__func__); }
- (NSUUID *)identifier { Stop(__func__); }
@end

@implementation AVCoordinatedPlaybackSuspension
- (AVCoordinatedPlaybackSuspensionReason)reason { Stop(__func__); }
- (NSDate *)beginDate { Stop(__func__); }
- (void)end { Stop(__func__); }
- (void)endProposingNewTime:(CMTime)time { Stop(__func__); }
@end

@implementation AVCustomMediaSelectionScheme
- (BOOL)shouldOfferLanguageSelection { Stop(__func__); }
- (NSArray<NSString *> *)availableLanguages { Stop(__func__); }
- (NSArray<AVMediaPresentationSelector *> *)selectors { Stop(__func__); }
- (nonnull NSArray<AVMediaPresentationSetting *> *)mediaPresentationSettingsForSelector:(nonnull AVMediaPresentationSelector *)selector complementaryToLanguage:(nullable NSString *)language settings:(nonnull NSArray<AVMediaPresentationSetting *> *)settings { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVDelegatingPlaybackCoordinator
- (nonnull instancetype)initWithPlaybackControlDelegate:(nonnull id<AVPlaybackCoordinatorPlaybackControlDelegate>)playbackControlDelegate { Stop(__func__); }
- (id<AVPlaybackCoordinatorPlaybackControlDelegate>)playbackControlDelegate { Stop(__func__); }
- (void)coordinateRateChangeToRate:(float)rate options:(AVDelegatingPlaybackCoordinatorRateChangeOptions)options { Stop(__func__); }
- (void)coordinateSeekToTime:(CMTime)time options:(AVDelegatingPlaybackCoordinatorSeekOptions)options { Stop(__func__); }
- (void)transitionToItemWithIdentifier:(NSString * _Nullable)itemIdentifier proposingInitialTimingBasedOnTimebase:(CMTimebaseRef _Nullable)snapshotTimebase { Stop(__func__); }
- (NSString *)currentItemIdentifier { Stop(__func__); }
- (void)reapplyCurrentItemStateToPlaybackControlDelegate { Stop(__func__); }
@end

@implementation AVDelegatingPlaybackCoordinatorBufferingCommand
- (float)anticipatedPlaybackRate { Stop(__func__); }
- (NSDate *)completionDueDate { Stop(__func__); }
@end

@implementation AVDelegatingPlaybackCoordinatorPauseCommand
- (BOOL)shouldBufferInAnticipationOfPlayback { Stop(__func__); }
- (float)anticipatedPlaybackRate { Stop(__func__); }
@end

@implementation AVDelegatingPlaybackCoordinatorPlayCommand
- (float)rate { Stop(__func__); }
- (CMTime)itemTime { Stop(__func__); }
- (CMTime)hostClockTime { Stop(__func__); }
@end

@implementation AVDelegatingPlaybackCoordinatorPlaybackControlCommand
- (AVCoordinatedPlaybackParticipant *)originator { Stop(__func__); }
- (NSString *)expectedCurrentItemIdentifier { Stop(__func__); }
@end

@implementation AVDelegatingPlaybackCoordinatorSeekCommand
- (CMTime)itemTime { Stop(__func__); }
- (BOOL)shouldBufferInAnticipationOfPlayback { Stop(__func__); }
- (float)anticipatedPlaybackRate { Stop(__func__); }
- (NSDate *)completionDueDate { Stop(__func__); }
@end

@implementation AVDepthData
+ (nullable instancetype)depthDataFromDictionaryRepresentation:(nonnull NSDictionary *)imageSourceAuxDataInfoDictionary error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nonnull instancetype)depthDataByConvertingToDepthDataType:(OSType)depthDataType { Stop(__func__); }
- (nonnull instancetype)depthDataByApplyingExifOrientation:(CGImagePropertyOrientation)exifOrientation { Stop(__func__); }
- (nullable instancetype)depthDataByReplacingDepthDataMapWithPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (NSArray<NSNumber *> *)availableDepthDataTypes { Stop(__func__); }
- (nullable NSDictionary *)dictionaryRepresentationForAuxiliaryDataType:(NSString * _Nullable * _Nullable)outAuxDataType { Stop(__func__); }
- (OSType)depthDataType { Stop(__func__); }
- (CVPixelBufferRef)depthDataMap { Stop(__func__); }
- (AVDepthDataQuality)depthDataQuality { Stop(__func__); }
- (BOOL)isDepthDataFiltered { Stop(__func__); }
- (AVDepthDataAccuracy)depthDataAccuracy { Stop(__func__); }
- (AVCameraCalibrationData *)cameraCalibrationData { Stop(__func__); }
@end

@implementation AVExposureBiasRange
- (float)minExposureBias { Stop(__func__); }
- (float)maxExposureBias { Stop(__func__); }
- (BOOL)containsExposureBias:(float)exposureBias { Stop(__func__); }
@end

@implementation AVExternalStorageDevice
- (NSString *)displayName { Stop(__func__); }
- (NSInteger)freeSize { Stop(__func__); }
- (NSInteger)totalSize { Stop(__func__); }
- (BOOL)isConnected { Stop(__func__); }
- (NSUUID *)uuid { Stop(__func__); }
- (NSSet<AVExternalStorageDeviceReasonNotRecommendedForCaptureUse> *)reasonsNotRecommendedForCaptureUse { Stop(__func__); }
- (BOOL)isNotRecommendedForCaptureUse { Stop(__func__); }
- (nullable NSArray<NSURL *> *)nextAvailableURLsWithPathExtensions:(nonnull NSArray<NSString *> *)extensionArray error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (AVAuthorizationStatus)authorizationStatus { Stop(__func__); }
+ (void)requestAccessWithCompletionHandler:(nonnull void (^)(BOOL))handler { Stop(__func__); }
@end

@implementation AVExternalStorageDeviceDiscoverySession
+ (AVExternalStorageDeviceDiscoverySession *)sharedSession { Stop(__func__); }
- (NSArray<AVExternalStorageDevice *> *)externalStorageDevices { Stop(__func__); }
+ (BOOL)isSupported { Stop(__func__); }
@end

@implementation AVExternalSyncDevice
- (AVExternalSyncDeviceStatus)status { Stop(__func__); }
- (CMClockRef)clock { Stop(__func__); }
- (BOOL)isSignalCompensationDelaySupported { Stop(__func__); }
- (CMTime)signalCompensationDelay { Stop(__func__); }
- (void)setSignalCompensationDelay:(CMTime)value { Stop(__func__); }
- (NSUUID *)uuid { Stop(__func__); }
- (UInt32)vendorID { Stop(__func__); }
- (UInt32)productID { Stop(__func__); }
@end

@implementation AVExternalSyncDeviceDiscoverySession
+ (AVExternalSyncDeviceDiscoverySession *)sharedSession { Stop(__func__); }
+ (BOOL)isSupported { Stop(__func__); }
- (NSArray<AVExternalSyncDevice *> *)devices { Stop(__func__); }
@end

@implementation AVFragmentedMovie
- (NSArray<AVFragmentedMovieTrack *> *)tracks { Stop(__func__); }
- (nullable AVFragmentedMovieTrack *)trackWithTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVFragmentedMovieTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVFragmentedMovieTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVFragmentedMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVFragmentedMovieTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVFragmentedMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)isAssociatedWithFragmentMinder { Stop(__func__); }
@end

@implementation AVFragmentedMovieMinder
+ (nonnull instancetype)fragmentedMovieMinderWithMovie:(nonnull AVFragmentedMovie *)movie mindingInterval:(NSTimeInterval)mindingInterval { Stop(__func__); }
- (nonnull instancetype)initWithMovie:(nonnull AVFragmentedMovie *)movie mindingInterval:(NSTimeInterval)mindingInterval { Stop(__func__); }
- (NSTimeInterval)mindingInterval { Stop(__func__); }
- (void)setMindingInterval:(NSTimeInterval)value { Stop(__func__); }
- (NSArray<AVFragmentedMovie *> *)movies { Stop(__func__); }
- (void)addFragmentedMovie:(nonnull AVFragmentedMovie *)movie { Stop(__func__); }
- (void)removeFragmentedMovie:(nonnull AVFragmentedMovie *)movie { Stop(__func__); }
@end

@implementation AVFragmentedMovieTrack
@end

@implementation AVFrameRateRange
- (Float64)minFrameRate { Stop(__func__); }
- (Float64)maxFrameRate { Stop(__func__); }
- (CMTime)maxFrameDuration { Stop(__func__); }
- (CMTime)minFrameDuration { Stop(__func__); }
@end

@implementation AVMediaDataStorage
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (nullable NSURL *)URL { Stop(__func__); }
@end

@implementation AVMediaExtensionProperties
- (NSString *)extensionIdentifier { Stop(__func__); }
- (NSString *)extensionName { Stop(__func__); }
- (NSString *)containingBundleName { Stop(__func__); }
- (NSURL *)extensionURL { Stop(__func__); }
- (NSURL *)containingBundleURL { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMediaPresentationSelector
- (NSString *)identifier { Stop(__func__); }
- (nonnull NSString *)displayNameForLocaleIdentifier:(nonnull NSString *)localeIdentifier { Stop(__func__); }
- (NSArray<AVMediaPresentationSetting *> *)settings { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMediaPresentationSetting
- (AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (nonnull NSString *)displayNameForLocaleIdentifier:(nonnull NSString *)localeIdentifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMetadataBodyObject
- (NSInteger)bodyID { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMetadataCatBodyObject
@end

@implementation AVMetadataCatHeadObject
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMetadataCinematicVideoMetadataObject
+ (CMFormatDescriptionRef)cinematicVideoMetadataFormatDescription { Stop(__func__); }
- (AVTimedMetadataGroup *)timedMetadataGroup { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMetadataDogBodyObject
@end

@implementation AVMetadataDogHeadObject
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMetadataFaceObject
- (NSInteger)faceID { Stop(__func__); }
- (BOOL)hasRollAngle { Stop(__func__); }
- (CGFloat)rollAngle { Stop(__func__); }
- (BOOL)hasYawAngle { Stop(__func__); }
- (CGFloat)yawAngle { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMetadataFocusTrackedObject
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMetadataHumanBodyObject
@end

@implementation AVMetadataHumanFullBodyObject
@end

@implementation AVMetadataMachineReadableCodeObject
- (NSArray<NSDictionary *> *)corners { Stop(__func__); }
- (NSString *)stringValue { Stop(__func__); }
- (CIBarcodeDescriptor *)descriptor { Stop(__func__); }
@end

@implementation AVMetadataObject
- (CMTime)time { Stop(__func__); }
- (CMTime)duration { Stop(__func__); }
- (CGRect)bounds { Stop(__func__); }
- (AVMetadataObjectType)type { Stop(__func__); }
- (NSInteger)groupID { Stop(__func__); }
- (NSInteger)objectID { Stop(__func__); }
- (AVCaptureCinematicVideoFocusMode)cinematicVideoFocusMode { Stop(__func__); }
- (BOOL)isFixedFocus { Stop(__func__); }
@end

@implementation AVMetadataSalientObject
- (NSInteger)objectID { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMetricContentKeyRequestEvent
- (AVContentKeySpecifier *)contentKeySpecifier { Stop(__func__); }
- (AVMediaType)mediaType { Stop(__func__); }
- (BOOL)isClientInitiated { Stop(__func__); }
- (AVMetricMediaResourceRequestEvent *)mediaResourceRequestEvent { Stop(__func__); }
@end

@implementation AVMetricDownloadSummaryEvent
- (AVMetricErrorEvent *)errorEvent { Stop(__func__); }
- (NSInteger)recoverableErrorCount { Stop(__func__); }
- (NSInteger)mediaResourceRequestCount { Stop(__func__); }
- (NSInteger)bytesDownloadedCount { Stop(__func__); }
- (NSTimeInterval)downloadDuration { Stop(__func__); }
- (NSArray<AVAssetVariant *> *)variants { Stop(__func__); }
@end

@implementation AVMetricErrorEvent
- (BOOL)didRecover { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
@end

@implementation AVMetricEvent
- (NSDate *)date { Stop(__func__); }
- (CMTime)mediaTime { Stop(__func__); }
- (NSString *)sessionID { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AVMetricEventStream
+ (nonnull instancetype)eventStream { Stop(__func__); }
- (BOOL)addPublisher:(nonnull id<AVMetricEventStreamPublisher>)publisher { Stop(__func__); }
- (BOOL)setSubscriber:(nonnull id<AVMetricEventStreamSubscriber>)subscriber queue:(nullable dispatch_queue_t)queue { Stop(__func__); }
- (void)subscribeToMetricEvent:(nonnull Class)metricEventClass { Stop(__func__); }
- (void)subscribeToMetricEvents:(nonnull NSArray<Class> *)metricEventClasses { Stop(__func__); }
- (void)subscribeToAllMetricEvents { Stop(__func__); }
@end

@implementation AVMetricHLSMediaSegmentRequestEvent
- (NSURL *)url { Stop(__func__); }
- (BOOL)isMapSegment { Stop(__func__); }
- (AVMediaType)mediaType { Stop(__func__); }
- (NSRange)byteRange { Stop(__func__); }
- (NSURL *)indexFileURL { Stop(__func__); }
- (NSTimeInterval)segmentDuration { Stop(__func__); }
- (AVMetricMediaResourceRequestEvent *)mediaResourceRequestEvent { Stop(__func__); }
@end

@implementation AVMetricHLSPlaylistRequestEvent
- (NSURL *)url { Stop(__func__); }
- (BOOL)isMultivariantPlaylist { Stop(__func__); }
- (AVMediaType)mediaType { Stop(__func__); }
- (AVMetricMediaResourceRequestEvent *)mediaResourceRequestEvent { Stop(__func__); }
@end

@implementation AVMetricMediaRendition
- (NSString *)stableID { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AVMetricMediaResourceRequestEvent
- (NSURL *)url { Stop(__func__); }
- (NSString *)serverAddress { Stop(__func__); }
- (NSDate *)requestStartTime { Stop(__func__); }
- (NSDate *)requestEndTime { Stop(__func__); }
- (NSDate *)responseStartTime { Stop(__func__); }
- (NSDate *)responseEndTime { Stop(__func__); }
- (NSRange)byteRange { Stop(__func__); }
- (BOOL)wasReadFromCache { Stop(__func__); }
- (AVMetricErrorEvent *)errorEvent { Stop(__func__); }
- (NSURLSessionTaskMetrics *)networkTransactionMetrics { Stop(__func__); }
@end

@implementation AVMetricPlaybackModeSwitchEvent
- (AVMetricPlaybackMode)mode { Stop(__func__); }
@end

@implementation AVMetricPlayerItemInitialLikelyToKeepUpEvent
- (NSArray<AVMetricHLSPlaylistRequestEvent *> *)playlistRequestEvents { Stop(__func__); }
- (NSArray<AVMetricHLSMediaSegmentRequestEvent *> *)mediaSegmentRequestEvents { Stop(__func__); }
- (NSArray<AVMetricContentKeyRequestEvent *> *)contentKeyRequestEvents { Stop(__func__); }
@end

@implementation AVMetricPlayerItemLikelyToKeepUpEvent
- (AVAssetVariant *)variant { Stop(__func__); }
- (NSTimeInterval)timeTaken { Stop(__func__); }
- (NSArray<NSValue *> *)loadedTimeRanges { Stop(__func__); }
@end

@implementation AVMetricPlayerItemPlaybackSummaryEvent
- (AVMetricErrorEvent *)errorEvent { Stop(__func__); }
- (NSInteger)recoverableErrorCount { Stop(__func__); }
- (NSInteger)stallCount { Stop(__func__); }
- (NSInteger)variantSwitchCount { Stop(__func__); }
- (NSInteger)playbackDuration { Stop(__func__); }
- (NSInteger)mediaResourceRequestCount { Stop(__func__); }
- (NSTimeInterval)timeSpentRecoveringFromStall { Stop(__func__); }
- (NSTimeInterval)timeSpentInInitialStartup { Stop(__func__); }
- (NSInteger)timeWeightedAverageBitrate { Stop(__func__); }
- (NSInteger)timeWeightedPeakBitrate { Stop(__func__); }
@end

@implementation AVMetricPlayerItemRateChangeEvent
- (double)rate { Stop(__func__); }
- (double)previousRate { Stop(__func__); }
- (AVAssetVariant *)variant { Stop(__func__); }
@end

@implementation AVMetricPlayerItemSeekDidCompleteEvent
- (BOOL)didSeekInBuffer { Stop(__func__); }
@end

@implementation AVMetricPlayerItemSeekEvent
@end

@implementation AVMetricPlayerItemStallEvent
@end

@implementation AVMetricPlayerItemVariantSwitchEvent
- (AVAssetVariant *)fromVariant { Stop(__func__); }
- (AVAssetVariant *)toVariant { Stop(__func__); }
- (NSArray<NSValue *> *)loadedTimeRanges { Stop(__func__); }
- (AVMetricMediaRendition *)videoRendition { Stop(__func__); }
- (AVMetricMediaRendition *)audioRendition { Stop(__func__); }
- (AVMetricMediaRendition *)subtitleRendition { Stop(__func__); }
- (BOOL)didSucceed { Stop(__func__); }
@end

@implementation AVMetricPlayerItemVariantSwitchStartEvent
- (AVAssetVariant *)fromVariant { Stop(__func__); }
- (AVAssetVariant *)toVariant { Stop(__func__); }
- (NSArray<NSValue *> *)loadedTimeRanges { Stop(__func__); }
- (AVMetricMediaRendition *)videoRendition { Stop(__func__); }
- (AVMetricMediaRendition *)audioRendition { Stop(__func__); }
- (AVMetricMediaRendition *)subtitleRendition { Stop(__func__); }
@end

@implementation AVMovie
+ (nonnull NSArray<AVFileType> *)movieTypes { Stop(__func__); }
+ (nonnull instancetype)movieWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
+ (nonnull instancetype)movieWithData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (AVMediaDataStorage *)defaultMediaDataStorage { Stop(__func__); }
- (NSArray<AVMovieTrack *> *)tracks { Stop(__func__); }
- (BOOL)canContainMovieFragments { Stop(__func__); }
- (BOOL)containsMovieFragments { Stop(__func__); }
- (nullable NSData *)movieHeaderWithFileType:(nonnull AVFileType)fileType error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)writeMovieHeaderToURL:(nonnull NSURL *)URL fileType:(nonnull AVFileType)fileType options:(AVMovieWritingOptions)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)isCompatibleWithFileType:(nonnull AVFileType)fileType { Stop(__func__); }
- (nullable AVMovieTrack *)trackWithTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVMovieTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVMovieTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVMovieTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMovieTrack
- (CMTimeRange)mediaPresentationTimeRange { Stop(__func__); }
- (CMTimeRange)mediaDecodeTimeRange { Stop(__func__); }
- (NSInteger)alternateGroupID { Stop(__func__); }
- (AVMediaDataStorage *)mediaDataStorage { Stop(__func__); }
@end

@implementation AVMutableAssetDownloadStorageManagementPolicy
- (AVAssetDownloadedAssetEvictionPriority)priority { Stop(__func__); }
- (void)setPriority:(AVAssetDownloadedAssetEvictionPriority)value { Stop(__func__); }
- (NSDate *)expirationDate { Stop(__func__); }
- (void)setExpirationDate:(NSDate *)value { Stop(__func__); }
@end

@implementation AVMutableCaption
- (NSString *)text { Stop(__func__); }
- (void)setText:(NSString *)value { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (void)setTimeRange:(CMTimeRange)value { Stop(__func__); }
- (void)setTextColor:(nonnull CGColorRef)color inRange:(NSRange)range { Stop(__func__); }
- (void)setBackgroundColor:(nonnull CGColorRef)color inRange:(NSRange)range { Stop(__func__); }
- (void)setFontWeight:(AVCaptionFontWeight)fontWeight inRange:(NSRange)range { Stop(__func__); }
- (void)setFontStyle:(AVCaptionFontStyle)fontStyle inRange:(NSRange)range { Stop(__func__); }
- (void)setDecoration:(AVCaptionDecoration)decoration inRange:(NSRange)range { Stop(__func__); }
- (void)setTextCombine:(AVCaptionTextCombine)textCombine inRange:(NSRange)range { Stop(__func__); }
- (void)setRuby:(nonnull AVCaptionRuby *)ruby inRange:(NSRange)range { Stop(__func__); }
- (void)removeTextColorInRange:(NSRange)range { Stop(__func__); }
- (void)removeBackgroundColorInRange:(NSRange)range { Stop(__func__); }
- (void)removeFontWeightInRange:(NSRange)range { Stop(__func__); }
- (void)removeFontStyleInRange:(NSRange)range { Stop(__func__); }
- (void)removeDecorationInRange:(NSRange)range { Stop(__func__); }
- (void)removeTextCombineInRange:(NSRange)range { Stop(__func__); }
- (void)removeRubyInRange:(NSRange)range { Stop(__func__); }
- (AVCaptionRegion *)region { Stop(__func__); }
- (void)setRegion:(AVCaptionRegion *)value { Stop(__func__); }
- (AVCaptionTextAlignment)textAlignment { Stop(__func__); }
- (void)setTextAlignment:(AVCaptionTextAlignment)value { Stop(__func__); }
- (AVCaptionAnimation)animation { Stop(__func__); }
- (void)setAnimation:(AVCaptionAnimation)value { Stop(__func__); }
@end

@implementation AVMutableCaptionRegion
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (AVCaptionPoint)origin { Stop(__func__); }
- (void)setOrigin:(AVCaptionPoint)value { Stop(__func__); }
- (AVCaptionSize)size { Stop(__func__); }
- (void)setSize:(AVCaptionSize)value { Stop(__func__); }
- (AVCaptionRegionScroll)scroll { Stop(__func__); }
- (void)setScroll:(AVCaptionRegionScroll)value { Stop(__func__); }
- (AVCaptionRegionDisplayAlignment)displayAlignment { Stop(__func__); }
- (void)setDisplayAlignment:(AVCaptionRegionDisplayAlignment)value { Stop(__func__); }
- (AVCaptionRegionWritingMode)writingMode { Stop(__func__); }
- (void)setWritingMode:(AVCaptionRegionWritingMode)value { Stop(__func__); }
@end

@implementation AVMutableMovie
+ (nullable instancetype)movieWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (nullable instancetype)movieWithData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (nullable instancetype)movieWithSettingsFromMovie:(nullable AVMovie *)movie options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithSettingsFromMovie:(nullable AVMovie *)movie options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (float)preferredRate { Stop(__func__); }
- (void)setPreferredRate:(float)value { Stop(__func__); }
- (float)preferredVolume { Stop(__func__); }
- (void)setPreferredVolume:(float)value { Stop(__func__); }
- (CGAffineTransform)preferredTransform { Stop(__func__); }
- (void)setPreferredTransform:(CGAffineTransform)value { Stop(__func__); }
- (CMTimeScale)timescale { Stop(__func__); }
- (void)setTimescale:(CMTimeScale)value { Stop(__func__); }
- (NSArray<AVMutableMovieTrack *> *)tracks { Stop(__func__); }
- (BOOL)isModified { Stop(__func__); }
- (void)setModified:(BOOL)value { Stop(__func__); }
- (AVMediaDataStorage *)defaultMediaDataStorage { Stop(__func__); }
- (void)setDefaultMediaDataStorage:(AVMediaDataStorage *)value { Stop(__func__); }
- (CMTime)interleavingPeriod { Stop(__func__); }
- (void)setInterleavingPeriod:(CMTime)value { Stop(__func__); }
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofAsset:(nonnull AVAsset *)asset atTime:(CMTime)startTime copySampleData:(BOOL)copySampleData error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)removeTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration { Stop(__func__); }
- (nullable AVMutableMovieTrack *)mutableTrackCompatibleWithTrack:(nonnull AVAssetTrack *)track { Stop(__func__); }
- (nullable AVMutableMovieTrack *)addMutableTrackWithMediaType:(nonnull AVMediaType)mediaType copySettingsFromTrack:(nullable AVAssetTrack *)track options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (nonnull NSArray<AVMutableMovieTrack *> *)addMutableTracksCopyingSettingsFromTracks:(nonnull NSArray<AVAssetTrack *> *)existingTracks options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (void)removeTrack:(nonnull AVMovieTrack *)track { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)metadata { Stop(__func__); }
- (void)setMetadata:(NSArray<AVMetadataItem *> *)value { Stop(__func__); }
- (nullable AVMutableMovieTrack *)trackWithTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVMutableMovieTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVMutableMovieTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVMutableMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVMutableMovieTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVMutableMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format { Stop(__func__); }
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsWithTitleLocale:(nonnull NSLocale *)locale containingItemsWithCommonKeys:(nullable NSArray<AVMetadataKey> *)commonKeys { Stop(__func__); }
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsBestMatchingPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages { Stop(__func__); }
- (nullable AVMediaSelectionGroup *)mediaSelectionGroupForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (CMPersistentTrackID)unusedTrackID { Stop(__func__); }
@end

@implementation AVMutableMovieTrack
- (AVMediaDataStorage *)mediaDataStorage { Stop(__func__); }
- (void)setMediaDataStorage:(AVMediaDataStorage *)value { Stop(__func__); }
- (NSURL *)sampleReferenceBaseURL { Stop(__func__); }
- (void)setSampleReferenceBaseURL:(NSURL *)value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (NSInteger)alternateGroupID { Stop(__func__); }
- (void)setAlternateGroupID:(NSInteger)value { Stop(__func__); }
- (BOOL)isModified { Stop(__func__); }
- (void)setModified:(BOOL)value { Stop(__func__); }
- (BOOL)hasProtectedContent { Stop(__func__); }
- (CMTimeScale)timescale { Stop(__func__); }
- (void)setTimescale:(CMTimeScale)value { Stop(__func__); }
- (NSString *)languageCode { Stop(__func__); }
- (void)setLanguageCode:(NSString *)value { Stop(__func__); }
- (NSString *)extendedLanguageTag { Stop(__func__); }
- (void)setExtendedLanguageTag:(NSString *)value { Stop(__func__); }
- (CGSize)naturalSize { Stop(__func__); }
- (void)setNaturalSize:(CGSize)value { Stop(__func__); }
- (CGAffineTransform)preferredTransform { Stop(__func__); }
- (void)setPreferredTransform:(CGAffineTransform)value { Stop(__func__); }
- (NSInteger)layer { Stop(__func__); }
- (void)setLayer:(NSInteger)value { Stop(__func__); }
- (CGSize)cleanApertureDimensions { Stop(__func__); }
- (void)setCleanApertureDimensions:(CGSize)value { Stop(__func__); }
- (CGSize)productionApertureDimensions { Stop(__func__); }
- (void)setProductionApertureDimensions:(CGSize)value { Stop(__func__); }
- (CGSize)encodedPixelsDimensions { Stop(__func__); }
- (void)setEncodedPixelsDimensions:(CGSize)value { Stop(__func__); }
- (float)preferredVolume { Stop(__func__); }
- (void)setPreferredVolume:(float)value { Stop(__func__); }
- (NSInteger)preferredMediaChunkSize { Stop(__func__); }
- (void)setPreferredMediaChunkSize:(NSInteger)value { Stop(__func__); }
- (CMTime)preferredMediaChunkDuration { Stop(__func__); }
- (void)setPreferredMediaChunkDuration:(CMTime)value { Stop(__func__); }
- (NSInteger)preferredMediaChunkAlignment { Stop(__func__); }
- (void)setPreferredMediaChunkAlignment:(NSInteger)value { Stop(__func__); }
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofTrack:(nonnull AVAssetTrack *)track atTime:(CMTime)startTime copySampleData:(BOOL)copySampleData error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)removeTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)metadata { Stop(__func__); }
- (void)setMetadata:(NSArray<AVMetadataItem *> *)value { Stop(__func__); }
- (void)addTrackAssociationToTrack:(nonnull AVMovieTrack *)movieTrack type:(nonnull AVTrackAssociationType)trackAssociationType { Stop(__func__); }
- (void)removeTrackAssociationToTrack:(nonnull AVMovieTrack *)movieTrack type:(nonnull AVTrackAssociationType)trackAssociationType { Stop(__func__); }
- (void)replaceFormatDescription:(nonnull CMFormatDescriptionRef)formatDescription withFormatDescription:(nonnull CMFormatDescriptionRef)newFormatDescription { Stop(__func__); }
- (BOOL)appendSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer decodeTime:(nullable CMTime *)outDecodeTime presentationTime:(nullable CMTime *)outPresentationTime error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)insertMediaTimeRange:(CMTimeRange)mediaTimeRange intoTimeRange:(CMTimeRange)trackTimeRange { Stop(__func__); }
- (BOOL)hasMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (nullable AVAssetTrackSegment *)segmentForTrackTime:(CMTime)trackTime { Stop(__func__); }
- (CMTime)samplePresentationTimeForTrackTime:(CMTime)trackTime { Stop(__func__); }
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format { Stop(__func__); }
- (nonnull NSArray<AVAssetTrack *> *)associatedTracksOfType:(nonnull AVTrackAssociationType)trackAssociationType { Stop(__func__); }
@end

@implementation AVMutableVideoComposition
+ (nonnull AVMutableVideoComposition *)videoComposition { Stop(__func__); }
+ (nonnull AVMutableVideoComposition *)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset { Stop(__func__); }
+ (void)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(AVMutableVideoComposition * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (nonnull AVMutableVideoComposition *)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset prototypeInstruction:(nonnull AVVideoCompositionInstruction *)prototypeInstruction { Stop(__func__); }
+ (void)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset prototypeInstruction:(nonnull AVVideoCompositionInstruction *)prototypeInstruction completionHandler:(nonnull void (^)(AVMutableVideoComposition * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (Class<AVVideoCompositing>)customVideoCompositorClass { Stop(__func__); }
- (void)setCustomVideoCompositorClass:(Class<AVVideoCompositing>)value { Stop(__func__); }
- (CMTime)frameDuration { Stop(__func__); }
- (void)setFrameDuration:(CMTime)value { Stop(__func__); }
- (CMPersistentTrackID)sourceTrackIDForFrameTiming { Stop(__func__); }
- (void)setSourceTrackIDForFrameTiming:(CMPersistentTrackID)value { Stop(__func__); }
- (CGSize)renderSize { Stop(__func__); }
- (void)setRenderSize:(CGSize)value { Stop(__func__); }
- (float)renderScale { Stop(__func__); }
- (void)setRenderScale:(float)value { Stop(__func__); }
- (NSArray<id<AVVideoCompositionInstruction>> *)instructions { Stop(__func__); }
- (void)setInstructions:(NSArray<id<AVVideoCompositionInstruction>> *)value { Stop(__func__); }
- (AVVideoCompositionCoreAnimationTool *)animationTool { Stop(__func__); }
- (void)setAnimationTool:(AVVideoCompositionCoreAnimationTool *)value { Stop(__func__); }
- (NSArray<NSNumber *> *)sourceSampleDataTrackIDs { Stop(__func__); }
- (void)setSourceSampleDataTrackIDs:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (NSArray *)outputBufferDescription { Stop(__func__); }
- (void)setOutputBufferDescription:(NSArray *)value { Stop(__func__); }
- (NSString *)colorPrimaries { Stop(__func__); }
- (void)setColorPrimaries:(NSString *)value { Stop(__func__); }
- (NSString *)colorYCbCrMatrix { Stop(__func__); }
- (void)setColorYCbCrMatrix:(NSString *)value { Stop(__func__); }
- (NSString *)colorTransferFunction { Stop(__func__); }
- (void)setColorTransferFunction:(NSString *)value { Stop(__func__); }
- (AVVideoCompositionPerFrameHDRDisplayMetadataPolicy)perFrameHDRDisplayMetadataPolicy { Stop(__func__); }
- (void)setPerFrameHDRDisplayMetadataPolicy:(AVVideoCompositionPerFrameHDRDisplayMetadataPolicy)value { Stop(__func__); }
+ (nonnull AVMutableVideoComposition *)videoCompositionWithAsset:(nonnull AVAsset *)asset applyingCIFiltersWithHandler:(nonnull void (^)(AVAsynchronousCIImageFilteringRequest * _Nonnull))applier { Stop(__func__); }
+ (void)videoCompositionWithAsset:(nonnull AVAsset *)asset applyingCIFiltersWithHandler:(nonnull void (^)(AVAsynchronousCIImageFilteringRequest * _Nonnull))applier completionHandler:(nonnull void (^)(AVMutableVideoComposition * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation AVMutableVideoCompositionInstruction
+ (nonnull instancetype)videoCompositionInstruction { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (void)setTimeRange:(CMTimeRange)value { Stop(__func__); }
- (CGColorRef)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(CGColorRef)value { Stop(__func__); }
- (NSArray<AVVideoCompositionLayerInstruction *> *)layerInstructions { Stop(__func__); }
- (void)setLayerInstructions:(NSArray<AVVideoCompositionLayerInstruction *> *)value { Stop(__func__); }
- (BOOL)enablePostProcessing { Stop(__func__); }
- (void)setEnablePostProcessing:(BOOL)value { Stop(__func__); }
- (NSArray<NSNumber *> *)requiredSourceSampleDataTrackIDs { Stop(__func__); }
- (void)setRequiredSourceSampleDataTrackIDs:(NSArray<NSNumber *> *)value { Stop(__func__); }
@end

@implementation AVMutableVideoCompositionLayerInstruction
+ (nonnull instancetype)videoCompositionLayerInstructionWithAssetTrack:(nonnull AVAssetTrack *)track { Stop(__func__); }
+ (nonnull instancetype)videoCompositionLayerInstruction { Stop(__func__); }
- (CMPersistentTrackID)trackID { Stop(__func__); }
- (void)setTrackID:(CMPersistentTrackID)value { Stop(__func__); }
- (void)setTransformRampFromStartTransform:(CGAffineTransform)startTransform toEndTransform:(CGAffineTransform)endTransform timeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)setTransform:(CGAffineTransform)transform atTime:(CMTime)time { Stop(__func__); }
- (void)setOpacityRampFromStartOpacity:(float)startOpacity toEndOpacity:(float)endOpacity timeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)setOpacity:(float)opacity atTime:(CMTime)time { Stop(__func__); }
- (void)setCropRectangleRampFromStartCropRectangle:(CGRect)startCropRectangle toEndCropRectangle:(CGRect)endCropRectangle timeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)setCropRectangle:(CGRect)cropRectangle atTime:(CMTime)time { Stop(__func__); }
@end

@implementation AVOutputSettingsAssistant
+ (nonnull NSArray<AVOutputSettingsPreset> *)availableOutputSettingsPresets { Stop(__func__); }
+ (nullable instancetype)outputSettingsAssistantWithPreset:(nonnull AVOutputSettingsPreset)presetIdentifier { Stop(__func__); }
- (NSDictionary<NSString *,id> *)audioSettings { Stop(__func__); }
- (NSDictionary<NSString *,id> *)videoSettings { Stop(__func__); }
- (AVFileType)outputFileType { Stop(__func__); }
- (CMAudioFormatDescriptionRef)sourceAudioFormat { Stop(__func__); }
- (void)setSourceAudioFormat:(CMAudioFormatDescriptionRef)value { Stop(__func__); }
- (CMVideoFormatDescriptionRef)sourceVideoFormat { Stop(__func__); }
- (void)setSourceVideoFormat:(CMVideoFormatDescriptionRef)value { Stop(__func__); }
- (CMTime)sourceVideoAverageFrameDuration { Stop(__func__); }
- (void)setSourceVideoAverageFrameDuration:(CMTime)value { Stop(__func__); }
- (CMTime)sourceVideoMinFrameDuration { Stop(__func__); }
- (void)setSourceVideoMinFrameDuration:(CMTime)value { Stop(__func__); }
@end

@implementation AVPersistableContentKeyRequest
- (nullable NSData *)persistableContentKeyFromKeyVendorResponse:(nonnull NSData *)keyVendorResponse options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
@end

@implementation AVPlannedSegmentConfiguration
- (nonnull instancetype)initWithDuration:(CMTime)duration { Stop(__func__); }
- (CMTime)duration { Stop(__func__); }
@end

@implementation AVPlannedSegmentWritingRequest
- (NSURL *)segmentFileOutputURL { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (CMPersistentTrackID)assemblyTrackID { Stop(__func__); }
- (NSData *)clientStateToRestore { Stop(__func__); }
- (float)progress { Stop(__func__); }
- (void)finish { Stop(__func__); }
- (void)finishWithClientState:(nullable NSData *)segmentEndingClientState { Stop(__func__); }
- (void)finishWithError:(nullable NSError *)error { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation AVPlannedVideoSegmentConfiguration
- (nonnull instancetype)initWithNumberOfFrames:(NSInteger)frameCount duration:(CMTime)duration { Stop(__func__); }
- (NSInteger)frameCount { Stop(__func__); }
@end

@implementation AVPlannedVideoSegmentWritingRequest
- (NSInteger)frameCount { Stop(__func__); }
- (nullable AVAssetWriterInput *)resumableAssetWriterInputWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings sourceFormatHint:(nullable CMFormatDescriptionRef)sourceFormatHint returningError:(NSError * _Nullable * _Nullable)errorOut { Stop(__func__); }
- (nullable VTCompressionSessionRef)createResumableCompressionSessionWithAllocator:(nullable CFAllocatorRef)allocator width:(int32_t)width height:(int32_t)height codecType:(CMVideoCodecType)codecType encoderSpecification:(nullable NSDictionary *)encoderSpecification sourceImageBufferAttributes:(nullable NSDictionary *)sourceImageBufferAttributes compressedDataAllocator:(nullable CFAllocatorRef)compressedDataAllocator outputCallback:(nullable VTCompressionOutputCallback)outputCallback outputCallbackRefCon:(nullable void *)outputCallbackRefCon returningError:(NSError * _Nullable * _Nullable)errorOut { Stop(__func__); }
@end

@implementation AVPlaybackCoordinationMedium
- (nonnull instancetype)init { Stop(__func__); }
- (NSArray<AVPlayerPlaybackCoordinator *> *)connectedPlaybackCoordinators { Stop(__func__); }
@end

@implementation AVPlaybackCoordinator
- (NSArray<AVCoordinatedPlaybackParticipant *> *)otherParticipants { Stop(__func__); }
- (NSArray<AVCoordinatedPlaybackSuspensionReason> *)suspensionReasons { Stop(__func__); }
- (nonnull AVCoordinatedPlaybackSuspension *)beginSuspensionForReason:(nonnull AVCoordinatedPlaybackSuspensionReason)suspensionReason { Stop(__func__); }
- (CMTime)expectedItemTimeAtHostTime:(CMTime)hostClockTime { Stop(__func__); }
- (void)setParticipantLimit:(NSInteger)participantLimit forWaitingOutSuspensionsWithReason:(nonnull AVCoordinatedPlaybackSuspensionReason)reason { Stop(__func__); }
- (NSInteger)participantLimitForWaitingOutSuspensionsWithReason:(nonnull AVCoordinatedPlaybackSuspensionReason)reason { Stop(__func__); }
- (NSArray<AVCoordinatedPlaybackSuspensionReason> *)suspensionReasonsThatTriggerWaiting { Stop(__func__); }
- (void)setSuspensionReasonsThatTriggerWaiting:(NSArray<AVCoordinatedPlaybackSuspensionReason> *)value { Stop(__func__); }
- (BOOL)pauseSnapsToMediaTimeOfOriginator { Stop(__func__); }
- (void)setPauseSnapsToMediaTimeOfOriginator:(BOOL)value { Stop(__func__); }
@end

@implementation AVPlayerInterstitialEvent
+ (nonnull instancetype)interstitialEventWithPrimaryItem:(nonnull AVPlayerItem *)primaryItem identifier:(nullable NSString *)identifier time:(CMTime)time templateItems:(nonnull NSArray<AVPlayerItem *> *)templateItems restrictions:(AVPlayerInterstitialEventRestrictions)restrictions resumptionOffset:(CMTime)resumptionOffset playoutLimit:(CMTime)playoutLimit userDefinedAttributes:(nullable NSDictionary *)userDefinedAttributes { Stop(__func__); }
+ (nonnull instancetype)interstitialEventWithPrimaryItem:(nonnull AVPlayerItem *)primaryItem identifier:(nullable NSString *)identifier date:(nonnull NSDate *)date templateItems:(nonnull NSArray<AVPlayerItem *> *)templateItems restrictions:(AVPlayerInterstitialEventRestrictions)restrictions resumptionOffset:(CMTime)resumptionOffset playoutLimit:(CMTime)playoutLimit userDefinedAttributes:(nullable NSDictionary *)userDefinedAttributes { Stop(__func__); }
+ (nonnull instancetype)interstitialEventWithPrimaryItem:(nonnull AVPlayerItem *)primaryItem time:(CMTime)time { Stop(__func__); }
+ (nonnull instancetype)interstitialEventWithPrimaryItem:(nonnull AVPlayerItem *)primaryItem date:(nonnull NSDate *)date { Stop(__func__); }
- (AVPlayerItem *)primaryItem { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (CMTime)time { Stop(__func__); }
- (NSDate *)date { Stop(__func__); }
- (NSArray<AVPlayerItem *> *)templateItems { Stop(__func__); }
- (AVPlayerInterstitialEventRestrictions)restrictions { Stop(__func__); }
- (CMTime)resumptionOffset { Stop(__func__); }
- (CMTime)playoutLimit { Stop(__func__); }
- (BOOL)alignsStartWithPrimarySegmentBoundary { Stop(__func__); }
- (BOOL)alignsResumptionWithPrimarySegmentBoundary { Stop(__func__); }
- (AVPlayerInterstitialEventCue)cue { Stop(__func__); }
- (BOOL)willPlayOnce { Stop(__func__); }
- (NSDictionary *)userDefinedAttributes { Stop(__func__); }
- (NSDictionary *)assetListResponse { Stop(__func__); }
- (NSString *)scheduleIdentifier { Stop(__func__); }
- (AVPlayerInterstitialEventTimelineOccupancy)timelineOccupancy { Stop(__func__); }
- (BOOL)supplementsPrimaryContent { Stop(__func__); }
- (BOOL)contentMayVary { Stop(__func__); }
- (CMTimeRange)skipControlTimeRange { Stop(__func__); }
- (NSString *)skipControlLocalizedLabelBundleKey { Stop(__func__); }
- (void)setPrimaryItem:(AVPlayerItem *)value { Stop(__func__); }
- (void)setIdentifier:(NSString *)value { Stop(__func__); }
- (void)setTime:(CMTime)value { Stop(__func__); }
- (void)setDate:(NSDate *)value { Stop(__func__); }
- (void)setTemplateItems:(NSArray<AVPlayerItem *> *)value { Stop(__func__); }
- (void)setRestrictions:(AVPlayerInterstitialEventRestrictions)value { Stop(__func__); }
- (void)setResumptionOffset:(CMTime)value { Stop(__func__); }
- (void)setPlayoutLimit:(CMTime)value { Stop(__func__); }
- (void)setAlignsStartWithPrimarySegmentBoundary:(BOOL)value { Stop(__func__); }
- (void)setAlignsResumptionWithPrimarySegmentBoundary:(BOOL)value { Stop(__func__); }
- (void)setCue:(AVPlayerInterstitialEventCue)value { Stop(__func__); }
- (void)setWillPlayOnce:(BOOL)value { Stop(__func__); }
- (void)setUserDefinedAttributes:(NSDictionary *)value { Stop(__func__); }
- (void)setTimelineOccupancy:(AVPlayerInterstitialEventTimelineOccupancy)value { Stop(__func__); }
- (void)setSupplementsPrimaryContent:(BOOL)value { Stop(__func__); }
- (void)setContentMayVary:(BOOL)value { Stop(__func__); }
- (CMTime)plannedDuration { Stop(__func__); }
- (void)setPlannedDuration:(CMTime)value { Stop(__func__); }
- (void)setSkipControlTimeRange:(CMTimeRange)value { Stop(__func__); }
- (void)setSkipControlLocalizedLabelBundleKey:(NSString *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVPlayerInterstitialEventController
+ (nonnull instancetype)interstitialEventControllerWithPrimaryPlayer:(nonnull AVPlayer *)primaryPlayer { Stop(__func__); }
- (nonnull instancetype)initWithPrimaryPlayer:(nonnull AVPlayer *)primaryPlayer { Stop(__func__); }
- (NSArray<AVPlayerInterstitialEvent *> *)events { Stop(__func__); }
- (void)setEvents:(NSArray<AVPlayerInterstitialEvent *> *)value { Stop(__func__); }
- (void)cancelCurrentEventWithResumptionOffset:(CMTime)resumptionOffset { Stop(__func__); }
- (void)skipCurrentEvent { Stop(__func__); }
- (NSBundle *)localizedStringsBundle { Stop(__func__); }
- (void)setLocalizedStringsBundle:(NSBundle *)value { Stop(__func__); }
- (NSString *)localizedStringsTableName { Stop(__func__); }
- (void)setLocalizedStringsTableName:(NSString *)value { Stop(__func__); }
@end

@implementation AVPlayerInterstitialEventMonitor
+ (nonnull instancetype)interstitialEventMonitorWithPrimaryPlayer:(nonnull AVPlayer *)primaryPlayer { Stop(__func__); }
- (nonnull instancetype)initWithPrimaryPlayer:(nonnull AVPlayer *)primaryPlayer { Stop(__func__); }
- (AVPlayer *)primaryPlayer { Stop(__func__); }
- (AVQueuePlayer *)interstitialPlayer { Stop(__func__); }
- (NSArray<AVPlayerInterstitialEvent *> *)events { Stop(__func__); }
- (AVPlayerInterstitialEvent *)currentEvent { Stop(__func__); }
- (AVPlayerInterstitialEventSkippableEventState)currentEventSkippableState { Stop(__func__); }
- (NSString *)currentEventSkipControlLabel { Stop(__func__); }
@end

@implementation AVPlayerItemAccessLog
- (nullable NSData *)extendedLogData { Stop(__func__); }
- (NSStringEncoding)extendedLogDataStringEncoding { Stop(__func__); }
- (NSArray<AVPlayerItemAccessLogEvent *> *)events { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVPlayerItemAccessLogEvent
- (NSInteger)numberOfSegmentsDownloaded { Stop(__func__); }
- (NSInteger)numberOfMediaRequests { Stop(__func__); }
- (NSDate *)playbackStartDate { Stop(__func__); }
- (NSString *)URI { Stop(__func__); }
- (NSString *)serverAddress { Stop(__func__); }
- (NSInteger)numberOfServerAddressChanges { Stop(__func__); }
- (NSString *)playbackSessionID { Stop(__func__); }
- (NSTimeInterval)playbackStartOffset { Stop(__func__); }
- (NSTimeInterval)segmentsDownloadedDuration { Stop(__func__); }
- (NSTimeInterval)durationWatched { Stop(__func__); }
- (NSInteger)numberOfStalls { Stop(__func__); }
- (long long)numberOfBytesTransferred { Stop(__func__); }
- (NSTimeInterval)transferDuration { Stop(__func__); }
- (double)observedBitrate { Stop(__func__); }
- (double)indicatedBitrate { Stop(__func__); }
- (double)indicatedAverageBitrate { Stop(__func__); }
- (double)averageVideoBitrate { Stop(__func__); }
- (double)averageAudioBitrate { Stop(__func__); }
- (NSInteger)numberOfDroppedVideoFrames { Stop(__func__); }
- (NSTimeInterval)startupTime { Stop(__func__); }
- (NSInteger)downloadOverdue { Stop(__func__); }
- (double)observedMaxBitrate { Stop(__func__); }
- (double)observedMinBitrate { Stop(__func__); }
- (double)observedBitrateStandardDeviation { Stop(__func__); }
- (NSString *)playbackType { Stop(__func__); }
- (NSInteger)mediaRequestsWWAN { Stop(__func__); }
- (double)switchBitrate { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVPlayerItemErrorLog
- (nullable NSData *)extendedLogData { Stop(__func__); }
- (NSStringEncoding)extendedLogDataStringEncoding { Stop(__func__); }
- (NSArray<AVPlayerItemErrorLogEvent *> *)events { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVPlayerItemErrorLogEvent
- (NSDate *)date { Stop(__func__); }
- (NSString *)URI { Stop(__func__); }
- (NSString *)serverAddress { Stop(__func__); }
- (NSString *)playbackSessionID { Stop(__func__); }
- (NSInteger)errorStatusCode { Stop(__func__); }
- (NSString *)errorDomain { Stop(__func__); }
- (NSString *)errorComment { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)allHTTPResponseHeaderFields { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVPlayerItemIntegratedTimeline
- (AVPlayerItemIntegratedTimelineSnapshot *)currentSnapshot { Stop(__func__); }
- (CMTime)currentTime { Stop(__func__); }
- (NSDate *)currentDate { Stop(__func__); }
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter completionHandler:(void (^ _Nullable)(BOOL))completionHandler { Stop(__func__); }
- (void)seekToDate:(nonnull NSDate *)date completionHandler:(void (^ _Nullable)(BOOL))completionHandler { Stop(__func__); }
- (nonnull id<AVPlayerItemIntegratedTimelineObserver>)addPeriodicTimeObserverForInterval:(CMTime)interval queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(CMTime))block { Stop(__func__); }
- (nonnull id<AVPlayerItemIntegratedTimelineObserver>)addBoundaryTimeObserverForSegment:(nonnull AVPlayerItemSegment *)segment offsetsIntoSegment:(nonnull NSArray *)offsetsIntoSegment queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(BOOL))block { Stop(__func__); }
- (void)removeTimeObserver:(nonnull id<AVPlayerItemIntegratedTimelineObserver>)observer { Stop(__func__); }
@end

@implementation AVPlayerItemIntegratedTimelineSnapshot
- (CMTime)duration { Stop(__func__); }
- (AVPlayerItemSegment *)currentSegment { Stop(__func__); }
- (NSArray<AVPlayerItemSegment *> *)segments { Stop(__func__); }
- (CMTime)currentTime { Stop(__func__); }
- (NSDate *)currentDate { Stop(__func__); }
- (void)mapTime:(CMTime)time toSegment:(AVPlayerItemSegment * _Nonnull * _Nullable)timeSegmentOut atSegmentOffset:(nonnull CMTime *)segmentOffsetOut { Stop(__func__); }
@end

@implementation AVPlayerItemMediaDataCollector
@end

@implementation AVPlayerItemMetadataCollector
- (nonnull instancetype)initWithIdentifiers:(nullable NSArray<NSString *> *)identifiers classifyingLabels:(nullable NSArray<NSString *> *)classifyingLabels { Stop(__func__); }
- (void)setDelegate:(nullable id<AVPlayerItemMetadataCollectorPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue { Stop(__func__); }
- (id<AVPlayerItemMetadataCollectorPushDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)delegateQueue { Stop(__func__); }
@end

@implementation AVPlayerItemSampleBufferOutput
- (nonnull instancetype)initWithConfiguration:(nullable AVPlayerItemSampleBufferOutputConfiguration *)configuration { Stop(__func__); }
- (nullable CMSampleBufferRef)copyNextSampleBuffer { Stop(__func__); }
- (void)setDelegate:(nullable id<AVPlayerItemSampleBufferOutputDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue { Stop(__func__); }
- (id<AVPlayerItemSampleBufferOutputDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)delegateQueue { Stop(__func__); }
@end

@implementation AVPlayerItemSampleBufferOutputAudioConfiguration
- (CMFormatDescriptionRef)requestedAudioFormat { Stop(__func__); }
- (void)setRequestedAudioFormat:(CMFormatDescriptionRef)value { Stop(__func__); }
@end

@implementation AVPlayerItemSampleBufferOutputConfiguration
@end

@implementation AVPlayerItemSegment
- (AVPlayerItemSegmentType)segmentType { Stop(__func__); }
- (CMTimeMapping)timeMapping { Stop(__func__); }
- (NSArray<NSValue *> *)loadedTimeRanges { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (AVPlayerInterstitialEvent *)interstitialEvent { Stop(__func__); }
@end

@implementation AVPlayerPlaybackCoordinator
- (AVPlayer *)player { Stop(__func__); }
- (id<AVPlayerPlaybackCoordinatorDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVPlayerPlaybackCoordinatorDelegate>)value { Stop(__func__); }
- (BOOL)coordinateUsingCoordinationMedium:(AVPlaybackCoordinationMedium * _Nullable)coordinationMedium error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (AVPlaybackCoordinationMedium *)playbackCoordinationMedium { Stop(__func__); }
@end

@implementation AVPlayerVideoOutput
- (nonnull instancetype)initWithSpecification:(nonnull AVVideoOutputSpecification *)specification { Stop(__func__); }
- (CMTaggedBufferGroupRef _Nullable)copyTaggedBufferGroupForHostTime:(CMTime)hostTime presentationTimeStamp:(CMTime * _Nullable)presentationTimeStampOut activeConfiguration:(AVPlayerVideoOutputConfiguration * _Nullable * _Nullable)activeConfigurationOut { Stop(__func__); }
@end

@implementation AVPlayerVideoOutputConfiguration
- (AVPlayerItem *)sourcePlayerItem { Stop(__func__); }
- (NSArray *)dataChannelDescriptions { Stop(__func__); }
- (CGAffineTransform)preferredTransform { Stop(__func__); }
- (CMTime)activationTime { Stop(__func__); }
@end

@implementation AVPortraitEffectsMatte
+ (nullable instancetype)portraitEffectsMatteFromDictionaryRepresentation:(nonnull NSDictionary *)imageSourceAuxDataInfoDictionary error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nonnull instancetype)portraitEffectsMatteByApplyingExifOrientation:(CGImagePropertyOrientation)exifOrientation { Stop(__func__); }
- (nullable instancetype)portraitEffectsMatteByReplacingPortraitEffectsMatteWithPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable NSDictionary *)dictionaryRepresentationForAuxiliaryDataType:(NSString * _Nullable * _Nullable)outAuxDataType { Stop(__func__); }
- (OSType)pixelFormatType { Stop(__func__); }
- (CVPixelBufferRef)mattingImage { Stop(__func__); }
@end

@implementation AVProVideoStorage
+ (AVProVideoStorage *)sharedStorage { Stop(__func__); }
+ (BOOL)isSupported { Stop(__func__); }
- (void)openSettings { Stop(__func__); }
- (NSInteger)initialCapacity { Stop(__func__); }
- (NSInteger)remainingCapacity { Stop(__func__); }
- (void)replenishCapacityWithCompletionHandler:(nullable void (^)(NSInteger, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSSet<AVProVideoStorageBusyReason> *)busyReasons { Stop(__func__); }
@end

@implementation AVRenderedCaptionImage
- (CVPixelBufferRef)pixelBuffer { Stop(__func__); }
- (CGPoint)position { Stop(__func__); }
@end

@implementation AVSampleBufferGenerator
- (nonnull instancetype)initWithAsset:(nonnull AVAsset *)asset timebase:(nullable CMTimebaseRef)timebase { Stop(__func__); }
- (nullable CMSampleBufferRef)createSampleBufferForRequest:(nonnull AVSampleBufferRequest *)request error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable CMSampleBufferRef)createSampleBufferForRequest:(nonnull AVSampleBufferRequest *)request { Stop(__func__); }
- (nonnull AVSampleBufferGeneratorBatch *)makeBatch { Stop(__func__); }
- (nullable CMSampleBufferRef)createSampleBufferForRequest:(nonnull AVSampleBufferRequest *)request addingToBatch:(nonnull AVSampleBufferGeneratorBatch *)batch error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (void)notifyOfDataReadyForSampleBuffer:(nonnull CMSampleBufferRef)sbuf completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation AVSampleBufferGeneratorBatch
- (void)makeDataReadyWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation AVSampleBufferRequest
- (nonnull instancetype)initWithStartCursor:(nonnull AVSampleCursor *)startCursor { Stop(__func__); }
- (AVSampleCursor *)startCursor { Stop(__func__); }
- (AVSampleBufferRequestDirection)direction { Stop(__func__); }
- (void)setDirection:(AVSampleBufferRequestDirection)value { Stop(__func__); }
- (AVSampleCursor *)limitCursor { Stop(__func__); }
- (void)setLimitCursor:(AVSampleCursor *)value { Stop(__func__); }
- (NSInteger)preferredMinSampleCount { Stop(__func__); }
- (void)setPreferredMinSampleCount:(NSInteger)value { Stop(__func__); }
- (NSInteger)maxSampleCount { Stop(__func__); }
- (void)setMaxSampleCount:(NSInteger)value { Stop(__func__); }
- (AVSampleBufferRequestMode)mode { Stop(__func__); }
- (void)setMode:(AVSampleBufferRequestMode)value { Stop(__func__); }
- (CMTime)overrideTime { Stop(__func__); }
- (void)setOverrideTime:(CMTime)value { Stop(__func__); }
@end

@implementation AVSampleCursor
- (int64_t)stepInDecodeOrderByCount:(int64_t)stepCount { Stop(__func__); }
- (int64_t)stepInPresentationOrderByCount:(int64_t)stepCount { Stop(__func__); }
- (CMTime)stepByDecodeTime:(CMTime)deltaDecodeTime wasPinned:(nullable BOOL *)outWasPinned { Stop(__func__); }
- (CMTime)stepByPresentationTime:(CMTime)deltaPresentationTime wasPinned:(nullable BOOL *)outWasPinned { Stop(__func__); }
- (CMTime)presentationTimeStamp { Stop(__func__); }
- (CMTime)decodeTimeStamp { Stop(__func__); }
- (NSComparisonResult)comparePositionInDecodeOrderWithPositionOfCursor:(nonnull AVSampleCursor *)cursor { Stop(__func__); }
- (BOOL)samplesWithEarlierDecodeTimeStampsMayHaveLaterPresentationTimeStampsThanCursor:(nonnull AVSampleCursor *)cursor { Stop(__func__); }
- (BOOL)samplesWithLaterDecodeTimeStampsMayHaveEarlierPresentationTimeStampsThanCursor:(nonnull AVSampleCursor *)cursor { Stop(__func__); }
- (CMTime)currentSampleDuration { Stop(__func__); }
- (nonnull CMFormatDescriptionRef)copyCurrentSampleFormatDescription { Stop(__func__); }
- (AVSampleCursorSyncInfo)currentSampleSyncInfo { Stop(__func__); }
- (AVSampleCursorDependencyInfo)currentSampleDependencyInfo { Stop(__func__); }
- (NSDictionary *)currentSampleDependencyAttachments { Stop(__func__); }
- (AVSampleCursorAudioDependencyInfo)currentSampleAudioDependencyInfo { Stop(__func__); }
- (NSInteger)samplesRequiredForDecoderRefresh { Stop(__func__); }
- (NSURL *)currentChunkStorageURL { Stop(__func__); }
- (AVSampleCursorStorageRange)currentChunkStorageRange { Stop(__func__); }
- (AVSampleCursorChunkInfo)currentChunkInfo { Stop(__func__); }
- (int64_t)currentSampleIndexInChunk { Stop(__func__); }
- (AVSampleCursorStorageRange)currentSampleStorageRange { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVSemanticSegmentationMatte
+ (nullable instancetype)semanticSegmentationMatteFromImageSourceAuxiliaryDataType:(nonnull CFStringRef)imageSourceAuxiliaryDataType dictionaryRepresentation:(nonnull NSDictionary *)imageSourceAuxiliaryDataInfoDictionary error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (AVSemanticSegmentationMatteType)matteType { Stop(__func__); }
- (nonnull instancetype)semanticSegmentationMatteByApplyingExifOrientation:(CGImagePropertyOrientation)exifOrientation { Stop(__func__); }
- (nullable instancetype)semanticSegmentationMatteByReplacingSemanticSegmentationMatteWithPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable NSDictionary *)dictionaryRepresentationForAuxiliaryDataType:(NSString * _Nullable * _Nullable)outAuxDataType { Stop(__func__); }
- (OSType)pixelFormatType { Stop(__func__); }
- (CVPixelBufferRef)mattingImage { Stop(__func__); }
@end

@implementation AVSpatialVideoConfiguration
- (NSArray<NSDictionary<NSString *,id> *> *)cameraCalibrationDataLensCollection { Stop(__func__); }
- (void)setCameraCalibrationDataLensCollection:(NSArray<NSDictionary<NSString *,id> *> *)value { Stop(__func__); }
- (NSNumber *)horizontalFieldOfView { Stop(__func__); }
- (void)setHorizontalFieldOfView:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)cameraSystemBaseline { Stop(__func__); }
- (void)setCameraSystemBaseline:(NSNumber *)value { Stop(__func__); }
- (NSNumber *)disparityAdjustment { Stop(__func__); }
- (void)setDisparityAdjustment:(NSNumber *)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithFormatDescription:(nonnull CMFormatDescriptionRef)formatDescription { Stop(__func__); }
@end

@implementation AVSynchronizedLayer
+ (nonnull AVSynchronizedLayer *)synchronizedLayerWithPlayerItem:(nonnull AVPlayerItem *)playerItem { Stop(__func__); }
- (AVPlayerItem *)playerItem { Stop(__func__); }
- (void)setPlayerItem:(AVPlayerItem *)value { Stop(__func__); }
@end

@implementation AVTextStyleRule
+ (nonnull id)propertyListForTextStyleRules:(nonnull NSArray<AVTextStyleRule *> *)textStyleRules { Stop(__func__); }
+ (nullable NSArray<AVTextStyleRule *> *)textStyleRulesFromPropertyList:(nonnull id)plist { Stop(__func__); }
+ (nullable AVTextStyleRule *)textStyleRuleWithTextMarkupAttributes:(nonnull NSDictionary<NSString *,id> *)textMarkupAttributes { Stop(__func__); }
+ (nullable AVTextStyleRule *)textStyleRuleWithTextMarkupAttributes:(nonnull NSDictionary<NSString *,id> *)textMarkupAttributes textSelector:(nullable NSString *)textSelector { Stop(__func__); }
- (nullable instancetype)initWithTextMarkupAttributes:(nonnull NSDictionary<NSString *,id> *)textMarkupAttributes { Stop(__func__); }
- (nullable instancetype)initWithTextMarkupAttributes:(nonnull NSDictionary<NSString *,id> *)textMarkupAttributes textSelector:(nullable NSString *)textSelector { Stop(__func__); }
- (NSDictionary<NSString *,id> *)textMarkupAttributes { Stop(__func__); }
- (NSString *)textSelector { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVVideoComposition
+ (nonnull AVVideoComposition *)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset { Stop(__func__); }
+ (void)videoCompositionWithPropertiesOfAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(AVVideoComposition * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (Class<AVVideoCompositing>)customVideoCompositorClass { Stop(__func__); }
- (CMTime)frameDuration { Stop(__func__); }
- (CMPersistentTrackID)sourceTrackIDForFrameTiming { Stop(__func__); }
- (CGSize)renderSize { Stop(__func__); }
- (float)renderScale { Stop(__func__); }
- (NSArray<id<AVVideoCompositionInstruction>> *)instructions { Stop(__func__); }
- (AVVideoCompositionCoreAnimationTool *)animationTool { Stop(__func__); }
- (NSArray<NSNumber *> *)sourceSampleDataTrackIDs { Stop(__func__); }
- (NSArray *)outputBufferDescription { Stop(__func__); }
- (NSArray<AVSpatialVideoConfiguration *> *)spatialVideoConfigurations { Stop(__func__); }
- (NSString *)colorPrimaries { Stop(__func__); }
- (NSString *)colorYCbCrMatrix { Stop(__func__); }
- (NSString *)colorTransferFunction { Stop(__func__); }
- (AVVideoCompositionPerFrameHDRDisplayMetadataPolicy)perFrameHDRDisplayMetadataPolicy { Stop(__func__); }
+ (nonnull AVVideoComposition *)videoCompositionWithAsset:(nonnull AVAsset *)asset applyingCIFiltersWithHandler:(nonnull void (^)(AVAsynchronousCIImageFilteringRequest * _Nonnull))applier { Stop(__func__); }
+ (void)videoCompositionWithAsset:(nonnull AVAsset *)asset applyingCIFiltersWithHandler:(nonnull void (^)(AVAsynchronousCIImageFilteringRequest * _Nonnull))applier completionHandler:(nonnull void (^)(AVVideoComposition * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)isValidForAsset:(nullable AVAsset *)asset timeRange:(CMTimeRange)timeRange validationDelegate:(nullable id<AVVideoCompositionValidationHandling>)validationDelegate { Stop(__func__); }
- (void)determineValidityForAsset:(nullable AVAsset *)asset timeRange:(CMTimeRange)timeRange validationDelegate:(nullable id<AVVideoCompositionValidationHandling>)validationDelegate completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)isValidForTracks:(nonnull NSArray<AVAssetTrack *> *)tracks assetDuration:(CMTime)duration timeRange:(CMTimeRange)timeRange validationDelegate:(nullable id<AVVideoCompositionValidationHandling>)validationDelegate { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVVideoCompositionCoreAnimationTool
+ (nonnull instancetype)videoCompositionCoreAnimationToolWithAdditionalLayer:(nonnull CALayer *)layer asTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
+ (nonnull instancetype)videoCompositionCoreAnimationToolWithPostProcessingAsVideoLayer:(nonnull CALayer *)videoLayer inLayer:(nonnull CALayer *)animationLayer { Stop(__func__); }
+ (nonnull instancetype)videoCompositionCoreAnimationToolWithPostProcessingAsVideoLayers:(nonnull NSArray<CALayer *> *)videoLayers inLayer:(nonnull CALayer *)animationLayer { Stop(__func__); }
@end

@implementation AVVideoCompositionInstruction
- (CMTimeRange)timeRange { Stop(__func__); }
- (CGColorRef)backgroundColor { Stop(__func__); }
- (NSArray<AVVideoCompositionLayerInstruction *> *)layerInstructions { Stop(__func__); }
- (BOOL)enablePostProcessing { Stop(__func__); }
- (NSArray<NSValue *> *)requiredSourceTrackIDs { Stop(__func__); }
- (CMPersistentTrackID)passthroughTrackID { Stop(__func__); }
- (NSArray<NSNumber *> *)requiredSourceSampleDataTrackIDs { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (BOOL)containsTweening { Stop(__func__); }
@end

@implementation AVVideoCompositionLayerInstruction
- (CMPersistentTrackID)trackID { Stop(__func__); }
- (BOOL)getTransformRampForTime:(CMTime)time startTransform:(nullable CGAffineTransform *)startTransform endTransform:(nullable CGAffineTransform *)endTransform timeRange:(nullable CMTimeRange *)timeRange { Stop(__func__); }
- (BOOL)getOpacityRampForTime:(CMTime)time startOpacity:(nullable float *)startOpacity endOpacity:(nullable float *)endOpacity timeRange:(nullable CMTimeRange *)timeRange { Stop(__func__); }
- (BOOL)getCropRectangleRampForTime:(CMTime)time startCropRectangle:(nullable CGRect *)startCropRectangle endCropRectangle:(nullable CGRect *)endCropRectangle timeRange:(nullable CMTimeRange *)timeRange { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVVideoCompositionRenderContext
- (CGSize)size { Stop(__func__); }
- (CGAffineTransform)renderTransform { Stop(__func__); }
- (float)renderScale { Stop(__func__); }
- (AVPixelAspectRatio)pixelAspectRatio { Stop(__func__); }
- (AVEdgeWidths)edgeWidths { Stop(__func__); }
- (BOOL)highQualityRendering { Stop(__func__); }
- (AVVideoComposition *)videoComposition { Stop(__func__); }
- (nullable CVPixelBufferRef)newPixelBuffer { Stop(__func__); }
@end

@implementation AVVideoCompositionRenderHint
- (CMTime)startCompositionTime { Stop(__func__); }
- (CMTime)endCompositionTime { Stop(__func__); }
@end

@implementation AVVideoOutputSpecification
- (nonnull instancetype)initWithTagCollections:(nonnull NSArray *)tagCollections { Stop(__func__); }
- (void)setOutputPixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)pixelBufferAttributes forTagCollection:(nonnull CMTagCollectionRef)tagCollection { Stop(__func__); }
- (void)setOutputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings forTagCollection:(nonnull CMTagCollectionRef)tagCollection { Stop(__func__); }
- (NSArray *)preferredTagCollections { Stop(__func__); }
- (NSDictionary<NSString *,id> *)defaultPixelBufferAttributes { Stop(__func__); }
- (void)setDefaultPixelBufferAttributes:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (NSDictionary<NSString *,id> *)defaultOutputSettings { Stop(__func__); }
- (void)setDefaultOutputSettings:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVZoomRange
- (CGFloat)minZoomFactor { Stop(__func__); }
- (CGFloat)maxZoomFactor { Stop(__func__); }
- (BOOL)containsZoomFactor:(CGFloat)zoomFactor { Stop(__func__); }
@end

