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
CGRect AVMakeRectWithAspectRatioInsideRect(CGSize aspectRatio, CGRect boundingRect) { Stop(__func__); }
BOOL AVSampleBufferAttachContentKey(CMSampleBufferRef _Nonnull sbuf, AVContentKey * _Nonnull contentKey, NSError * _Nullable * _Nullable outError) { Stop(__func__); }
OSStatus CMTagCollectionCreateWithVideoOutputPreset(CFAllocatorRef _Nullable allocator, CMTagCollectionVideoOutputPreset preset, CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) { Stop(__func__); }

@implementation AVAggregateAssetDownloadTask
- (AVURLAsset *)URLAsset { Stop(__func__); }
- (NSURLRequest *)originalRequest { Stop(__func__); }
- (NSURLRequest *)currentRequest { Stop(__func__); }
- (NSURLResponse *)response { Stop(__func__); }
@end

@implementation AVAsset
+ (nonnull instancetype)assetWithURL:(nonnull NSURL *)URL { Stop(__func__); }
- (CMTime)duration { Stop(__func__); }
- (float)preferredRate { Stop(__func__); }
- (float)preferredVolume { Stop(__func__); }
- (CGAffineTransform)preferredTransform { Stop(__func__); }
- (CGSize)naturalSize { Stop(__func__); }
- (CMTime)minimumTimeOffsetFromLive { Stop(__func__); }
- (NSArray<NSURL *> *)constituentFileURLs { Stop(__func__); }
- (BOOL)providesPreciseDurationAndTiming { Stop(__func__); }
- (void)cancelLoading { Stop(__func__); }
- (AVAssetReferenceRestrictions)referenceRestrictions { Stop(__func__); }
- (NSArray<AVAssetTrack *> *)tracks { Stop(__func__); }
- (nullable AVAssetTrack *)trackWithTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVAssetTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVAssetTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVAssetTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSArray<AVAssetTrackGroup *> *)trackGroups { Stop(__func__); }
- (AVMetadataItem *)creationDate { Stop(__func__); }
- (NSString *)lyrics { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)commonMetadata { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)metadata { Stop(__func__); }
- (NSArray<AVMetadataFormat> *)availableMetadataFormats { Stop(__func__); }
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format { Stop(__func__); }
- (void)loadMetadataForFormat:(nonnull AVMetadataFormat)format completionHandler:(nonnull void (^)(NSArray<AVMetadataItem *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSArray<NSLocale *> *)availableChapterLocales { Stop(__func__); }
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsWithTitleLocale:(nonnull NSLocale *)locale containingItemsWithCommonKeys:(nullable NSArray<AVMetadataKey> *)commonKeys { Stop(__func__); }
- (void)loadChapterMetadataGroupsWithTitleLocale:(nonnull NSLocale *)locale containingItemsWithCommonKeys:(nonnull NSArray<AVMetadataKey> *)commonKeys completionHandler:(nonnull void (^)(NSArray<AVTimedMetadataGroup *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsBestMatchingPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages { Stop(__func__); }
- (void)loadChapterMetadataGroupsBestMatchingPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages completionHandler:(nonnull void (^)(NSArray<AVTimedMetadataGroup *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSArray<AVMediaCharacteristic> *)availableMediaCharacteristicsWithMediaSelectionOptions { Stop(__func__); }
- (nullable AVMediaSelectionGroup *)mediaSelectionGroupForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (void)loadMediaSelectionGroupForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(AVMediaSelectionGroup * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (AVMediaSelection *)preferredMediaSelection { Stop(__func__); }
- (NSArray<AVMediaSelection *> *)allMediaSelections { Stop(__func__); }
- (BOOL)hasProtectedContent { Stop(__func__); }
- (BOOL)canContainFragments { Stop(__func__); }
- (BOOL)containsFragments { Stop(__func__); }
- (CMTime)overallDurationHint { Stop(__func__); }
- (BOOL)isPlayable { Stop(__func__); }
- (BOOL)isExportable { Stop(__func__); }
- (BOOL)isReadable { Stop(__func__); }
- (BOOL)isComposable { Stop(__func__); }
- (BOOL)isCompatibleWithAirPlayVideo { Stop(__func__); }
- (CMPersistentTrackID)unusedTrackID { Stop(__func__); }
- (void)findUnusedTrackIDWithCompletionHandler:(nonnull void (^)(CMPersistentTrackID, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (AVKeyValueStatus)statusOfValueForKey:(nonnull NSString *)key error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)loadValuesAsynchronouslyForKeys:(nonnull NSArray<NSString *> *)keys completionHandler:(nullable void (^)(void))handler { Stop(__func__); }
@end

@implementation AVAssetCache
- (BOOL)isPlayableOffline { Stop(__func__); }
- (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (nonnull NSDictionary<AVMediaPresentationSelector *,NSArray<AVMediaPresentationSetting *> *> *)mediaPresentationSettingsForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (nonnull NSArray<NSString *> *)mediaPresentationLanguagesForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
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

@implementation AVAssetExportSession
+ (nullable instancetype)exportSessionWithAsset:(nonnull AVAsset *)asset presetName:(nonnull NSString *)presetName { Stop(__func__); }
- (nullable instancetype)initWithAsset:(nonnull AVAsset *)asset presetName:(nonnull NSString *)presetName { Stop(__func__); }
- (NSString *)presetName { Stop(__func__); }
- (AVAsset *)asset { Stop(__func__); }
- (AVFileType)outputFileType { Stop(__func__); }
- (void)setOutputFileType:(AVFileType)value { Stop(__func__); }
- (NSURL *)outputURL { Stop(__func__); }
- (void)setOutputURL:(NSURL *)value { Stop(__func__); }
- (BOOL)shouldOptimizeForNetworkUse { Stop(__func__); }
- (void)setShouldOptimizeForNetworkUse:(BOOL)value { Stop(__func__); }
- (BOOL)allowsParallelizedExport { Stop(__func__); }
- (void)setAllowsParallelizedExport:(BOOL)value { Stop(__func__); }
- (AVAssetExportSessionStatus)status { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (void)exportAsynchronouslyWithCompletionHandler:(nonnull void (^)(void))handler { Stop(__func__); }
- (float)progress { Stop(__func__); }
- (void)cancelExport { Stop(__func__); }
+ (nonnull NSArray<NSString *> *)allExportPresets { Stop(__func__); }
+ (nonnull NSArray<NSString *> *)exportPresetsCompatibleWithAsset:(nonnull AVAsset *)asset { Stop(__func__); }
+ (void)determineCompatibilityOfExportPreset:(nonnull NSString *)presetName withAsset:(nonnull AVAsset *)asset outputFileType:(nullable AVFileType)outputFileType completionHandler:(nonnull void (^)(BOOL))handler { Stop(__func__); }
- (NSArray<AVFileType> *)supportedFileTypes { Stop(__func__); }
- (void)determineCompatibleFileTypesWithCompletionHandler:(nonnull void (^)(NSArray<AVFileType> * _Nonnull))handler { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (void)setTimeRange:(CMTimeRange)value { Stop(__func__); }
- (CMTime)maxDuration { Stop(__func__); }
- (long long)estimatedOutputFileLength { Stop(__func__); }
- (long long)fileLengthLimit { Stop(__func__); }
- (void)setFileLengthLimit:(long long)value { Stop(__func__); }
- (void)estimateMaximumDurationWithCompletionHandler:(nonnull void (^)(CMTime, NSError * _Nullable))handler { Stop(__func__); }
- (void)estimateOutputFileLengthWithCompletionHandler:(nonnull void (^)(int64_t, NSError * _Nullable))handler { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)metadata { Stop(__func__); }
- (void)setMetadata:(NSArray<AVMetadataItem *> *)value { Stop(__func__); }
- (AVMetadataItemFilter *)metadataItemFilter { Stop(__func__); }
- (void)setMetadataItemFilter:(AVMetadataItemFilter *)value { Stop(__func__); }
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { Stop(__func__); }
- (void)setAudioTimePitchAlgorithm:(AVAudioTimePitchAlgorithm)value { Stop(__func__); }
- (AVAudioMix *)audioMix { Stop(__func__); }
- (void)setAudioMix:(AVAudioMix *)value { Stop(__func__); }
- (AVVideoComposition *)videoComposition { Stop(__func__); }
- (void)setVideoComposition:(AVVideoComposition *)value { Stop(__func__); }
- (id<AVVideoCompositing>)customVideoCompositor { Stop(__func__); }
- (AVAssetTrackGroupOutputHandling)audioTrackGroupHandling { Stop(__func__); }
- (void)setAudioTrackGroupHandling:(AVAssetTrackGroupOutputHandling)value { Stop(__func__); }
- (BOOL)canPerformMultiplePassesOverSourceMediaData { Stop(__func__); }
- (void)setCanPerformMultiplePassesOverSourceMediaData:(BOOL)value { Stop(__func__); }
- (NSURL *)directoryForTemporaryFiles { Stop(__func__); }
- (void)setDirectoryForTemporaryFiles:(NSURL *)value { Stop(__func__); }
- (void)configureForResumableExportWithCompletionHandler:(nonnull void (^)(AVAssetExportSessionResumptionState * _Nonnull))handler { Stop(__func__); }
@end

@implementation AVAssetExportSessionResumptionState
- (BOOL)isResumptionConfigured { Stop(__func__); }
- (BOOL)isResumingFromPreviousState { Stop(__func__); }
- (AVAssetExportSessionResumptionFailureReason)configurationFailureReason { Stop(__func__); }
@end

@implementation AVAssetImageGenerator
- (AVAsset *)asset { Stop(__func__); }
- (BOOL)appliesPreferredTrackTransform { Stop(__func__); }
- (void)setAppliesPreferredTrackTransform:(BOOL)value { Stop(__func__); }
- (CGSize)maximumSize { Stop(__func__); }
- (void)setMaximumSize:(CGSize)value { Stop(__func__); }
- (AVAssetImageGeneratorApertureMode)apertureMode { Stop(__func__); }
- (void)setApertureMode:(AVAssetImageGeneratorApertureMode)value { Stop(__func__); }
- (AVAssetImageGeneratorDynamicRangePolicy)dynamicRangePolicy { Stop(__func__); }
- (void)setDynamicRangePolicy:(AVAssetImageGeneratorDynamicRangePolicy)value { Stop(__func__); }
- (AVVideoComposition *)videoComposition { Stop(__func__); }
- (void)setVideoComposition:(AVVideoComposition *)value { Stop(__func__); }
- (id<AVVideoCompositing>)customVideoCompositor { Stop(__func__); }
- (CMTime)requestedTimeToleranceBefore { Stop(__func__); }
- (void)setRequestedTimeToleranceBefore:(CMTime)value { Stop(__func__); }
- (CMTime)requestedTimeToleranceAfter { Stop(__func__); }
- (void)setRequestedTimeToleranceAfter:(CMTime)value { Stop(__func__); }
+ (nonnull instancetype)assetImageGeneratorWithAsset:(nonnull AVAsset *)asset { Stop(__func__); }
- (nonnull instancetype)initWithAsset:(nonnull AVAsset *)asset { Stop(__func__); }
- (nullable CGImageRef)copyCGImageAtTime:(CMTime)requestedTime actualTime:(nullable CMTime *)actualTime error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)generateCGImagesAsynchronouslyForTimes:(nonnull NSArray<NSValue *> *)requestedTimes completionHandler:(nonnull AVAssetImageGeneratorCompletionHandler)handler { Stop(__func__); }
- (void)generateCGImageAsynchronouslyForTime:(CMTime)requestedTime completionHandler:(nonnull void (^)(CGImageRef _Nullable, CMTime, NSError * _Nullable))handler { Stop(__func__); }
- (void)cancelAllCGImageGeneration { Stop(__func__); }
@end

@implementation AVAssetPlaybackAssistant
+ (nonnull instancetype)assetPlaybackAssistantWithAsset:(nonnull AVAsset *)asset { Stop(__func__); }
- (void)loadPlaybackConfigurationOptionsWithCompletionHandler:(nonnull void (^)(NSArray<AVAssetPlaybackConfigurationOption> * _Nonnull))completionHandler { Stop(__func__); }
@end

@implementation AVAssetReader
+ (nullable instancetype)assetReaderWithAsset:(nonnull AVAsset *)asset error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithAsset:(nonnull AVAsset *)asset error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (AVAsset *)asset { Stop(__func__); }
- (AVAssetReaderStatus)status { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (void)setTimeRange:(CMTimeRange)value { Stop(__func__); }
- (NSArray<AVAssetReaderOutput *> *)outputs { Stop(__func__); }
- (BOOL)canAddOutput:(nonnull AVAssetReaderOutput *)output { Stop(__func__); }
- (void)addOutput:(nonnull AVAssetReaderOutput *)output { Stop(__func__); }
- (BOOL)startReading { Stop(__func__); }
- (void)cancelReading { Stop(__func__); }
@end

@implementation AVAssetReaderAudioMixOutput
+ (nonnull instancetype)assetReaderAudioMixOutputWithAudioTracks:(nonnull NSArray<AVAssetTrack *> *)audioTracks audioSettings:(nullable NSDictionary<NSString *,id> *)audioSettings { Stop(__func__); }
- (nonnull instancetype)initWithAudioTracks:(nonnull NSArray<AVAssetTrack *> *)audioTracks audioSettings:(nullable NSDictionary<NSString *,id> *)audioSettings { Stop(__func__); }
- (NSArray<AVAssetTrack *> *)audioTracks { Stop(__func__); }
- (NSDictionary<NSString *,id> *)audioSettings { Stop(__func__); }
- (AVAudioMix *)audioMix { Stop(__func__); }
- (void)setAudioMix:(AVAudioMix *)value { Stop(__func__); }
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { Stop(__func__); }
- (void)setAudioTimePitchAlgorithm:(AVAudioTimePitchAlgorithm)value { Stop(__func__); }
@end

@implementation AVAssetReaderOutput
- (AVMediaType)mediaType { Stop(__func__); }
- (BOOL)alwaysCopiesSampleData { Stop(__func__); }
- (void)setAlwaysCopiesSampleData:(BOOL)value { Stop(__func__); }
- (nullable CMSampleBufferRef)copyNextSampleBuffer { Stop(__func__); }
- (BOOL)supportsRandomAccess { Stop(__func__); }
- (void)setSupportsRandomAccess:(BOOL)value { Stop(__func__); }
- (void)resetForReadingTimeRanges:(nonnull NSArray<NSValue *> *)timeRanges { Stop(__func__); }
- (void)markConfigurationAsFinal { Stop(__func__); }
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

@implementation AVAssetReaderTrackOutput
+ (nonnull instancetype)assetReaderTrackOutputWithTrack:(nonnull AVAssetTrack *)track outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings { Stop(__func__); }
- (nonnull instancetype)initWithTrack:(nonnull AVAssetTrack *)track outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings { Stop(__func__); }
- (AVAssetTrack *)track { Stop(__func__); }
- (NSDictionary<NSString *,id> *)outputSettings { Stop(__func__); }
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { Stop(__func__); }
- (void)setAudioTimePitchAlgorithm:(AVAudioTimePitchAlgorithm)value { Stop(__func__); }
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

@implementation AVAssetResourceLoader
- (void)setDelegate:(nullable id<AVAssetResourceLoaderDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue { Stop(__func__); }
- (id<AVAssetResourceLoaderDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)delegateQueue { Stop(__func__); }
- (BOOL)preloadsEligibleContentKeys { Stop(__func__); }
- (void)setPreloadsEligibleContentKeys:(BOOL)value { Stop(__func__); }
- (BOOL)sendsCommonMediaClientDataAsHTTPHeaders { Stop(__func__); }
- (void)setSendsCommonMediaClientDataAsHTTPHeaders:(BOOL)value { Stop(__func__); }
@end

@implementation AVAssetResourceLoadingContentInformationRequest
- (NSString *)contentType { Stop(__func__); }
- (void)setContentType:(NSString *)value { Stop(__func__); }
- (NSArray<NSString *> *)allowedContentTypes { Stop(__func__); }
- (long long)contentLength { Stop(__func__); }
- (void)setContentLength:(long long)value { Stop(__func__); }
- (BOOL)isByteRangeAccessSupported { Stop(__func__); }
- (void)setByteRangeAccessSupported:(BOOL)value { Stop(__func__); }
- (NSDate *)renewalDate { Stop(__func__); }
- (void)setRenewalDate:(NSDate *)value { Stop(__func__); }
- (BOOL)isEntireLengthAvailableOnDemand { Stop(__func__); }
- (void)setEntireLengthAvailableOnDemand:(BOOL)value { Stop(__func__); }
@end

@implementation AVAssetResourceLoadingDataRequest
- (long long)requestedOffset { Stop(__func__); }
- (NSInteger)requestedLength { Stop(__func__); }
- (BOOL)requestsAllDataToEndOfResource { Stop(__func__); }
- (long long)currentOffset { Stop(__func__); }
- (void)respondWithData:(nonnull NSData *)data { Stop(__func__); }
@end

@implementation AVAssetResourceLoadingRequest
- (NSURLRequest *)request { Stop(__func__); }
- (BOOL)isFinished { Stop(__func__); }
- (BOOL)isCancelled { Stop(__func__); }
- (AVAssetResourceLoadingContentInformationRequest *)contentInformationRequest { Stop(__func__); }
- (AVAssetResourceLoadingDataRequest *)dataRequest { Stop(__func__); }
- (NSURLResponse *)response { Stop(__func__); }
- (void)setResponse:(NSURLResponse *)value { Stop(__func__); }
- (NSURLRequest *)redirect { Stop(__func__); }
- (void)setRedirect:(NSURLRequest *)value { Stop(__func__); }
- (AVAssetResourceLoadingRequestor *)requestor { Stop(__func__); }
- (void)finishLoading { Stop(__func__); }
- (void)finishLoadingWithError:(nullable NSError *)error { Stop(__func__); }
- (nullable NSData *)streamingContentKeyRequestDataForApp:(nonnull NSData *)appIdentifier contentIdentifier:(nonnull NSData *)contentIdentifier options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable NSData *)persistentContentKeyFromKeyVendorResponse:(nonnull NSData *)keyVendorResponse options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)finishLoadingWithResponse:(nullable NSURLResponse *)response data:(nullable NSData *)data redirect:(nullable NSURLRequest *)redirect { Stop(__func__); }
@end

@implementation AVAssetResourceLoadingRequestor
- (BOOL)providesExpiredSessionReports { Stop(__func__); }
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

@implementation AVAssetTrack
- (AVAsset *)asset { Stop(__func__); }
- (CMPersistentTrackID)trackID { Stop(__func__); }
- (AVMediaType)mediaType { Stop(__func__); }
- (NSArray *)formatDescriptions { Stop(__func__); }
- (BOOL)isPlayable { Stop(__func__); }
- (BOOL)isDecodable { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (BOOL)isSelfContained { Stop(__func__); }
- (long long)totalSampleDataLength { Stop(__func__); }
- (BOOL)hasMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (CMTimeScale)naturalTimeScale { Stop(__func__); }
- (float)estimatedDataRate { Stop(__func__); }
- (NSString *)languageCode { Stop(__func__); }
- (NSString *)extendedLanguageTag { Stop(__func__); }
- (CGSize)naturalSize { Stop(__func__); }
- (CGAffineTransform)preferredTransform { Stop(__func__); }
- (float)preferredVolume { Stop(__func__); }
- (BOOL)hasAudioSampleDependencies { Stop(__func__); }
- (float)nominalFrameRate { Stop(__func__); }
- (CMTime)minFrameDuration { Stop(__func__); }
- (BOOL)requiresFrameReordering { Stop(__func__); }
- (NSArray<AVAssetTrackSegment *> *)segments { Stop(__func__); }
- (nullable AVAssetTrackSegment *)segmentForTrackTime:(CMTime)trackTime { Stop(__func__); }
- (void)loadSegmentForTrackTime:(CMTime)trackTime completionHandler:(nonnull void (^)(AVAssetTrackSegment * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (CMTime)samplePresentationTimeForTrackTime:(CMTime)trackTime { Stop(__func__); }
- (void)loadSamplePresentationTimeForTrackTime:(CMTime)trackTime completionHandler:(nonnull void (^)(CMTime, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)commonMetadata { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)metadata { Stop(__func__); }
- (NSArray<AVMetadataFormat> *)availableMetadataFormats { Stop(__func__); }
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format { Stop(__func__); }
- (void)loadMetadataForFormat:(nonnull AVMetadataFormat)format completionHandler:(nonnull void (^)(NSArray<AVMetadataItem *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSArray<AVTrackAssociationType> *)availableTrackAssociationTypes { Stop(__func__); }
- (nonnull NSArray<AVAssetTrack *> *)associatedTracksOfType:(nonnull AVTrackAssociationType)trackAssociationType { Stop(__func__); }
- (void)loadAssociatedTracksOfType:(nonnull AVTrackAssociationType)trackAssociationType completionHandler:(nonnull void (^)(NSArray<AVAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)canProvideSampleCursors { Stop(__func__); }
- (nullable AVSampleCursor *)makeSampleCursorWithPresentationTimeStamp:(CMTime)presentationTimeStamp { Stop(__func__); }
- (nullable AVSampleCursor *)makeSampleCursorAtFirstSampleInDecodeOrder { Stop(__func__); }
- (nullable AVSampleCursor *)makeSampleCursorAtLastSampleInDecodeOrder { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (AVKeyValueStatus)statusOfValueForKey:(nonnull NSString *)key error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)loadValuesAsynchronouslyForKeys:(nonnull NSArray<NSString *> *)keys completionHandler:(nullable void (^)(void))handler { Stop(__func__); }
@end

@implementation AVAssetTrackGroup
- (NSArray<NSNumber *> *)trackIDs { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVAssetTrackPlan
- (CMPersistentTrackID)assemblyTrackID { Stop(__func__); }
- (AVMediaType)mediaType { Stop(__func__); }
- (NSArray<AVPlannedSegmentConfiguration *> *)segmentConfigurations { Stop(__func__); }
- (nonnull instancetype)initWithMediaType:(nonnull AVMediaType)mediaType segmentConfigurations:(nonnull NSArray<AVPlannedSegmentConfiguration *> *)segmentConfigurations assemblyTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
@end

@implementation AVAssetTrackSegment
- (CMTimeMapping)timeMapping { Stop(__func__); }
- (BOOL)isEmpty { Stop(__func__); }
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

@implementation AVAssetWriter
+ (nullable instancetype)assetWriterWithURL:(nonnull NSURL *)outputURL fileType:(nonnull AVFileType)outputFileType error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithURL:(nonnull NSURL *)outputURL fileType:(nonnull AVFileType)outputFileType error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nonnull instancetype)initWithContentType:(nonnull UTType *)outputContentType { Stop(__func__); }
- (NSURL *)outputURL { Stop(__func__); }
- (AVFileType)outputFileType { Stop(__func__); }
- (NSArray<AVMediaType> *)availableMediaTypes { Stop(__func__); }
- (AVAssetWriterStatus)status { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)metadata { Stop(__func__); }
- (void)setMetadata:(NSArray<AVMetadataItem *> *)value { Stop(__func__); }
- (BOOL)shouldOptimizeForNetworkUse { Stop(__func__); }
- (void)setShouldOptimizeForNetworkUse:(BOOL)value { Stop(__func__); }
- (NSURL *)directoryForTemporaryFiles { Stop(__func__); }
- (void)setDirectoryForTemporaryFiles:(NSURL *)value { Stop(__func__); }
- (NSArray<AVAssetWriterInput *> *)inputs { Stop(__func__); }
- (BOOL)canApplyOutputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings forMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
- (BOOL)canAddInput:(nonnull AVAssetWriterInput *)input { Stop(__func__); }
- (void)addInput:(nonnull AVAssetWriterInput *)input { Stop(__func__); }
- (BOOL)startWriting { Stop(__func__); }
- (void)startSessionAtSourceTime:(CMTime)startTime { Stop(__func__); }
- (void)endSessionAtSourceTime:(CMTime)endTime { Stop(__func__); }
- (void)cancelWriting { Stop(__func__); }
- (BOOL)finishWriting { Stop(__func__); }
- (void)finishWritingWithCompletionHandler:(nonnull void (^)(void))handler { Stop(__func__); }
- (CMTime)movieFragmentInterval { Stop(__func__); }
- (void)setMovieFragmentInterval:(CMTime)value { Stop(__func__); }
- (CMTime)initialMovieFragmentInterval { Stop(__func__); }
- (void)setInitialMovieFragmentInterval:(CMTime)value { Stop(__func__); }
- (NSInteger)initialMovieFragmentSequenceNumber { Stop(__func__); }
- (void)setInitialMovieFragmentSequenceNumber:(NSInteger)value { Stop(__func__); }
- (BOOL)producesCombinableFragments { Stop(__func__); }
- (void)setProducesCombinableFragments:(BOOL)value { Stop(__func__); }
- (CMTime)overallDurationHint { Stop(__func__); }
- (void)setOverallDurationHint:(CMTime)value { Stop(__func__); }
- (CMTimeScale)movieTimeScale { Stop(__func__); }
- (void)setMovieTimeScale:(CMTimeScale)value { Stop(__func__); }
- (BOOL)canAddInputGroup:(nonnull AVAssetWriterInputGroup *)inputGroup { Stop(__func__); }
- (void)addInputGroup:(nonnull AVAssetWriterInputGroup *)inputGroup { Stop(__func__); }
- (NSArray<AVAssetWriterInputGroup *> *)inputGroups { Stop(__func__); }
- (CMTime)preferredOutputSegmentInterval { Stop(__func__); }
- (void)setPreferredOutputSegmentInterval:(CMTime)value { Stop(__func__); }
- (CMTime)initialSegmentStartTime { Stop(__func__); }
- (void)setInitialSegmentStartTime:(CMTime)value { Stop(__func__); }
- (AVFileTypeProfile)outputFileTypeProfile { Stop(__func__); }
- (void)setOutputFileTypeProfile:(AVFileTypeProfile)value { Stop(__func__); }
- (id<AVAssetWriterDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVAssetWriterDelegate>)value { Stop(__func__); }
- (void)flushSegment { Stop(__func__); }
- (BOOL)isProVideoStorageSupported { Stop(__func__); }
- (BOOL)usesProVideoStorage { Stop(__func__); }
- (void)setUsesProVideoStorage:(BOOL)value { Stop(__func__); }
@end

@implementation AVAssetWriterInput
+ (nonnull instancetype)assetWriterInputWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings { Stop(__func__); }
+ (nonnull instancetype)assetWriterInputWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings sourceFormatHint:(nullable CMFormatDescriptionRef)sourceFormatHint { Stop(__func__); }
- (nonnull instancetype)initWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings { Stop(__func__); }
- (nonnull instancetype)initWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings sourceFormatHint:(nullable CMFormatDescriptionRef)sourceFormatHint { Stop(__func__); }
- (AVMediaType)mediaType { Stop(__func__); }
- (NSDictionary<NSString *,id> *)outputSettings { Stop(__func__); }
- (CMFormatDescriptionRef)sourceFormatHint { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)metadata { Stop(__func__); }
- (void)setMetadata:(NSArray<AVMetadataItem *> *)value { Stop(__func__); }
- (BOOL)isReadyForMoreMediaData { Stop(__func__); }
- (BOOL)expectsMediaDataInRealTime { Stop(__func__); }
- (void)setExpectsMediaDataInRealTime:(BOOL)value { Stop(__func__); }
- (void)requestMediaDataWhenReadyOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block { Stop(__func__); }
- (BOOL)appendSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer { Stop(__func__); }
- (void)markAsFinished { Stop(__func__); }
- (NSString *)languageCode { Stop(__func__); }
- (void)setLanguageCode:(NSString *)value { Stop(__func__); }
- (NSString *)extendedLanguageTag { Stop(__func__); }
- (void)setExtendedLanguageTag:(NSString *)value { Stop(__func__); }
- (CGSize)naturalSize { Stop(__func__); }
- (void)setNaturalSize:(CGSize)value { Stop(__func__); }
- (CGAffineTransform)transform { Stop(__func__); }
- (void)setTransform:(CGAffineTransform)value { Stop(__func__); }
- (float)preferredVolume { Stop(__func__); }
- (void)setPreferredVolume:(float)value { Stop(__func__); }
- (BOOL)marksOutputTrackAsEnabled { Stop(__func__); }
- (void)setMarksOutputTrackAsEnabled:(BOOL)value { Stop(__func__); }
- (CMTimeScale)mediaTimeScale { Stop(__func__); }
- (void)setMediaTimeScale:(CMTimeScale)value { Stop(__func__); }
- (CMTime)preferredMediaChunkDuration { Stop(__func__); }
- (void)setPreferredMediaChunkDuration:(CMTime)value { Stop(__func__); }
- (NSInteger)preferredMediaChunkAlignment { Stop(__func__); }
- (void)setPreferredMediaChunkAlignment:(NSInteger)value { Stop(__func__); }
- (NSURL *)sampleReferenceBaseURL { Stop(__func__); }
- (void)setSampleReferenceBaseURL:(NSURL *)value { Stop(__func__); }
- (AVAssetWriterInputMediaDataLocation)mediaDataLocation { Stop(__func__); }
- (void)setMediaDataLocation:(AVAssetWriterInputMediaDataLocation)value { Stop(__func__); }
- (BOOL)canAddTrackAssociationWithTrackOfInput:(nonnull AVAssetWriterInput *)input type:(nonnull NSString *)trackAssociationType { Stop(__func__); }
- (void)addTrackAssociationWithTrackOfInput:(nonnull AVAssetWriterInput *)input type:(nonnull NSString *)trackAssociationType { Stop(__func__); }
- (BOOL)performsMultiPassEncodingIfSupported { Stop(__func__); }
- (void)setPerformsMultiPassEncodingIfSupported:(BOOL)value { Stop(__func__); }
- (BOOL)canPerformMultiplePasses { Stop(__func__); }
- (AVAssetWriterInputPassDescription *)currentPassDescription { Stop(__func__); }
- (void)respondToEachPassDescriptionOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull dispatch_block_t)block { Stop(__func__); }
- (void)markCurrentPassAsFinished { Stop(__func__); }
@end

@implementation AVAssetWriterInputCaptionAdaptor
+ (nonnull instancetype)assetWriterInputCaptionAdaptorWithAssetWriterInput:(nonnull AVAssetWriterInput *)input { Stop(__func__); }
- (nonnull instancetype)initWithAssetWriterInput:(nonnull AVAssetWriterInput *)input { Stop(__func__); }
- (AVAssetWriterInput *)assetWriterInput { Stop(__func__); }
- (BOOL)appendCaption:(nonnull AVCaption *)caption { Stop(__func__); }
- (BOOL)appendCaptionGroup:(nonnull AVCaptionGroup *)captionGroup { Stop(__func__); }
@end

@implementation AVAssetWriterInputGroup
+ (nonnull instancetype)assetWriterInputGroupWithInputs:(nonnull NSArray<AVAssetWriterInput *> *)inputs defaultInput:(nullable AVAssetWriterInput *)defaultInput { Stop(__func__); }
- (nonnull instancetype)initWithInputs:(nonnull NSArray<AVAssetWriterInput *> *)inputs defaultInput:(nullable AVAssetWriterInput *)defaultInput { Stop(__func__); }
- (NSArray<AVAssetWriterInput *> *)inputs { Stop(__func__); }
- (AVAssetWriterInput *)defaultInput { Stop(__func__); }
@end

@implementation AVAssetWriterInputMetadataAdaptor
+ (nonnull instancetype)assetWriterInputMetadataAdaptorWithAssetWriterInput:(nonnull AVAssetWriterInput *)input { Stop(__func__); }
- (nonnull instancetype)initWithAssetWriterInput:(nonnull AVAssetWriterInput *)input { Stop(__func__); }
- (AVAssetWriterInput *)assetWriterInput { Stop(__func__); }
- (BOOL)appendTimedMetadataGroup:(nonnull AVTimedMetadataGroup *)timedMetadataGroup { Stop(__func__); }
@end

@implementation AVAssetWriterInputPassDescription
- (NSArray<NSValue *> *)sourceTimeRanges { Stop(__func__); }
@end

@implementation AVAssetWriterInputPixelBufferAdaptor
+ (nonnull instancetype)assetWriterInputPixelBufferAdaptorWithAssetWriterInput:(nonnull AVAssetWriterInput *)input sourcePixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)sourcePixelBufferAttributes { Stop(__func__); }
- (nonnull instancetype)initWithAssetWriterInput:(nonnull AVAssetWriterInput *)input sourcePixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)sourcePixelBufferAttributes { Stop(__func__); }
- (AVAssetWriterInput *)assetWriterInput { Stop(__func__); }
- (NSDictionary<NSString *,id> *)sourcePixelBufferAttributes { Stop(__func__); }
- (CVPixelBufferPoolRef)pixelBufferPool { Stop(__func__); }
- (BOOL)appendPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer withPresentationTime:(CMTime)presentationTime { Stop(__func__); }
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

@implementation AVAudioMix
- (NSArray<AVAudioMixInputParameters *> *)inputParameters { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVAudioMixInputParameters
- (CMPersistentTrackID)trackID { Stop(__func__); }
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { Stop(__func__); }
- (MTAudioProcessingTapRef)audioTapProcessor { Stop(__func__); }
- (BOOL)getVolumeRampForTime:(CMTime)time startVolume:(nullable float *)startVolume endVolume:(nullable float *)endVolume timeRange:(nullable CMTimeRange *)timeRange { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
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

@implementation AVCaptureAudioDataOutput
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (void)setSampleBufferDelegate:(nullable id<AVCaptureAudioDataOutputSampleBufferDelegate>)sampleBufferDelegate queue:(nullable dispatch_queue_t)sampleBufferCallbackQueue { Stop(__func__); }
- (id<AVCaptureAudioDataOutputSampleBufferDelegate>)sampleBufferDelegate { Stop(__func__); }
- (dispatch_queue_t)sampleBufferCallbackQueue { Stop(__func__); }
- (NSDictionary<NSString *,id> *)audioSettings { Stop(__func__); }
- (void)setAudioSettings:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (AudioChannelLayoutTag)spatialAudioChannelLayoutTag { Stop(__func__); }
- (void)setSpatialAudioChannelLayoutTag:(AudioChannelLayoutTag)value { Stop(__func__); }
- (nullable NSDictionary<NSString *,id> *)recommendedAudioSettingsForAssetWriterWithOutputFileType:(nonnull AVFileType)outputFileType { Stop(__func__); }
@end

@implementation AVCaptureAudioFileOutput
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
+ (nonnull NSArray<AVFileType> *)availableOutputFileTypes { Stop(__func__); }
- (void)startRecordingToOutputFileURL:(nonnull NSURL *)outputFileURL outputFileType:(nonnull AVFileType)fileType recordingDelegate:(nonnull id<AVCaptureFileOutputRecordingDelegate>)delegate { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)metadata { Stop(__func__); }
- (void)setMetadata:(NSArray<AVMetadataItem *> *)value { Stop(__func__); }
- (NSDictionary<NSString *,id> *)audioSettings { Stop(__func__); }
- (void)setAudioSettings:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
@end

@implementation AVCaptureAudioPreviewOutput
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (NSString *)outputDeviceUniqueID { Stop(__func__); }
- (void)setOutputDeviceUniqueID:(NSString *)value { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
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

@implementation AVCaptureConnection
+ (nonnull instancetype)connectionWithInputPorts:(nonnull NSArray<AVCaptureInputPort *> *)ports output:(nonnull AVCaptureOutput *)output { Stop(__func__); }
+ (nonnull instancetype)connectionWithInputPort:(nonnull AVCaptureInputPort *)port videoPreviewLayer:(nonnull AVCaptureVideoPreviewLayer *)layer { Stop(__func__); }
- (nonnull instancetype)initWithInputPorts:(nonnull NSArray<AVCaptureInputPort *> *)ports output:(nonnull AVCaptureOutput *)output { Stop(__func__); }
- (nonnull instancetype)initWithInputPort:(nonnull AVCaptureInputPort *)port videoPreviewLayer:(nonnull AVCaptureVideoPreviewLayer *)layer { Stop(__func__); }
- (NSArray<AVCaptureInputPort *> *)inputPorts { Stop(__func__); }
- (AVCaptureOutput *)output { Stop(__func__); }
- (AVCaptureVideoPreviewLayer *)videoPreviewLayer { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
- (NSArray<AVCaptureAudioChannel *> *)audioChannels { Stop(__func__); }
- (BOOL)isVideoMirroringSupported { Stop(__func__); }
- (BOOL)isVideoMirrored { Stop(__func__); }
- (void)setVideoMirrored:(BOOL)value { Stop(__func__); }
- (BOOL)automaticallyAdjustsVideoMirroring { Stop(__func__); }
- (void)setAutomaticallyAdjustsVideoMirroring:(BOOL)value { Stop(__func__); }
- (BOOL)isVideoRotationAngleSupported:(CGFloat)videoRotationAngle { Stop(__func__); }
- (CGFloat)videoRotationAngle { Stop(__func__); }
- (void)setVideoRotationAngle:(CGFloat)value { Stop(__func__); }
- (BOOL)isVideoOrientationSupported { Stop(__func__); }
- (AVCaptureVideoOrientation)videoOrientation { Stop(__func__); }
- (void)setVideoOrientation:(AVCaptureVideoOrientation)value { Stop(__func__); }
- (BOOL)isVideoFieldModeSupported { Stop(__func__); }
- (AVVideoFieldMode)videoFieldMode { Stop(__func__); }
- (void)setVideoFieldMode:(AVVideoFieldMode)value { Stop(__func__); }
- (BOOL)isVideoMinFrameDurationSupported { Stop(__func__); }
- (CMTime)videoMinFrameDuration { Stop(__func__); }
- (void)setVideoMinFrameDuration:(CMTime)value { Stop(__func__); }
- (BOOL)isVideoMaxFrameDurationSupported { Stop(__func__); }
- (CMTime)videoMaxFrameDuration { Stop(__func__); }
- (void)setVideoMaxFrameDuration:(CMTime)value { Stop(__func__); }
- (BOOL)isLowLightVideoNoiseReductionSupported { Stop(__func__); }
- (BOOL)automaticallyEnablesLowLightVideoNoiseReduction { Stop(__func__); }
- (void)setAutomaticallyEnablesLowLightVideoNoiseReduction:(BOOL)value { Stop(__func__); }
- (BOOL)isLowLightVideoNoiseReductionEnabled { Stop(__func__); }
- (void)setLowLightVideoNoiseReductionEnabled:(BOOL)value { Stop(__func__); }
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

@implementation AVCaptureDevice
+ (nonnull NSArray<AVCaptureDevice *> *)devices { Stop(__func__); }
+ (nonnull NSArray<AVCaptureDevice *> *)devicesWithMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
+ (nullable AVCaptureDevice *)defaultDeviceWithMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
+ (nullable AVCaptureDevice *)deviceWithUniqueID:(nonnull NSString *)deviceUniqueID { Stop(__func__); }
- (NSString *)uniqueID { Stop(__func__); }
- (NSString *)modelID { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (NSString *)manufacturer { Stop(__func__); }
- (int32_t)transportType { Stop(__func__); }
- (BOOL)hasMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
- (BOOL)lockForConfiguration:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)unlockForConfiguration { Stop(__func__); }
- (BOOL)supportsAVCaptureSessionPreset:(nonnull AVCaptureSessionPreset)preset { Stop(__func__); }
- (BOOL)isConnected { Stop(__func__); }
- (BOOL)isInUseByAnotherApplication { Stop(__func__); }
- (BOOL)isSuspended { Stop(__func__); }
- (NSArray<AVCaptureDevice *> *)linkedDevices { Stop(__func__); }
- (NSArray<AVCaptureDeviceFormat *> *)formats { Stop(__func__); }
- (AVCaptureDeviceFormat *)activeFormat { Stop(__func__); }
- (void)setActiveFormat:(AVCaptureDeviceFormat *)value { Stop(__func__); }
- (CMTime)activeVideoMinFrameDuration { Stop(__func__); }
- (void)setActiveVideoMinFrameDuration:(CMTime)value { Stop(__func__); }
- (CMTime)activeVideoMaxFrameDuration { Stop(__func__); }
- (void)setActiveVideoMaxFrameDuration:(CMTime)value { Stop(__func__); }
- (BOOL)isVideoFrameDurationLocked { Stop(__func__); }
- (CMTime)minSupportedLockedVideoFrameDuration { Stop(__func__); }
- (BOOL)isFollowingExternalSyncDevice { Stop(__func__); }
- (CMTime)minSupportedExternalSyncFrameDuration { Stop(__func__); }
- (BOOL)isAdjustingSignalCompensationDelayWhileRunningSupported { Stop(__func__); }
- (BOOL)isAutoVideoFrameRateEnabled { Stop(__func__); }
- (void)setAutoVideoFrameRateEnabled:(BOOL)value { Stop(__func__); }
- (NSArray<AVCaptureDeviceInputSource *> *)inputSources { Stop(__func__); }
- (AVCaptureDeviceInputSource *)activeInputSource { Stop(__func__); }
- (void)setActiveInputSource:(AVCaptureDeviceInputSource *)value { Stop(__func__); }
- (AVCaptureDevicePosition)position { Stop(__func__); }
- (AVCaptureDeviceType)deviceType { Stop(__func__); }
+ (nullable AVCaptureDevice *)defaultDeviceWithDeviceType:(nonnull AVCaptureDeviceType)deviceType mediaType:(nullable AVMediaType)mediaType position:(AVCaptureDevicePosition)position { Stop(__func__); }
+ (AVCaptureDevice *)userPreferredCamera { Stop(__func__); }
+ (void)setUserPreferredCamera:(AVCaptureDevice *)value { Stop(__func__); }
+ (AVCaptureDevice *)systemPreferredCamera { Stop(__func__); }
- (BOOL)isPrimaryConstituentDeviceSwitchingBehaviorLockedWithDeviceSupported { Stop(__func__); }
- (void)setPrimaryConstituentDeviceSwitchingBehaviorLockedWithDevice:(nonnull AVCaptureDevice *)device { Stop(__func__); }
- (void)setPrimaryConstituentDeviceSwitchingBehavior:(AVCapturePrimaryConstituentDeviceSwitchingBehavior)switchingBehavior restrictedSwitchingBehaviorConditions:(AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)restrictedSwitchingBehaviorConditions { Stop(__func__); }
- (AVCapturePrimaryConstituentDeviceSwitchingBehavior)primaryConstituentDeviceSwitchingBehavior { Stop(__func__); }
- (AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)primaryConstituentDeviceRestrictedSwitchingBehaviorConditions { Stop(__func__); }
- (AVCapturePrimaryConstituentDeviceSwitchingBehavior)activePrimaryConstituentDeviceSwitchingBehavior { Stop(__func__); }
- (AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)activePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions { Stop(__func__); }
- (AVCaptureDevice *)activePrimaryConstituentDevice { Stop(__func__); }
- (NSArray<AVCaptureDevice *> *)supportedFallbackPrimaryConstituentDevices { Stop(__func__); }
- (NSArray<AVCaptureDevice *> *)fallbackPrimaryConstituentDevices { Stop(__func__); }
- (void)setFallbackPrimaryConstituentDevices:(NSArray<AVCaptureDevice *> *)value { Stop(__func__); }
- (BOOL)hasFlash { Stop(__func__); }
- (BOOL)isFlashAvailable { Stop(__func__); }
- (BOOL)isFlashModeSupported:(AVCaptureFlashMode)flashMode { Stop(__func__); }
- (AVCaptureFlashMode)flashMode { Stop(__func__); }
- (void)setFlashMode:(AVCaptureFlashMode)value { Stop(__func__); }
- (BOOL)hasTorch { Stop(__func__); }
- (BOOL)isTorchAvailable { Stop(__func__); }
- (BOOL)isTorchActive { Stop(__func__); }
- (float)torchLevel { Stop(__func__); }
- (BOOL)isTorchModeSupported:(AVCaptureTorchMode)torchMode { Stop(__func__); }
- (AVCaptureTorchMode)torchMode { Stop(__func__); }
- (void)setTorchMode:(AVCaptureTorchMode)value { Stop(__func__); }
- (BOOL)setTorchModeOnWithLevel:(float)torchLevel error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)isFocusModeSupported:(AVCaptureFocusMode)focusMode { Stop(__func__); }
- (AVCaptureFocusMode)focusMode { Stop(__func__); }
- (void)setFocusMode:(AVCaptureFocusMode)value { Stop(__func__); }
- (BOOL)isFocusPointOfInterestSupported { Stop(__func__); }
- (CGPoint)focusPointOfInterest { Stop(__func__); }
- (void)setFocusPointOfInterest:(CGPoint)value { Stop(__func__); }
- (BOOL)isFocusRectOfInterestSupported { Stop(__func__); }
- (CGSize)minFocusRectOfInterestSize { Stop(__func__); }
- (CGRect)focusRectOfInterest { Stop(__func__); }
- (void)setFocusRectOfInterest:(CGRect)value { Stop(__func__); }
- (CGRect)defaultRectForFocusPointOfInterest:(CGPoint)pointOfInterest { Stop(__func__); }
- (BOOL)isAdjustingFocus { Stop(__func__); }
- (NSInteger)minimumFocusDistance { Stop(__func__); }
- (void)setCinematicVideoTrackingFocusWithDetectedObjectID:(NSInteger)detectedObjectID focusMode:(AVCaptureCinematicVideoFocusMode)focusMode { Stop(__func__); }
- (void)setCinematicVideoTrackingFocusAtPoint:(CGPoint)point focusMode:(AVCaptureCinematicVideoFocusMode)focusMode { Stop(__func__); }
- (void)setCinematicVideoFixedFocusAtPoint:(CGPoint)point focusMode:(AVCaptureCinematicVideoFocusMode)focusMode { Stop(__func__); }
- (BOOL)isExposureModeSupported:(AVCaptureExposureMode)exposureMode { Stop(__func__); }
- (AVCaptureExposureMode)exposureMode { Stop(__func__); }
- (void)setExposureMode:(AVCaptureExposureMode)value { Stop(__func__); }
- (BOOL)isExposurePointOfInterestSupported { Stop(__func__); }
- (CGPoint)exposurePointOfInterest { Stop(__func__); }
- (void)setExposurePointOfInterest:(CGPoint)value { Stop(__func__); }
- (BOOL)isExposureRectOfInterestSupported { Stop(__func__); }
- (CGSize)minExposureRectOfInterestSize { Stop(__func__); }
- (CGRect)exposureRectOfInterest { Stop(__func__); }
- (void)setExposureRectOfInterest:(CGRect)value { Stop(__func__); }
- (CGRect)defaultRectForExposurePointOfInterest:(CGPoint)pointOfInterest { Stop(__func__); }
- (BOOL)isAdjustingExposure { Stop(__func__); }
- (BOOL)isWhiteBalanceModeSupported:(AVCaptureWhiteBalanceMode)whiteBalanceMode { Stop(__func__); }
- (AVCaptureWhiteBalanceMode)whiteBalanceMode { Stop(__func__); }
- (void)setWhiteBalanceMode:(AVCaptureWhiteBalanceMode)value { Stop(__func__); }
- (BOOL)isAdjustingWhiteBalance { Stop(__func__); }
- (CGFloat)displayVideoZoomFactorMultiplier { Stop(__func__); }
+ (AVAuthorizationStatus)authorizationStatusForMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
+ (void)requestAccessForMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(BOOL))handler { Stop(__func__); }
- (BOOL)transportControlsSupported { Stop(__func__); }
- (AVCaptureDeviceTransportControlsPlaybackMode)transportControlsPlaybackMode { Stop(__func__); }
- (AVCaptureDeviceTransportControlsSpeed)transportControlsSpeed { Stop(__func__); }
- (void)setTransportControlsPlaybackMode:(AVCaptureDeviceTransportControlsPlaybackMode)mode speed:(AVCaptureDeviceTransportControlsSpeed)speed { Stop(__func__); }
- (AVCaptureColorSpace)activeColorSpace { Stop(__func__); }
- (void)setActiveColorSpace:(AVCaptureColorSpace)value { Stop(__func__); }
+ (AVCaptureCenterStageControlMode)centerStageControlMode { Stop(__func__); }
+ (void)setCenterStageControlMode:(AVCaptureCenterStageControlMode)value { Stop(__func__); }
+ (BOOL)isCenterStageEnabled { Stop(__func__); }
+ (void)setCenterStageEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isCenterStageActive { Stop(__func__); }
- (CGRect)centerStageRectOfInterest { Stop(__func__); }
- (void)setCenterStageRectOfInterest:(CGRect)value { Stop(__func__); }
+ (BOOL)isPortraitEffectEnabled { Stop(__func__); }
- (BOOL)isPortraitEffectActive { Stop(__func__); }
+ (BOOL)reactionEffectsEnabled { Stop(__func__); }
+ (BOOL)reactionEffectGesturesEnabled { Stop(__func__); }
- (BOOL)canPerformReactionEffects { Stop(__func__); }
- (NSSet<AVCaptureReactionType> *)availableReactionTypes { Stop(__func__); }
- (void)performEffectForReaction:(nonnull AVCaptureReactionType)reactionType { Stop(__func__); }
- (NSArray<AVCaptureReactionEffectState *> *)reactionEffectsInProgress { Stop(__func__); }
+ (BOOL)isBackgroundReplacementEnabled { Stop(__func__); }
- (BOOL)isBackgroundReplacementActive { Stop(__func__); }
- (BOOL)isContinuityCamera { Stop(__func__); }
- (AVCaptureDevice *)companionDeskViewCamera { Stop(__func__); }
+ (AVCaptureMicrophoneMode)preferredMicrophoneMode { Stop(__func__); }
+ (AVCaptureMicrophoneMode)activeMicrophoneMode { Stop(__func__); }
+ (void)showSystemUserInterface:(AVCaptureSystemUserInterface)systemUserInterface { Stop(__func__); }
- (NSSet<AVSpatialCaptureDiscomfortReason> *)spatialCaptureDiscomfortReasons { Stop(__func__); }
- (NSSet<AVCaptureSceneMonitoringStatus> *)cinematicVideoCaptureSceneMonitoringStatuses { Stop(__func__); }
- (BOOL)isContinuousAutoFocusTrackingEnabled { Stop(__func__); }
- (void)setContinuousAutoFocusTrackingEnabled:(BOOL)value { Stop(__func__); }
- (float)continuousAutoFocusTrackingLensPositionBias { Stop(__func__); }
- (void)setContinuousAutoFocusTrackingLensPositionBias:(float)value { Stop(__func__); }
- (BOOL)isContinuousAutoFocusTrackingSubjectAcquired { Stop(__func__); }
+ (BOOL)isStudioLightEnabled { Stop(__func__); }
- (BOOL)isStudioLightActive { Stop(__func__); }
+ (BOOL)isEdgeLightEnabled { Stop(__func__); }
+ (BOOL)isEdgeLightActive { Stop(__func__); }
- (void)setCameraLensSmudgeDetectionEnabled:(BOOL)cameraLensSmudgeDetectionEnabled detectionInterval:(CMTime)detectionInterval { Stop(__func__); }
- (BOOL)isCameraLensSmudgeDetectionEnabled { Stop(__func__); }
- (CMTime)cameraLensSmudgeDetectionInterval { Stop(__func__); }
- (AVCaptureCameraLensSmudgeDetectionStatus)cameraLensSmudgeDetectionStatus { Stop(__func__); }
@end

@implementation AVCaptureDeviceDiscoverySession
+ (nonnull instancetype)discoverySessionWithDeviceTypes:(nonnull NSArray<AVCaptureDeviceType> *)deviceTypes mediaType:(nullable AVMediaType)mediaType position:(AVCaptureDevicePosition)position { Stop(__func__); }
- (NSArray<AVCaptureDevice *> *)devices { Stop(__func__); }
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

@implementation AVCaptureDeviceInput
+ (nullable instancetype)deviceInputWithDevice:(nonnull AVCaptureDevice *)device error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithDevice:(nonnull AVCaptureDevice *)device error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (AVCaptureDevice *)device { Stop(__func__); }
- (BOOL)isLockedVideoFrameDurationSupported { Stop(__func__); }
- (CMTime)activeLockedVideoFrameDuration { Stop(__func__); }
- (void)setActiveLockedVideoFrameDuration:(CMTime)value { Stop(__func__); }
- (BOOL)isExternalSyncSupported { Stop(__func__); }
- (void)followExternalSyncDevice:(nonnull AVExternalSyncDevice *)externalSyncDevice videoFrameDuration:(CMTime)frameDuration delegate:(id<AVExternalSyncDeviceDelegate> _Nullable)delegate { Stop(__func__); }
- (CMTime)activeExternalSyncVideoFrameDuration { Stop(__func__); }
- (AVExternalSyncDevice *)externalSyncDevice { Stop(__func__); }
- (void)unfollowExternalSyncDevice { Stop(__func__); }
- (BOOL)isMultichannelAudioModeSupported:(AVCaptureMultichannelAudioMode)multichannelAudioMode { Stop(__func__); }
- (AVCaptureMultichannelAudioMode)multichannelAudioMode { Stop(__func__); }
- (void)setMultichannelAudioMode:(AVCaptureMultichannelAudioMode)value { Stop(__func__); }
- (BOOL)isWindNoiseRemovalSupported { Stop(__func__); }
- (BOOL)isWindNoiseRemovalEnabled { Stop(__func__); }
- (void)setWindNoiseRemovalEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isAudioZoomSupported { Stop(__func__); }
- (BOOL)isAudioZoomEnabled { Stop(__func__); }
- (void)setAudioZoomEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isCinematicVideoCaptureSupported { Stop(__func__); }
- (BOOL)isCinematicVideoCaptureEnabled { Stop(__func__); }
- (void)setCinematicVideoCaptureEnabled:(BOOL)value { Stop(__func__); }
- (float)simulatedAperture { Stop(__func__); }
- (void)setSimulatedAperture:(float)value { Stop(__func__); }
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

@implementation AVCaptureFileOutput
- (id<AVCaptureFileOutputDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVCaptureFileOutputDelegate>)value { Stop(__func__); }
- (NSURL *)outputFileURL { Stop(__func__); }
- (void)startRecordingToOutputFileURL:(nonnull NSURL *)outputFileURL recordingDelegate:(nonnull id<AVCaptureFileOutputRecordingDelegate>)delegate { Stop(__func__); }
- (void)stopRecording { Stop(__func__); }
- (BOOL)isRecording { Stop(__func__); }
- (BOOL)isRecordingPaused { Stop(__func__); }
- (void)pauseRecording { Stop(__func__); }
- (void)resumeRecording { Stop(__func__); }
- (CMTime)recordedDuration { Stop(__func__); }
- (int64_t)recordedFileSize { Stop(__func__); }
- (CMTime)maxRecordedDuration { Stop(__func__); }
- (void)setMaxRecordedDuration:(CMTime)value { Stop(__func__); }
- (int64_t)maxRecordedFileSize { Stop(__func__); }
- (void)setMaxRecordedFileSize:(int64_t)value { Stop(__func__); }
- (int64_t)minFreeDiskSpaceLimit { Stop(__func__); }
- (void)setMinFreeDiskSpaceLimit:(int64_t)value { Stop(__func__); }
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

@implementation AVCaptureInput
- (NSArray<AVCaptureInputPort *> *)ports { Stop(__func__); }
@end

@implementation AVCaptureInputPort
- (AVCaptureInput *)input { Stop(__func__); }
- (AVMediaType)mediaType { Stop(__func__); }
- (CMFormatDescriptionRef)formatDescription { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (CMClockRef)clock { Stop(__func__); }
@end

@implementation AVCaptureMetadataOutput
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (void)setMetadataObjectsDelegate:(nullable id<AVCaptureMetadataOutputObjectsDelegate>)objectsDelegate queue:(nullable dispatch_queue_t)objectsCallbackQueue { Stop(__func__); }
- (id<AVCaptureMetadataOutputObjectsDelegate>)metadataObjectsDelegate { Stop(__func__); }
- (dispatch_queue_t)metadataObjectsCallbackQueue { Stop(__func__); }
- (NSArray<AVMetadataObjectType> *)availableMetadataObjectTypes { Stop(__func__); }
- (NSArray<AVMetadataObjectType> *)metadataObjectTypes { Stop(__func__); }
- (void)setMetadataObjectTypes:(NSArray<AVMetadataObjectType> *)value { Stop(__func__); }
- (CGRect)rectOfInterest { Stop(__func__); }
- (void)setRectOfInterest:(CGRect)value { Stop(__func__); }
- (NSArray<AVMetadataObjectType> *)requiredMetadataObjectTypesForCinematicVideoCapture { Stop(__func__); }
@end

@implementation AVCaptureMovieFileOutput
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (CMTime)movieFragmentInterval { Stop(__func__); }
- (void)setMovieFragmentInterval:(CMTime)value { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)metadata { Stop(__func__); }
- (void)setMetadata:(NSArray<AVMetadataItem *> *)value { Stop(__func__); }
- (nonnull NSDictionary<NSString *,id> *)outputSettingsForConnection:(nonnull AVCaptureConnection *)connection { Stop(__func__); }
- (void)setOutputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings forConnection:(nonnull AVCaptureConnection *)connection { Stop(__func__); }
- (BOOL)isPrimaryConstituentDeviceSwitchingBehaviorForRecordingEnabled { Stop(__func__); }
- (void)setPrimaryConstituentDeviceSwitchingBehaviorForRecordingEnabled:(BOOL)value { Stop(__func__); }
- (void)setPrimaryConstituentDeviceSwitchingBehaviorForRecording:(AVCapturePrimaryConstituentDeviceSwitchingBehavior)switchingBehavior restrictedSwitchingBehaviorConditions:(AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)restrictedSwitchingBehaviorConditions { Stop(__func__); }
- (AVCapturePrimaryConstituentDeviceSwitchingBehavior)primaryConstituentDeviceSwitchingBehaviorForRecording { Stop(__func__); }
- (AVCapturePrimaryConstituentDeviceRestrictedSwitchingBehaviorConditions)primaryConstituentDeviceRestrictedSwitchingBehaviorConditionsForRecording { Stop(__func__); }
- (BOOL)isSpatialVideoCaptureSupported { Stop(__func__); }
- (BOOL)isSpatialVideoCaptureEnabled { Stop(__func__); }
- (void)setSpatialVideoCaptureEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isCinematicVideoMetadataCaptureSupported { Stop(__func__); }
- (BOOL)automaticallyAdjustsCinematicVideoMetadataCaptureEnabled { Stop(__func__); }
- (void)setAutomaticallyAdjustsCinematicVideoMetadataCaptureEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isCinematicVideoMetadataCaptureEnabled { Stop(__func__); }
- (void)setCinematicVideoMetadataCaptureEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isProVideoStorageSupported { Stop(__func__); }
- (BOOL)usesProVideoStorage { Stop(__func__); }
- (void)setUsesProVideoStorage:(BOOL)value { Stop(__func__); }
@end

@implementation AVCaptureOutput
- (NSArray<AVCaptureConnection *> *)connections { Stop(__func__); }
- (nullable AVCaptureConnection *)connectionWithMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
- (nullable AVMetadataObject *)transformedMetadataObjectForMetadataObject:(nonnull AVMetadataObject *)metadataObject connection:(nonnull AVCaptureConnection *)connection { Stop(__func__); }
- (CGRect)metadataOutputRectOfInterestForRect:(CGRect)rectInOutputCoordinates { Stop(__func__); }
- (CGRect)rectForMetadataOutputRectOfInterest:(CGRect)rectInMetadataOutputCoordinates { Stop(__func__); }
- (BOOL)isDeferredStartSupported { Stop(__func__); }
- (BOOL)isDeferredStartEnabled { Stop(__func__); }
- (void)setDeferredStartEnabled:(BOOL)value { Stop(__func__); }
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

@implementation AVCapturePhotoOutput
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (void)capturePhotoWithSettings:(nonnull AVCapturePhotoSettings *)settings delegate:(nonnull id<AVCapturePhotoCaptureDelegate>)delegate { Stop(__func__); }
- (NSArray<NSNumber *> *)availablePhotoPixelFormatTypes { Stop(__func__); }
- (NSArray<AVVideoCodecType> *)availablePhotoCodecTypes { Stop(__func__); }
- (NSArray<AVFileType> *)availablePhotoFileTypes { Stop(__func__); }
- (nonnull NSArray<NSNumber *> *)supportedPhotoPixelFormatTypesForFileType:(nonnull AVFileType)fileType { Stop(__func__); }
- (nonnull NSArray<AVVideoCodecType> *)supportedPhotoCodecTypesForFileType:(nonnull AVFileType)fileType { Stop(__func__); }
- (AVCapturePhotoQualityPrioritization)maxPhotoQualityPrioritization { Stop(__func__); }
- (void)setMaxPhotoQualityPrioritization:(AVCapturePhotoQualityPrioritization)value { Stop(__func__); }
- (BOOL)isFastCapturePrioritizationSupported { Stop(__func__); }
- (void)setFastCapturePrioritizationSupported:(BOOL)value { Stop(__func__); }
- (BOOL)isFastCapturePrioritizationEnabled { Stop(__func__); }
- (void)setFastCapturePrioritizationEnabled:(BOOL)value { Stop(__func__); }
- (NSArray<NSNumber *> *)supportedFlashModes { Stop(__func__); }
- (BOOL)isHighResolutionCaptureEnabled { Stop(__func__); }
- (void)setHighResolutionCaptureEnabled:(BOOL)value { Stop(__func__); }
- (CMVideoDimensions)maxPhotoDimensions { Stop(__func__); }
- (void)setMaxPhotoDimensions:(CMVideoDimensions)value { Stop(__func__); }
- (BOOL)preservesLivePhotoCaptureSuspendedOnSessionStop { Stop(__func__); }
- (void)setPreservesLivePhotoCaptureSuspendedOnSessionStop:(BOOL)value { Stop(__func__); }
- (BOOL)isZeroShutterLagSupported { Stop(__func__); }
- (BOOL)isZeroShutterLagEnabled { Stop(__func__); }
- (void)setZeroShutterLagEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isResponsiveCaptureSupported { Stop(__func__); }
- (BOOL)isResponsiveCaptureEnabled { Stop(__func__); }
- (void)setResponsiveCaptureEnabled:(BOOL)value { Stop(__func__); }
- (AVCapturePhotoOutputCaptureReadiness)captureReadiness { Stop(__func__); }
- (BOOL)isConstantColorSupported { Stop(__func__); }
- (BOOL)isConstantColorEnabled { Stop(__func__); }
- (void)setConstantColorEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isShutterSoundSuppressionSupported { Stop(__func__); }
@end

@implementation AVCapturePhotoOutputReadinessCoordinator
- (nonnull instancetype)initWithPhotoOutput:(nonnull AVCapturePhotoOutput *)photoOutput { Stop(__func__); }
- (id<AVCapturePhotoOutputReadinessCoordinatorDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVCapturePhotoOutputReadinessCoordinatorDelegate>)value { Stop(__func__); }
- (AVCapturePhotoOutputCaptureReadiness)captureReadiness { Stop(__func__); }
- (void)startTrackingCaptureRequestUsingPhotoSettings:(nonnull AVCapturePhotoSettings *)settings { Stop(__func__); }
- (void)stopTrackingCaptureRequestUsingPhotoSettingsUniqueID:(int64_t)settingsUniqueID { Stop(__func__); }
@end

@implementation AVCapturePhotoSettings
+ (nonnull instancetype)photoSettings { Stop(__func__); }
+ (nonnull instancetype)photoSettingsWithFormat:(nullable NSDictionary<NSString *,id> *)format { Stop(__func__); }
+ (nonnull instancetype)photoSettingsFromPhotoSettings:(nonnull AVCapturePhotoSettings *)photoSettings { Stop(__func__); }
- (int64_t)uniqueID { Stop(__func__); }
- (NSDictionary<NSString *,id> *)format { Stop(__func__); }
- (AVFileType)processedFileType { Stop(__func__); }
- (AVCaptureFlashMode)flashMode { Stop(__func__); }
- (void)setFlashMode:(AVCaptureFlashMode)value { Stop(__func__); }
- (AVCapturePhotoQualityPrioritization)photoQualityPrioritization { Stop(__func__); }
- (void)setPhotoQualityPrioritization:(AVCapturePhotoQualityPrioritization)value { Stop(__func__); }
- (BOOL)isHighResolutionPhotoEnabled { Stop(__func__); }
- (void)setHighResolutionPhotoEnabled:(BOOL)value { Stop(__func__); }
- (CMVideoDimensions)maxPhotoDimensions { Stop(__func__); }
- (void)setMaxPhotoDimensions:(CMVideoDimensions)value { Stop(__func__); }
- (BOOL)isConstantColorEnabled { Stop(__func__); }
- (void)setConstantColorEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isConstantColorFallbackPhotoDeliveryEnabled { Stop(__func__); }
- (void)setConstantColorFallbackPhotoDeliveryEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isShutterSoundSuppressionEnabled { Stop(__func__); }
- (void)setShutterSoundSuppressionEnabled:(BOOL)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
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

@implementation AVCaptureScreenInput
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (nullable instancetype)initWithDisplayID:(CGDirectDisplayID)displayID { Stop(__func__); }
- (CMTime)minFrameDuration { Stop(__func__); }
- (void)setMinFrameDuration:(CMTime)value { Stop(__func__); }
- (CGRect)cropRect { Stop(__func__); }
- (void)setCropRect:(CGRect)value { Stop(__func__); }
- (CGFloat)scaleFactor { Stop(__func__); }
- (void)setScaleFactor:(CGFloat)value { Stop(__func__); }
- (BOOL)capturesMouseClicks { Stop(__func__); }
- (void)setCapturesMouseClicks:(BOOL)value { Stop(__func__); }
- (BOOL)capturesCursor { Stop(__func__); }
- (void)setCapturesCursor:(BOOL)value { Stop(__func__); }
- (BOOL)removesDuplicateFrames { Stop(__func__); }
- (void)setRemovesDuplicateFrames:(BOOL)value { Stop(__func__); }
@end

@implementation AVCaptureSession
- (BOOL)canSetSessionPreset:(nonnull AVCaptureSessionPreset)preset { Stop(__func__); }
- (AVCaptureSessionPreset)sessionPreset { Stop(__func__); }
- (void)setSessionPreset:(AVCaptureSessionPreset)value { Stop(__func__); }
- (NSArray<__kindof AVCaptureInput *> *)inputs { Stop(__func__); }
- (BOOL)canAddInput:(nonnull AVCaptureInput *)input { Stop(__func__); }
- (void)addInput:(nonnull AVCaptureInput *)input { Stop(__func__); }
- (void)removeInput:(nonnull AVCaptureInput *)input { Stop(__func__); }
- (NSArray<__kindof AVCaptureOutput *> *)outputs { Stop(__func__); }
- (BOOL)canAddOutput:(nonnull AVCaptureOutput *)output { Stop(__func__); }
- (void)addOutput:(nonnull AVCaptureOutput *)output { Stop(__func__); }
- (void)removeOutput:(nonnull AVCaptureOutput *)output { Stop(__func__); }
- (void)addInputWithNoConnections:(nonnull AVCaptureInput *)input { Stop(__func__); }
- (void)addOutputWithNoConnections:(nonnull AVCaptureOutput *)output { Stop(__func__); }
- (NSArray<AVCaptureConnection *> *)connections { Stop(__func__); }
- (BOOL)canAddConnection:(nonnull AVCaptureConnection *)connection { Stop(__func__); }
- (void)addConnection:(nonnull AVCaptureConnection *)connection { Stop(__func__); }
- (void)removeConnection:(nonnull AVCaptureConnection *)connection { Stop(__func__); }
- (BOOL)supportsControls { Stop(__func__); }
- (NSInteger)maxControlsCount { Stop(__func__); }
- (void)setControlsDelegate:(nullable id<AVCaptureSessionControlsDelegate>)controlsDelegate queue:(nullable dispatch_queue_t)controlsDelegateCallbackQueue { Stop(__func__); }
- (id<AVCaptureSessionControlsDelegate>)controlsDelegate { Stop(__func__); }
- (dispatch_queue_t)controlsDelegateCallbackQueue { Stop(__func__); }
- (NSArray<__kindof AVCaptureControl *> *)controls { Stop(__func__); }
- (BOOL)canAddControl:(nonnull AVCaptureControl *)control { Stop(__func__); }
- (void)addControl:(nonnull AVCaptureControl *)control { Stop(__func__); }
- (void)removeControl:(nonnull AVCaptureControl *)control { Stop(__func__); }
- (void)beginConfiguration { Stop(__func__); }
- (void)commitConfiguration { Stop(__func__); }
- (BOOL)isRunning { Stop(__func__); }
- (void)startRunning { Stop(__func__); }
- (void)stopRunning { Stop(__func__); }
- (CMClockRef)synchronizationClock { Stop(__func__); }
- (CMClockRef)masterClock { Stop(__func__); }
- (BOOL)isManualDeferredStartSupported { Stop(__func__); }
- (BOOL)automaticallyRunsDeferredStart { Stop(__func__); }
- (void)setAutomaticallyRunsDeferredStart:(BOOL)value { Stop(__func__); }
- (void)runDeferredStartWhenNeeded { Stop(__func__); }
- (id<AVCaptureSessionDeferredStartDelegate>)deferredStartDelegate { Stop(__func__); }
- (dispatch_queue_t)deferredStartDelegateCallbackQueue { Stop(__func__); }
- (void)setDeferredStartDelegate:(nullable id<AVCaptureSessionDeferredStartDelegate>)deferredStartDelegate deferredStartDelegateCallbackQueue:(nullable dispatch_queue_t)deferredStartDelegateCallbackQueue { Stop(__func__); }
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

@implementation AVCaptureStillImageOutput
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (NSDictionary<NSString *,id> *)outputSettings { Stop(__func__); }
- (void)setOutputSettings:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (NSArray<NSNumber *> *)availableImageDataCVPixelFormatTypes { Stop(__func__); }
- (NSArray<AVVideoCodecType> *)availableImageDataCodecTypes { Stop(__func__); }
- (BOOL)isHighResolutionStillImageOutputEnabled { Stop(__func__); }
- (void)setHighResolutionStillImageOutputEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isCapturingStillImage { Stop(__func__); }
- (void)captureStillImageAsynchronouslyFromConnection:(nonnull AVCaptureConnection *)connection completionHandler:(nonnull void (^)(CMSampleBufferRef _Nullable, NSError * _Nullable))handler { Stop(__func__); }
+ (nullable NSData *)jpegStillImageNSDataRepresentation:(nonnull CMSampleBufferRef)jpegSampleBuffer { Stop(__func__); }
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

@implementation AVCaptureVideoDataOutput
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (void)setSampleBufferDelegate:(nullable id<AVCaptureVideoDataOutputSampleBufferDelegate>)sampleBufferDelegate queue:(nullable dispatch_queue_t)sampleBufferCallbackQueue { Stop(__func__); }
- (id<AVCaptureVideoDataOutputSampleBufferDelegate>)sampleBufferDelegate { Stop(__func__); }
- (dispatch_queue_t)sampleBufferCallbackQueue { Stop(__func__); }
- (NSDictionary<NSString *,id> *)videoSettings { Stop(__func__); }
- (void)setVideoSettings:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (nullable NSDictionary<NSString *,id> *)recommendedVideoSettingsForAssetWriterWithOutputFileType:(nonnull AVFileType)outputFileType { Stop(__func__); }
- (nonnull NSArray<AVVideoCodecType> *)availableVideoCodecTypesForAssetWriterWithOutputFileType:(nonnull AVFileType)outputFileType { Stop(__func__); }
- (nullable NSDictionary<NSString *,id> *)recommendedVideoSettingsForVideoCodecType:(nonnull AVVideoCodecType)videoCodecType assetWriterOutputFileType:(nonnull AVFileType)outputFileType { Stop(__func__); }
- (nullable NSDictionary<NSString *,id> *)recommendedVideoSettingsForVideoCodecType:(nonnull AVVideoCodecType)videoCodecType assetWriterOutputFileType:(nonnull AVFileType)outputFileType outputFileURL:(nullable NSURL *)outputFileURL { Stop(__func__); }
- (nullable NSArray<AVMetadataItem *> *)recommendedMovieMetadataForVideoCodecType:(nonnull AVVideoCodecType)videoCodecType assetWriterOutputFileType:(nonnull AVFileType)outputFileType { Stop(__func__); }
- (CMTimeScale)recommendedMediaTimeScaleForAssetWriter { Stop(__func__); }
- (NSArray<NSNumber *> *)availableVideoCVPixelFormatTypes { Stop(__func__); }
- (NSArray<AVVideoCodecType> *)availableVideoCodecTypes { Stop(__func__); }
- (BOOL)alwaysDiscardsLateVideoFrames { Stop(__func__); }
- (void)setAlwaysDiscardsLateVideoFrames:(BOOL)value { Stop(__func__); }
- (BOOL)preservesDynamicHDRMetadata { Stop(__func__); }
- (void)setPreservesDynamicHDRMetadata:(BOOL)value { Stop(__func__); }
@end

@implementation AVCaptureVideoPreviewLayer
+ (nonnull instancetype)layerWithSession:(nonnull AVCaptureSession *)session { Stop(__func__); }
- (nonnull instancetype)initWithSession:(nonnull AVCaptureSession *)session { Stop(__func__); }
+ (nonnull instancetype)layerWithSessionWithNoConnection:(nonnull AVCaptureSession *)session { Stop(__func__); }
- (nonnull instancetype)initWithSessionWithNoConnection:(nonnull AVCaptureSession *)session { Stop(__func__); }
- (AVCaptureSession *)session { Stop(__func__); }
- (void)setSession:(AVCaptureSession *)value { Stop(__func__); }
- (void)setSessionWithNoConnection:(nonnull AVCaptureSession *)session { Stop(__func__); }
- (AVCaptureConnection *)connection { Stop(__func__); }
- (AVLayerVideoGravity)videoGravity { Stop(__func__); }
- (void)setVideoGravity:(AVLayerVideoGravity)value { Stop(__func__); }
- (CGPoint)captureDevicePointOfInterestForPoint:(CGPoint)pointInLayer { Stop(__func__); }
- (CGPoint)pointForCaptureDevicePointOfInterest:(CGPoint)captureDevicePointOfInterest { Stop(__func__); }
- (CGRect)metadataOutputRectOfInterestForRect:(CGRect)rectInLayerCoordinates { Stop(__func__); }
- (CGRect)rectForMetadataOutputRectOfInterest:(CGRect)rectInMetadataOutputCoordinates { Stop(__func__); }
- (nullable AVMetadataObject *)transformedMetadataObjectForMetadataObject:(nonnull AVMetadataObject *)metadataObject { Stop(__func__); }
- (BOOL)isDeferredStartSupported { Stop(__func__); }
- (BOOL)isDeferredStartEnabled { Stop(__func__); }
- (void)setDeferredStartEnabled:(BOOL)value { Stop(__func__); }
@end

@implementation AVComposition
- (NSArray<AVCompositionTrack *> *)tracks { Stop(__func__); }
- (CGSize)naturalSize { Stop(__func__); }
- (NSDictionary<NSString *,id> *)URLAssetInitializationOptions { Stop(__func__); }
- (nullable AVCompositionTrack *)trackWithTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVCompositionTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVCompositionTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVCompositionTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format { Stop(__func__); }
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsWithTitleLocale:(nonnull NSLocale *)locale containingItemsWithCommonKeys:(nullable NSArray<AVMetadataKey> *)commonKeys { Stop(__func__); }
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsBestMatchingPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages { Stop(__func__); }
- (nullable AVMediaSelectionGroup *)mediaSelectionGroupForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (CMPersistentTrackID)unusedTrackID { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVCompositionTrack
- (NSArray<AVCompositionTrackSegment *> *)segments { Stop(__func__); }
- (nullable AVCompositionTrackSegment *)segmentForTrackTime:(CMTime)trackTime { Stop(__func__); }
- (NSArray<AVCompositionTrackFormatDescriptionReplacement *> *)formatDescriptionReplacements { Stop(__func__); }
- (BOOL)hasMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (CMTime)samplePresentationTimeForTrackTime:(CMTime)trackTime { Stop(__func__); }
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format { Stop(__func__); }
- (nonnull NSArray<AVAssetTrack *> *)associatedTracksOfType:(nonnull AVTrackAssociationType)trackAssociationType { Stop(__func__); }
@end

@implementation AVCompositionTrackFormatDescriptionReplacement
- (CMFormatDescriptionRef)originalFormatDescription { Stop(__func__); }
- (CMFormatDescriptionRef)replacementFormatDescription { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AVCompositionTrackSegment
+ (nonnull instancetype)compositionTrackSegmentWithURL:(nonnull NSURL *)URL trackID:(CMPersistentTrackID)trackID sourceTimeRange:(CMTimeRange)sourceTimeRange targetTimeRange:(CMTimeRange)targetTimeRange { Stop(__func__); }
+ (nonnull instancetype)compositionTrackSegmentWithTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL trackID:(CMPersistentTrackID)trackID sourceTimeRange:(CMTimeRange)sourceTimeRange targetTimeRange:(CMTimeRange)targetTimeRange { Stop(__func__); }
- (nonnull instancetype)initWithTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (BOOL)isEmpty { Stop(__func__); }
- (NSURL *)sourceURL { Stop(__func__); }
- (CMPersistentTrackID)sourceTrackID { Stop(__func__); }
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

@implementation AVDateRangeMetadataGroup
- (nonnull instancetype)initWithItems:(nonnull NSArray<AVMetadataItem *> *)items startDate:(nonnull NSDate *)startDate endDate:(nullable NSDate *)endDate { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)items { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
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

@implementation AVFragmentedAsset
+ (nonnull instancetype)fragmentedAssetWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (NSArray<AVFragmentedAssetTrack *> *)tracks { Stop(__func__); }
- (nullable AVFragmentedAssetTrack *)trackWithTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVFragmentedAssetTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVFragmentedAssetTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVFragmentedAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVFragmentedAssetTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVFragmentedAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)isAssociatedWithFragmentMinder { Stop(__func__); }
@end

@implementation AVFragmentedAssetMinder
+ (nonnull instancetype)fragmentedAssetMinderWithAsset:(nonnull AVAsset<AVFragmentMinding> *)asset mindingInterval:(NSTimeInterval)mindingInterval { Stop(__func__); }
- (nonnull instancetype)initWithAsset:(nonnull AVAsset<AVFragmentMinding> *)asset mindingInterval:(NSTimeInterval)mindingInterval { Stop(__func__); }
- (NSTimeInterval)mindingInterval { Stop(__func__); }
- (void)setMindingInterval:(NSTimeInterval)value { Stop(__func__); }
- (NSArray<AVAsset<AVFragmentMinding> *> *)assets { Stop(__func__); }
- (void)addFragmentedAsset:(nonnull AVAsset<AVFragmentMinding> *)asset { Stop(__func__); }
- (void)removeFragmentedAsset:(nonnull AVAsset<AVFragmentMinding> *)asset { Stop(__func__); }
@end

@implementation AVFragmentedAssetTrack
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

@implementation AVMediaSelection
- (AVAsset *)asset { Stop(__func__); }
- (nullable AVMediaSelectionOption *)selectedMediaOptionInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (BOOL)mediaSelectionCriteriaCanBeAppliedAutomaticallyToMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMediaSelectionGroup
- (NSArray<AVMediaSelectionOption *> *)options { Stop(__func__); }
- (AVMediaSelectionOption *)defaultOption { Stop(__func__); }
- (BOOL)allowsEmptySelection { Stop(__func__); }
- (nullable AVMediaSelectionOption *)mediaSelectionOptionWithPropertyList:(nonnull id)plist { Stop(__func__); }
+ (nonnull NSArray<AVMediaSelectionOption *> *)playableMediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions { Stop(__func__); }
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions filteredAndSortedAccordingToPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages { Stop(__func__); }
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withLocale:(nonnull NSLocale *)locale { Stop(__func__); }
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withMediaCharacteristics:(nonnull NSArray<AVMediaCharacteristic> *)mediaCharacteristics { Stop(__func__); }
+ (nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptionsFromArray:(nonnull NSArray<AVMediaSelectionOption *> *)mediaSelectionOptions withoutMediaCharacteristics:(nonnull NSArray<AVMediaCharacteristic> *)mediaCharacteristics { Stop(__func__); }
- (AVCustomMediaSelectionScheme *)customMediaSelectionScheme { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMediaSelectionOption
- (AVMediaType)mediaType { Stop(__func__); }
- (NSArray<NSNumber *> *)mediaSubTypes { Stop(__func__); }
- (BOOL)hasMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (BOOL)isPlayable { Stop(__func__); }
- (NSString *)extendedLanguageTag { Stop(__func__); }
- (NSLocale *)locale { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)commonMetadata { Stop(__func__); }
- (NSArray<NSString *> *)availableMetadataFormats { Stop(__func__); }
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull NSString *)format { Stop(__func__); }
- (nullable AVMediaSelectionOption *)associatedMediaSelectionOptionInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (nonnull id)propertyList { Stop(__func__); }
- (nonnull NSString *)displayNameWithLocale:(nonnull NSLocale *)locale { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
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

@implementation AVMetadataGroup
- (NSArray<AVMetadataItem *> *)items { Stop(__func__); }
- (NSString *)classifyingLabel { Stop(__func__); }
- (NSString *)uniqueID { Stop(__func__); }
@end

@implementation AVMetadataHumanBodyObject
@end

@implementation AVMetadataHumanFullBodyObject
@end

@implementation AVMetadataItem
- (AVMetadataIdentifier)identifier { Stop(__func__); }
- (NSString *)extendedLanguageTag { Stop(__func__); }
- (NSLocale *)locale { Stop(__func__); }
- (CMTime)time { Stop(__func__); }
- (CMTime)duration { Stop(__func__); }
- (NSString *)dataType { Stop(__func__); }
- (id<NSObject,NSCopying>)value { Stop(__func__); }
- (NSDictionary<AVMetadataExtraAttributeKey,id> *)extraAttributes { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSString *)stringValue { Stop(__func__); }
- (NSNumber *)numberValue { Stop(__func__); }
- (NSDate *)dateValue { Stop(__func__); }
- (NSData *)dataValue { Stop(__func__); }
- (AVKeyValueStatus)statusOfValueForKey:(nonnull NSString *)key error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)loadValuesAsynchronouslyForKeys:(nonnull NSArray<NSString *> *)keys completionHandler:(nullable void (^)(void))handler { Stop(__func__); }
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems filteredAndSortedAccordingToPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages { Stop(__func__); }
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems filteredByIdentifier:(nonnull AVMetadataIdentifier)identifier { Stop(__func__); }
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems filteredByMetadataItemFilter:(nonnull AVMetadataItemFilter *)metadataItemFilter { Stop(__func__); }
+ (nullable AVMetadataIdentifier)identifierForKey:(nonnull id)key keySpace:(nonnull AVMetadataKeySpace)keySpace { Stop(__func__); }
+ (nullable AVMetadataKeySpace)keySpaceForIdentifier:(nonnull AVMetadataIdentifier)identifier { Stop(__func__); }
+ (nullable id)keyForIdentifier:(nonnull AVMetadataIdentifier)identifier { Stop(__func__); }
- (id<NSObject,NSCopying>)key { Stop(__func__); }
- (AVMetadataKey)commonKey { Stop(__func__); }
- (AVMetadataKeySpace)keySpace { Stop(__func__); }
+ (nonnull AVMetadataItem *)metadataItemWithPropertiesOfMetadataItem:(nonnull AVMetadataItem *)metadataItem valueLoadingHandler:(nonnull void (^)(AVMetadataItemValueRequest * _Nonnull))handler { Stop(__func__); }
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems withLocale:(nonnull NSLocale *)locale { Stop(__func__); }
+ (nonnull NSArray<AVMetadataItem *> *)metadataItemsFromArray:(nonnull NSArray<AVMetadataItem *> *)metadataItems withKey:(nullable id)key keySpace:(nullable AVMetadataKeySpace)keySpace { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVMetadataItemFilter
+ (nonnull AVMetadataItemFilter *)metadataItemFilterForSharing { Stop(__func__); }
@end

@implementation AVMetadataItemValueRequest
- (AVMetadataItem *)metadataItem { Stop(__func__); }
- (void)respondWithValue:(nonnull id<NSObject,NSCopying>)value { Stop(__func__); }
- (void)respondWithError:(nonnull NSError *)error { Stop(__func__); }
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

@implementation AVMutableAudioMix
+ (nonnull instancetype)audioMix { Stop(__func__); }
- (NSArray<AVAudioMixInputParameters *> *)inputParameters { Stop(__func__); }
- (void)setInputParameters:(NSArray<AVAudioMixInputParameters *> *)value { Stop(__func__); }
@end

@implementation AVMutableAudioMixInputParameters
+ (nonnull instancetype)audioMixInputParametersWithTrack:(nullable AVAssetTrack *)track { Stop(__func__); }
+ (nonnull instancetype)audioMixInputParameters { Stop(__func__); }
- (CMPersistentTrackID)trackID { Stop(__func__); }
- (void)setTrackID:(CMPersistentTrackID)value { Stop(__func__); }
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { Stop(__func__); }
- (void)setAudioTimePitchAlgorithm:(AVAudioTimePitchAlgorithm)value { Stop(__func__); }
- (MTAudioProcessingTapRef)audioTapProcessor { Stop(__func__); }
- (void)setAudioTapProcessor:(MTAudioProcessingTapRef)value { Stop(__func__); }
- (void)setVolumeRampFromStartVolume:(float)startVolume toEndVolume:(float)endVolume timeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)setVolume:(float)volume atTime:(CMTime)time { Stop(__func__); }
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

@implementation AVMutableComposition
- (NSArray<AVMutableCompositionTrack *> *)tracks { Stop(__func__); }
- (CGSize)naturalSize { Stop(__func__); }
- (void)setNaturalSize:(CGSize)value { Stop(__func__); }
+ (nonnull instancetype)composition { Stop(__func__); }
+ (nonnull instancetype)compositionWithURLAssetInitializationOptions:(nullable NSDictionary<NSString *,id> *)URLAssetInitializationOptions { Stop(__func__); }
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofAsset:(nonnull AVAsset *)asset atTime:(CMTime)startTime error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)insertTimeRange:(CMTimeRange)timeRange ofAsset:(nonnull AVAsset *)asset atTime:(CMTime)startTime completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)removeTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration { Stop(__func__); }
- (nullable AVMutableCompositionTrack *)addMutableTrackWithMediaType:(nonnull AVMediaType)mediaType preferredTrackID:(CMPersistentTrackID)preferredTrackID { Stop(__func__); }
- (void)removeTrack:(nonnull AVCompositionTrack *)track { Stop(__func__); }
- (nullable AVMutableCompositionTrack *)mutableTrackCompatibleWithTrack:(nonnull AVAssetTrack *)track { Stop(__func__); }
- (nullable AVMutableCompositionTrack *)trackWithTrackID:(CMPersistentTrackID)trackID { Stop(__func__); }
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVMutableCompositionTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVMutableCompositionTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType { Stop(__func__); }
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVMutableCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<AVMutableCompositionTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVMutableCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation AVMutableCompositionTrack
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (CMTimeScale)naturalTimeScale { Stop(__func__); }
- (void)setNaturalTimeScale:(CMTimeScale)value { Stop(__func__); }
- (NSString *)languageCode { Stop(__func__); }
- (void)setLanguageCode:(NSString *)value { Stop(__func__); }
- (NSString *)extendedLanguageTag { Stop(__func__); }
- (void)setExtendedLanguageTag:(NSString *)value { Stop(__func__); }
- (CGAffineTransform)preferredTransform { Stop(__func__); }
- (void)setPreferredTransform:(CGAffineTransform)value { Stop(__func__); }
- (float)preferredVolume { Stop(__func__); }
- (void)setPreferredVolume:(float)value { Stop(__func__); }
- (NSArray<AVCompositionTrackSegment *> *)segments { Stop(__func__); }
- (void)setSegments:(NSArray<AVCompositionTrackSegment *> *)value { Stop(__func__); }
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofTrack:(nonnull AVAssetTrack *)track atTime:(CMTime)startTime error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)insertTimeRanges:(nonnull NSArray<NSValue *> *)timeRanges ofTracks:(nonnull NSArray<AVAssetTrack *> *)tracks atTime:(CMTime)startTime error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)removeTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration { Stop(__func__); }
- (BOOL)validateTrackSegments:(nonnull NSArray<AVCompositionTrackSegment *> *)trackSegments error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)addTrackAssociationToTrack:(nonnull AVCompositionTrack *)compositionTrack type:(nonnull AVTrackAssociationType)trackAssociationType { Stop(__func__); }
- (void)removeTrackAssociationToTrack:(nonnull AVCompositionTrack *)compositionTrack type:(nonnull AVTrackAssociationType)trackAssociationType { Stop(__func__); }
- (void)replaceFormatDescription:(nonnull CMFormatDescriptionRef)originalFormatDescription withFormatDescription:(nullable CMFormatDescriptionRef)replacementFormatDescription { Stop(__func__); }
@end

@implementation AVMutableDateRangeMetadataGroup
- (NSDate *)startDate { Stop(__func__); }
- (void)setStartDate:(NSDate *)value { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (void)setEndDate:(NSDate *)value { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)items { Stop(__func__); }
- (void)setItems:(NSArray<AVMetadataItem *> *)value { Stop(__func__); }
@end

@implementation AVMutableMediaSelection
- (void)selectMediaOption:(nullable AVMediaSelectionOption *)mediaSelectionOption inMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
@end

@implementation AVMutableMetadataItem
- (AVMetadataIdentifier)identifier { Stop(__func__); }
- (void)setIdentifier:(AVMetadataIdentifier)value { Stop(__func__); }
- (NSString *)extendedLanguageTag { Stop(__func__); }
- (void)setExtendedLanguageTag:(NSString *)value { Stop(__func__); }
- (NSLocale *)locale { Stop(__func__); }
- (void)setLocale:(NSLocale *)value { Stop(__func__); }
- (CMTime)time { Stop(__func__); }
- (void)setTime:(CMTime)value { Stop(__func__); }
- (CMTime)duration { Stop(__func__); }
- (void)setDuration:(CMTime)value { Stop(__func__); }
- (NSString *)dataType { Stop(__func__); }
- (void)setDataType:(NSString *)value { Stop(__func__); }
- (id<NSObject,NSCopying>)value { Stop(__func__); }
- (void)setValue:(id<NSObject,NSCopying>)value { Stop(__func__); }
- (NSDictionary<AVMetadataExtraAttributeKey,id> *)extraAttributes { Stop(__func__); }
- (void)setExtraAttributes:(NSDictionary<AVMetadataExtraAttributeKey,id> *)value { Stop(__func__); }
+ (nonnull AVMutableMetadataItem *)metadataItem { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (void)setStartDate:(NSDate *)value { Stop(__func__); }
- (AVMetadataKeySpace)keySpace { Stop(__func__); }
- (void)setKeySpace:(AVMetadataKeySpace)value { Stop(__func__); }
- (id<NSObject,NSCopying>)key { Stop(__func__); }
- (void)setKey:(id<NSObject,NSCopying>)value { Stop(__func__); }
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

@implementation AVMutableTimedMetadataGroup
- (CMTimeRange)timeRange { Stop(__func__); }
- (void)setTimeRange:(CMTimeRange)value { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)items { Stop(__func__); }
- (void)setItems:(NSArray<AVMetadataItem *> *)value { Stop(__func__); }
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

@implementation AVPlayer
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)playerWithURL:(nonnull NSURL *)URL { Stop(__func__); }
+ (nonnull instancetype)playerWithPlayerItem:(nullable AVPlayerItem *)item { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL { Stop(__func__); }
- (nonnull instancetype)initWithPlayerItem:(nullable AVPlayerItem *)item { Stop(__func__); }
- (AVPlayerStatus)status { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)defaultRate { Stop(__func__); }
- (void)setDefaultRate:(float)value { Stop(__func__); }
- (void)play { Stop(__func__); }
- (void)pause { Stop(__func__); }
- (AVPlayerTimeControlStatus)timeControlStatus { Stop(__func__); }
- (AVPlayerWaitingReason)reasonForWaitingToPlay { Stop(__func__); }
- (void)playImmediatelyAtRate:(float)rate { Stop(__func__); }
- (AVPlayerItem *)currentItem { Stop(__func__); }
- (void)replaceCurrentItemWithPlayerItem:(nullable AVPlayerItem *)item { Stop(__func__); }
- (AVPlayerActionAtItemEnd)actionAtItemEnd { Stop(__func__); }
- (void)setActionAtItemEnd:(AVPlayerActionAtItemEnd)value { Stop(__func__); }
- (CMTime)currentTime { Stop(__func__); }
- (void)seekToDate:(nonnull NSDate *)date { Stop(__func__); }
- (void)seekToDate:(nonnull NSDate *)date completionHandler:(nonnull void (^)(BOOL))completionHandler { Stop(__func__); }
- (void)seekToTime:(CMTime)time { Stop(__func__); }
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter { Stop(__func__); }
- (void)seekToTime:(CMTime)time completionHandler:(nonnull void (^)(BOOL))completionHandler { Stop(__func__); }
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter completionHandler:(nonnull void (^)(BOOL))completionHandler { Stop(__func__); }
- (BOOL)automaticallyWaitsToMinimizeStalling { Stop(__func__); }
- (void)setAutomaticallyWaitsToMinimizeStalling:(BOOL)value { Stop(__func__); }
- (void)setRate:(float)rate time:(CMTime)itemTime atHostTime:(CMTime)hostClockTime { Stop(__func__); }
- (void)prerollAtRate:(float)rate completionHandler:(nullable void (^)(BOOL))completionHandler { Stop(__func__); }
- (void)cancelPendingPrerolls { Stop(__func__); }
- (CMClockRef)sourceClock { Stop(__func__); }
- (void)setSourceClock:(CMClockRef)value { Stop(__func__); }
- (nonnull id)addPeriodicTimeObserverForInterval:(CMTime)interval queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(CMTime))block { Stop(__func__); }
- (nonnull id)addBoundaryTimeObserverForTimes:(nonnull NSArray<NSValue *> *)times queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block { Stop(__func__); }
- (void)removeTimeObserver:(nonnull id)observer { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
- (BOOL)isMuted { Stop(__func__); }
- (void)setMuted:(BOOL)value { Stop(__func__); }
- (BOOL)appliesMediaSelectionCriteriaAutomatically { Stop(__func__); }
- (void)setAppliesMediaSelectionCriteriaAutomatically:(BOOL)value { Stop(__func__); }
- (void)setMediaSelectionCriteria:(nullable AVPlayerMediaSelectionCriteria *)criteria forMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (nullable AVPlayerMediaSelectionCriteria *)mediaSelectionCriteriaForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic { Stop(__func__); }
- (NSString *)audioOutputDeviceUniqueID { Stop(__func__); }
- (void)setAudioOutputDeviceUniqueID:(NSString *)value { Stop(__func__); }
- (BOOL)allowsExternalPlayback { Stop(__func__); }
- (void)setAllowsExternalPlayback:(BOOL)value { Stop(__func__); }
- (BOOL)isExternalPlaybackActive { Stop(__func__); }
- (BOOL)outputObscuredDueToInsufficientExternalProtection { Stop(__func__); }
+ (BOOL)eligibleForHDRPlayback { Stop(__func__); }
- (uint64_t)preferredVideoDecoderGPURegistryID { Stop(__func__); }
- (void)setPreferredVideoDecoderGPURegistryID:(uint64_t)value { Stop(__func__); }
- (BOOL)preventsDisplaySleepDuringVideoPlayback { Stop(__func__); }
- (void)setPreventsDisplaySleepDuringVideoPlayback:(BOOL)value { Stop(__func__); }
- (AVPlayerAudiovisualBackgroundPlaybackPolicy)audiovisualBackgroundPlaybackPolicy { Stop(__func__); }
- (void)setAudiovisualBackgroundPlaybackPolicy:(AVPlayerAudiovisualBackgroundPlaybackPolicy)value { Stop(__func__); }
- (AVPlayerPlaybackCoordinator *)playbackCoordinator { Stop(__func__); }
- (AVPlayerVideoOutput *)videoOutput { Stop(__func__); }
- (void)setVideoOutput:(AVPlayerVideoOutput *)value { Stop(__func__); }
- (AVPlayerNetworkResourcePriority)networkResourcePriority { Stop(__func__); }
- (void)setNetworkResourcePriority:(AVPlayerNetworkResourcePriority)value { Stop(__func__); }
+ (BOOL)isObservationEnabled { Stop(__func__); }
+ (void)setObservationEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)allowsCaptureOfClearKeyVideo { Stop(__func__); }
- (void)setAllowsCaptureOfClearKeyVideo:(BOOL)value { Stop(__func__); }
- (BOOL)isClosedCaptionDisplayEnabled { Stop(__func__); }
- (void)setClosedCaptionDisplayEnabled:(BOOL)value { Stop(__func__); }
- (CMClockRef)masterClock { Stop(__func__); }
- (void)setMasterClock:(CMClockRef)value { Stop(__func__); }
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

@implementation AVPlayerItem
+ (nonnull instancetype)playerItemWithURL:(nonnull NSURL *)URL { Stop(__func__); }
+ (nonnull instancetype)playerItemWithAsset:(nonnull AVAsset *)asset { Stop(__func__); }
+ (nonnull instancetype)playerItemWithAsset:(nonnull AVAsset *)asset automaticallyLoadedAssetKeys:(nullable NSArray<NSString *> *)automaticallyLoadedAssetKeys { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL { Stop(__func__); }
- (nonnull instancetype)initWithAsset:(nonnull AVAsset *)asset { Stop(__func__); }
- (nonnull instancetype)initWithAsset:(nonnull AVAsset *)asset automaticallyLoadedAssetKeys:(nullable NSArray<NSString *> *)automaticallyLoadedAssetKeys { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)copy { Stop(__func__); }
- (AVPlayerItemStatus)status { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (BOOL)automaticallyHandlesInterstitialEvents { Stop(__func__); }
- (void)setAutomaticallyHandlesInterstitialEvents:(BOOL)value { Stop(__func__); }
- (AVPlayerItem *)templatePlayerItem { Stop(__func__); }
- (NSString *)interstitialEventIdentifier { Stop(__func__); }
- (AVAsset *)asset { Stop(__func__); }
- (NSArray<AVPlayerItemTrack *> *)tracks { Stop(__func__); }
- (CMTime)duration { Stop(__func__); }
- (CGSize)presentationSize { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)timedMetadata { Stop(__func__); }
- (NSArray<NSString *> *)automaticallyLoadedAssetKeys { Stop(__func__); }
- (BOOL)canPlayFastForward { Stop(__func__); }
- (BOOL)canPlaySlowForward { Stop(__func__); }
- (BOOL)canPlayReverse { Stop(__func__); }
- (BOOL)canPlaySlowReverse { Stop(__func__); }
- (BOOL)canPlayFastReverse { Stop(__func__); }
- (BOOL)canStepForward { Stop(__func__); }
- (BOOL)canStepBackward { Stop(__func__); }
- (CMTime)configuredTimeOffsetFromLive { Stop(__func__); }
- (void)setConfiguredTimeOffsetFromLive:(CMTime)value { Stop(__func__); }
- (CMTime)recommendedTimeOffsetFromLive { Stop(__func__); }
- (BOOL)automaticallyPreservesTimeOffsetFromLive { Stop(__func__); }
- (void)setAutomaticallyPreservesTimeOffsetFromLive:(BOOL)value { Stop(__func__); }
- (CMTime)currentTime { Stop(__func__); }
- (CMTime)forwardPlaybackEndTime { Stop(__func__); }
- (void)setForwardPlaybackEndTime:(CMTime)value { Stop(__func__); }
- (CMTime)reversePlaybackEndTime { Stop(__func__); }
- (void)setReversePlaybackEndTime:(CMTime)value { Stop(__func__); }
- (NSArray<NSValue *> *)seekableTimeRanges { Stop(__func__); }
- (void)seekToTime:(CMTime)time completionHandler:(void (^ _Nullable)(BOOL))completionHandler { Stop(__func__); }
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter completionHandler:(void (^ _Nullable)(BOOL))completionHandler { Stop(__func__); }
- (void)cancelPendingSeeks { Stop(__func__); }
- (nullable NSDate *)currentDate { Stop(__func__); }
- (BOOL)seekToDate:(nonnull NSDate *)date completionHandler:(void (^ _Nullable)(BOOL))completionHandler { Stop(__func__); }
- (void)stepByCount:(NSInteger)stepCount { Stop(__func__); }
- (CMTimebaseRef)timebase { Stop(__func__); }
- (AVVideoComposition *)videoComposition { Stop(__func__); }
- (void)setVideoComposition:(AVVideoComposition *)value { Stop(__func__); }
- (id<AVVideoCompositing>)customVideoCompositor { Stop(__func__); }
- (BOOL)seekingWaitsForVideoCompositionRendering { Stop(__func__); }
- (void)setSeekingWaitsForVideoCompositionRendering:(BOOL)value { Stop(__func__); }
- (NSArray<AVTextStyleRule *> *)textStyleRules { Stop(__func__); }
- (void)setTextStyleRules:(NSArray<AVTextStyleRule *> *)value { Stop(__func__); }
- (AVVideoApertureMode)videoApertureMode { Stop(__func__); }
- (void)setVideoApertureMode:(AVVideoApertureMode)value { Stop(__func__); }
- (BOOL)appliesPerFrameHDRDisplayMetadata { Stop(__func__); }
- (void)setAppliesPerFrameHDRDisplayMetadata:(BOOL)value { Stop(__func__); }
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { Stop(__func__); }
- (void)setAudioTimePitchAlgorithm:(AVAudioTimePitchAlgorithm)value { Stop(__func__); }
- (BOOL)isAudioSpatializationAllowed { Stop(__func__); }
- (void)setAudioSpatializationAllowed:(BOOL)value { Stop(__func__); }
- (AVAudioSpatializationFormats)allowedAudioSpatializationFormats { Stop(__func__); }
- (void)setAllowedAudioSpatializationFormats:(AVAudioSpatializationFormats)value { Stop(__func__); }
- (AVAudioMix *)audioMix { Stop(__func__); }
- (void)setAudioMix:(AVAudioMix *)value { Stop(__func__); }
- (NSArray<NSValue *> *)loadedTimeRanges { Stop(__func__); }
- (BOOL)isPlaybackLikelyToKeepUp { Stop(__func__); }
- (BOOL)isPlaybackBufferFull { Stop(__func__); }
- (BOOL)isPlaybackBufferEmpty { Stop(__func__); }
- (BOOL)canUseNetworkResourcesForLiveStreamingWhilePaused { Stop(__func__); }
- (void)setCanUseNetworkResourcesForLiveStreamingWhilePaused:(BOOL)value { Stop(__func__); }
- (NSTimeInterval)preferredForwardBufferDuration { Stop(__func__); }
- (void)setPreferredForwardBufferDuration:(NSTimeInterval)value { Stop(__func__); }
- (double)preferredPeakBitRate { Stop(__func__); }
- (void)setPreferredPeakBitRate:(double)value { Stop(__func__); }
- (double)preferredPeakBitRateForExpensiveNetworks { Stop(__func__); }
- (void)setPreferredPeakBitRateForExpensiveNetworks:(double)value { Stop(__func__); }
- (CGSize)preferredMaximumResolution { Stop(__func__); }
- (void)setPreferredMaximumResolution:(CGSize)value { Stop(__func__); }
- (CGSize)preferredMaximumResolutionForExpensiveNetworks { Stop(__func__); }
- (void)setPreferredMaximumResolutionForExpensiveNetworks:(CGSize)value { Stop(__func__); }
- (BOOL)startsOnFirstEligibleVariant { Stop(__func__); }
- (void)setStartsOnFirstEligibleVariant:(BOOL)value { Stop(__func__); }
- (AVVariantPreferences)variantPreferences { Stop(__func__); }
- (void)setVariantPreferences:(AVVariantPreferences)value { Stop(__func__); }
- (void)selectMediaOption:(nullable AVMediaSelectionOption *)mediaSelectionOption inMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (void)selectMediaOptionAutomaticallyInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (AVMediaSelection *)currentMediaSelection { Stop(__func__); }
- (nonnull NSArray<AVMediaSelectionOption *> *)selectableMediaSelectionOptionsInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (NSArray<AVCustomMediaSelectionScheme *> *)preferredCustomMediaSelectionSchemes { Stop(__func__); }
- (void)setPreferredCustomMediaSelectionSchemes:(NSArray<AVCustomMediaSelectionScheme *> *)value { Stop(__func__); }
- (void)selectMediaPresentationLanguage:(nonnull NSString *)language forMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (nullable NSString *)selectedMediaPresentationLanguageForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (void)selectMediaPresentationSetting:(nonnull AVMediaPresentationSetting *)mediaPresentationSetting forMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (nonnull NSDictionary<AVMediaPresentationSelector *,id> *)selectedMediaPresentationSettingsForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (nonnull NSDictionary<AVMediaPresentationSelector *,id> *)effectiveMediaPresentationSettingsForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (nullable AVPlayerItemAccessLog *)accessLog { Stop(__func__); }
- (nullable AVPlayerItemErrorLog *)errorLog { Stop(__func__); }
- (void)fetchAccessLogWithCompletionHandler:(nonnull void (^)(AVPlayerItemAccessLog * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchErrorLogWithCompletionHandler:(nonnull void (^)(AVPlayerItemErrorLog * _Nullable))completionHandler { Stop(__func__); }
- (void)addOutput:(nonnull AVPlayerItemOutput *)output { Stop(__func__); }
- (void)removeOutput:(nonnull AVPlayerItemOutput *)output { Stop(__func__); }
- (NSArray<AVPlayerItemOutput *> *)outputs { Stop(__func__); }
- (void)addMediaDataCollector:(nonnull AVPlayerItemMediaDataCollector *)collector { Stop(__func__); }
- (void)removeMediaDataCollector:(nonnull AVPlayerItemMediaDataCollector *)collector { Stop(__func__); }
- (NSArray<AVPlayerItemMediaDataCollector *> *)mediaDataCollectors { Stop(__func__); }
- (void)seekToTime:(CMTime)time { Stop(__func__); }
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter { Stop(__func__); }
- (BOOL)seekToDate:(nonnull NSDate *)date { Stop(__func__); }
- (nullable AVMediaSelectionOption *)selectedMediaOptionInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup { Stop(__func__); }
- (AVPlayerItemIntegratedTimeline *)integratedTimeline { Stop(__func__); }
- (BOOL)isAuthorizationRequiredForPlayback { Stop(__func__); }
- (BOOL)isApplicationAuthorizedForPlayback { Stop(__func__); }
- (BOOL)isContentAuthorizedForPlayback { Stop(__func__); }
- (void)requestContentAuthorizationAsynchronouslyWithTimeoutInterval:(NSTimeInterval)timeoutInterval completionHandler:(nonnull void (^)(void))handler { Stop(__func__); }
- (void)cancelContentAuthorizationRequest { Stop(__func__); }
- (AVContentAuthorizationStatus)contentAuthorizationRequestStatus { Stop(__func__); }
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

@implementation AVPlayerItemLegibleOutput
- (void)setDelegate:(nullable id<AVPlayerItemLegibleOutputPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue { Stop(__func__); }
- (id<AVPlayerItemLegibleOutputPushDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)delegateQueue { Stop(__func__); }
- (NSTimeInterval)advanceIntervalForDelegateInvocation { Stop(__func__); }
- (void)setAdvanceIntervalForDelegateInvocation:(NSTimeInterval)value { Stop(__func__); }
- (nonnull instancetype)initWithMediaSubtypesForNativeRepresentation:(nonnull NSArray<NSNumber *> *)subtypes { Stop(__func__); }
- (AVPlayerItemLegibleOutputTextStylingResolution)textStylingResolution { Stop(__func__); }
- (void)setTextStylingResolution:(AVPlayerItemLegibleOutputTextStylingResolution)value { Stop(__func__); }
@end

@implementation AVPlayerItemMediaDataCollector
@end

@implementation AVPlayerItemMetadataCollector
- (nonnull instancetype)initWithIdentifiers:(nullable NSArray<NSString *> *)identifiers classifyingLabels:(nullable NSArray<NSString *> *)classifyingLabels { Stop(__func__); }
- (void)setDelegate:(nullable id<AVPlayerItemMetadataCollectorPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue { Stop(__func__); }
- (id<AVPlayerItemMetadataCollectorPushDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)delegateQueue { Stop(__func__); }
@end

@implementation AVPlayerItemMetadataOutput
- (nonnull instancetype)initWithIdentifiers:(nullable NSArray<NSString *> *)identifiers { Stop(__func__); }
- (void)setDelegate:(nullable id<AVPlayerItemMetadataOutputPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue { Stop(__func__); }
- (id<AVPlayerItemMetadataOutputPushDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)delegateQueue { Stop(__func__); }
- (NSTimeInterval)advanceIntervalForDelegateInvocation { Stop(__func__); }
- (void)setAdvanceIntervalForDelegateInvocation:(NSTimeInterval)value { Stop(__func__); }
@end

@implementation AVPlayerItemOutput
- (CMTime)itemTimeForHostTime:(CFTimeInterval)hostTimeInSeconds { Stop(__func__); }
- (CMTime)itemTimeForMachAbsoluteTime:(int64_t)machAbsoluteTime { Stop(__func__); }
- (CMTime)itemTimeForCVTimeStamp:(CVTimeStamp)timestamp { Stop(__func__); }
- (BOOL)suppressesPlayerRendering { Stop(__func__); }
- (void)setSuppressesPlayerRendering:(BOOL)value { Stop(__func__); }
@end

@implementation AVPlayerItemRenderedLegibleOutput
- (nonnull instancetype)initWithVideoDisplaySize:(CGSize)videoDisplaySize { Stop(__func__); }
- (void)setDelegate:(nullable id<AVPlayerItemRenderedLegibleOutputPushDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue { Stop(__func__); }
- (id<AVPlayerItemRenderedLegibleOutputPushDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)delegateQueue { Stop(__func__); }
- (NSTimeInterval)advanceIntervalForDelegateInvocation { Stop(__func__); }
- (void)setAdvanceIntervalForDelegateInvocation:(NSTimeInterval)value { Stop(__func__); }
- (CGSize)videoDisplaySize { Stop(__func__); }
- (void)setVideoDisplaySize:(CGSize)value { Stop(__func__); }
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

@implementation AVPlayerItemTrack
- (AVAssetTrack *)assetTrack { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (float)currentVideoFrameRate { Stop(__func__); }
- (NSString *)videoFieldMode { Stop(__func__); }
- (void)setVideoFieldMode:(NSString *)value { Stop(__func__); }
@end

@implementation AVPlayerItemVideoOutput
- (nonnull instancetype)initWithPixelBufferAttributes:(nullable NSDictionary<NSString *,id> *)pixelBufferAttributes { Stop(__func__); }
- (nonnull instancetype)initWithOutputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings { Stop(__func__); }
- (BOOL)hasNewPixelBufferForItemTime:(CMTime)itemTime { Stop(__func__); }
- (nullable CVPixelBufferRef)copyPixelBufferForItemTime:(CMTime)itemTime itemTimeForDisplay:(nullable CMTime *)outItemTimeForDisplay { Stop(__func__); }
- (void)setDelegate:(nullable id<AVPlayerItemOutputPullDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue { Stop(__func__); }
- (void)requestNotificationOfMediaDataChangeWithAdvanceInterval:(NSTimeInterval)interval { Stop(__func__); }
- (id<AVPlayerItemOutputPullDelegate>)delegate { Stop(__func__); }
- (dispatch_queue_t)delegateQueue { Stop(__func__); }
@end

@implementation AVPlayerLayer
+ (nonnull AVPlayerLayer *)playerLayerWithPlayer:(nullable AVPlayer *)player { Stop(__func__); }
- (AVPlayer *)player { Stop(__func__); }
- (void)setPlayer:(AVPlayer *)value { Stop(__func__); }
- (AVLayerVideoGravity)videoGravity { Stop(__func__); }
- (void)setVideoGravity:(AVLayerVideoGravity)value { Stop(__func__); }
- (BOOL)isReadyForDisplay { Stop(__func__); }
- (CGRect)videoRect { Stop(__func__); }
- (NSDictionary<NSString *,id> *)pixelBufferAttributes { Stop(__func__); }
- (void)setPixelBufferAttributes:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (nullable CVPixelBufferRef)copyDisplayedPixelBuffer { Stop(__func__); }
- (void)setCaptionPreviewProfileID:(nonnull NSString *)profileID position:(CGPoint)position text:(nullable NSString *)text { Stop(__func__); }
- (void)stopShowingCaptionPreview { Stop(__func__); }
@end

@implementation AVPlayerLooper
+ (nonnull instancetype)playerLooperWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange { Stop(__func__); }
+ (nonnull instancetype)playerLooperWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop { Stop(__func__); }
- (nonnull instancetype)initWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange { Stop(__func__); }
- (nonnull instancetype)initWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange existingItemsOrdering:(AVPlayerLooperItemOrdering)itemOrdering { Stop(__func__); }
- (AVPlayerLooperStatus)status { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (void)disableLooping { Stop(__func__); }
- (NSInteger)loopCount { Stop(__func__); }
- (NSArray<AVPlayerItem *> *)loopingPlayerItems { Stop(__func__); }
@end

@implementation AVPlayerMediaSelectionCriteria
- (NSArray<NSString *> *)preferredLanguages { Stop(__func__); }
- (NSArray<AVMediaCharacteristic> *)preferredMediaCharacteristics { Stop(__func__); }
- (NSArray<AVMediaCharacteristic> *)principalMediaCharacteristics { Stop(__func__); }
- (nonnull instancetype)initWithPreferredLanguages:(nullable NSArray<NSString *> *)preferredLanguages preferredMediaCharacteristics:(nullable NSArray<AVMediaCharacteristic> *)preferredMediaCharacteristics { Stop(__func__); }
- (nonnull instancetype)initWithPrincipalMediaCharacteristics:(nullable NSArray<AVMediaCharacteristic> *)principalMediaCharacteristics preferredLanguages:(nullable NSArray<NSString *> *)preferredLanguages preferredMediaCharacteristics:(nullable NSArray<AVMediaCharacteristic> *)preferredMediaCharacteristics { Stop(__func__); }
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

@implementation AVQueuePlayer
+ (nonnull instancetype)queuePlayerWithItems:(nonnull NSArray<AVPlayerItem *> *)items { Stop(__func__); }
- (nonnull instancetype)initWithItems:(nonnull NSArray<AVPlayerItem *> *)items { Stop(__func__); }
- (nonnull NSArray<AVPlayerItem *> *)items { Stop(__func__); }
- (void)advanceToNextItem { Stop(__func__); }
- (BOOL)canInsertItem:(nonnull AVPlayerItem *)item afterItem:(nullable AVPlayerItem *)afterItem { Stop(__func__); }
- (void)insertItem:(nonnull AVPlayerItem *)item afterItem:(nullable AVPlayerItem *)afterItem { Stop(__func__); }
- (void)removeItem:(nonnull AVPlayerItem *)item { Stop(__func__); }
- (void)removeAllItems { Stop(__func__); }
@end

@implementation AVRenderedCaptionImage
- (CVPixelBufferRef)pixelBuffer { Stop(__func__); }
- (CGPoint)position { Stop(__func__); }
@end

@implementation AVRouteDetector
- (BOOL)isRouteDetectionEnabled { Stop(__func__); }
- (void)setRouteDetectionEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)multipleRoutesDetected { Stop(__func__); }
@end

@implementation AVSampleBufferAudioRenderer
- (AVQueuedSampleBufferRenderingStatus)status { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (NSString *)audioOutputDeviceUniqueID { Stop(__func__); }
- (void)setAudioOutputDeviceUniqueID:(NSString *)value { Stop(__func__); }
- (AVAudioTimePitchAlgorithm)audioTimePitchAlgorithm { Stop(__func__); }
- (void)setAudioTimePitchAlgorithm:(AVAudioTimePitchAlgorithm)value { Stop(__func__); }
- (AVAudioSpatializationFormats)allowedAudioSpatializationFormats { Stop(__func__); }
- (void)setAllowedAudioSpatializationFormats:(AVAudioSpatializationFormats)value { Stop(__func__); }
- (void)enqueueSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer { Stop(__func__); }
- (void)flush { Stop(__func__); }
- (BOOL)isReadyForMoreMediaData { Stop(__func__); }
- (void)requestMediaDataWhenReadyOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block { Stop(__func__); }
- (void)stopRequestingMediaData { Stop(__func__); }
- (BOOL)hasSufficientMediaDataForReliablePlaybackStart { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
- (BOOL)isMuted { Stop(__func__); }
- (void)setMuted:(BOOL)value { Stop(__func__); }
- (void)flushFromSourceTime:(CMTime)time completionHandler:(nonnull void (^)(BOOL))completionHandler { Stop(__func__); }
- (CMTimebaseRef)timebase { Stop(__func__); }
@end

@implementation AVSampleBufferDisplayLayer
- (CMTimebaseRef)controlTimebase { Stop(__func__); }
- (void)setControlTimebase:(CMTimebaseRef)value { Stop(__func__); }
- (AVLayerVideoGravity)videoGravity { Stop(__func__); }
- (void)setVideoGravity:(AVLayerVideoGravity)value { Stop(__func__); }
- (BOOL)isReadyForDisplay { Stop(__func__); }
- (CMTimebaseRef)timebase { Stop(__func__); }
- (AVQueuedSampleBufferRenderingStatus)status { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (void)enqueueSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer { Stop(__func__); }
- (void)flush { Stop(__func__); }
- (void)flushAndRemoveImage { Stop(__func__); }
- (BOOL)requiresFlushToResumeDecoding { Stop(__func__); }
- (BOOL)isReadyForMoreMediaData { Stop(__func__); }
- (void)requestMediaDataWhenReadyOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block { Stop(__func__); }
- (void)stopRequestingMediaData { Stop(__func__); }
- (BOOL)hasSufficientMediaDataForReliablePlaybackStart { Stop(__func__); }
- (BOOL)preventsCapture { Stop(__func__); }
- (void)setPreventsCapture:(BOOL)value { Stop(__func__); }
- (BOOL)preventsDisplaySleepDuringVideoPlayback { Stop(__func__); }
- (void)setPreventsDisplaySleepDuringVideoPlayback:(BOOL)value { Stop(__func__); }
- (BOOL)outputObscuredDueToInsufficientExternalProtection { Stop(__func__); }
- (AVSampleBufferVideoRenderer *)sampleBufferRenderer { Stop(__func__); }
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

@implementation AVSampleBufferRenderSynchronizer
- (CMTimebaseRef)timebase { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (CMTime)currentTime { Stop(__func__); }
- (void)setRate:(float)rate time:(CMTime)time { Stop(__func__); }
- (void)setRate:(float)rate time:(CMTime)time atHostTime:(CMTime)hostTime { Stop(__func__); }
- (BOOL)delaysRateChangeUntilHasSufficientMediaData { Stop(__func__); }
- (void)setDelaysRateChangeUntilHasSufficientMediaData:(BOOL)value { Stop(__func__); }
- (NSArray<__kindof id<AVQueuedSampleBufferRendering>> *)renderers { Stop(__func__); }
- (void)addRenderer:(nonnull id<AVQueuedSampleBufferRendering>)renderer { Stop(__func__); }
- (void)removeRenderer:(nonnull id<AVQueuedSampleBufferRendering>)renderer atTime:(CMTime)time completionHandler:(nullable void (^)(BOOL))completionHandler { Stop(__func__); }
- (nonnull id)addPeriodicTimeObserverForInterval:(CMTime)interval queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(CMTime))block { Stop(__func__); }
- (nonnull id)addBoundaryTimeObserverForTimes:(nonnull NSArray<NSValue *> *)times queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block { Stop(__func__); }
- (void)removeTimeObserver:(nonnull id)observer { Stop(__func__); }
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

@implementation AVSampleBufferVideoRenderer
- (AVQueuedSampleBufferRenderingStatus)status { Stop(__func__); }
- (NSError *)error { Stop(__func__); }
- (BOOL)requiresFlushToResumeDecoding { Stop(__func__); }
- (void)flushWithRemovalOfDisplayedImage:(BOOL)removeDisplayedImage completionHandler:(nullable void (^)(void))handler { Stop(__func__); }
- (void)enqueueSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer { Stop(__func__); }
- (void)flush { Stop(__func__); }
- (BOOL)isReadyForMoreMediaData { Stop(__func__); }
- (void)requestMediaDataWhenReadyOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block { Stop(__func__); }
- (void)stopRequestingMediaData { Stop(__func__); }
- (BOOL)hasSufficientMediaDataForReliablePlaybackStart { Stop(__func__); }
- (nullable CVPixelBufferRef)copyDisplayedPixelBuffer { Stop(__func__); }
- (void)expectMinimumUpcomingSampleBufferPresentationTime:(CMTime)minimumUpcomingPresentationTime { Stop(__func__); }
- (void)expectMonotonicallyIncreasingUpcomingSampleBufferPresentationTimes { Stop(__func__); }
- (void)resetUpcomingSampleBufferPresentationTimeExpectations { Stop(__func__); }
- (NSDictionary<NSString *,id> *)recommendedPixelBufferAttributes { Stop(__func__); }
- (void)loadVideoPerformanceMetricsWithCompletionHandler:(nonnull void (^)(AVVideoPerformanceMetrics * _Nullable_result))completionHandler { Stop(__func__); }
- (CMTimebaseRef)timebase { Stop(__func__); }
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

@implementation AVTimedMetadataGroup
- (nonnull instancetype)initWithItems:(nonnull NSArray<AVMetadataItem *> *)items timeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (nullable instancetype)initWithSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (NSArray<AVMetadataItem *> *)items { Stop(__func__); }
- (nullable CMMetadataFormatDescriptionRef)copyFormatDescription { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVURLAsset
+ (nonnull NSArray<AVFileType> *)audiovisualTypes { Stop(__func__); }
+ (nonnull NSArray<NSString *> *)audiovisualMIMETypes { Stop(__func__); }
+ (NSArray<UTType *> *)audiovisualContentTypes { Stop(__func__); }
+ (BOOL)isPlayableExtendedMIMEType:(nonnull NSString *)extendedMIMEType { Stop(__func__); }
+ (nonnull instancetype)URLAssetWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (NSUUID *)httpSessionIdentifier { Stop(__func__); }
- (AVAssetResourceLoader *)resourceLoader { Stop(__func__); }
- (AVAssetCache *)assetCache { Stop(__func__); }
- (nullable AVAssetTrack *)compatibleTrackForCompositionTrack:(nonnull AVCompositionTrack *)compositionTrack { Stop(__func__); }
- (void)findCompatibleTrackForCompositionTrack:(nonnull AVCompositionTrack *)compositionTrack completionHandler:(nonnull void (^)(AVAssetTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSArray<AVAssetVariant *> *)variants { Stop(__func__); }
- (AVMediaExtensionProperties *)mediaExtensionProperties { Stop(__func__); }
- (NSURL *)sidecarURL { Stop(__func__); }
- (BOOL)mayRequireContentKeysForMediaDataProcessing { Stop(__func__); }
+ (void)setUpConnectionForURL:(nonnull NSURL *)url options:(NSDictionary<NSString *,id> * _Nullable)options completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (NSArray<NSString *> *)readableTypeIdentifiersForItemProvider { Stop(__func__); }
+ (nullable instancetype)objectWithItemProviderData:(nonnull NSData *)data typeIdentifier:(nonnull NSString *)typeIdentifier error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (NSArray<NSString *> *)writableTypeIdentifiersForItemProvider { Stop(__func__); }
- (nullable NSProgress *)loadDataWithTypeIdentifier:(nonnull NSString *)typeIdentifier forItemProviderCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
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

@implementation AVVideoPerformanceMetrics
- (NSInteger)totalNumberOfFrames { Stop(__func__); }
- (NSInteger)numberOfDroppedFrames { Stop(__func__); }
- (NSInteger)numberOfCorruptedFrames { Stop(__func__); }
- (NSInteger)numberOfFramesDisplayedUsingOptimizedCompositing { Stop(__func__); }
- (NSTimeInterval)totalAccumulatedFrameDelay { Stop(__func__); }
@end

@implementation AVZoomRange
- (CGFloat)minZoomFactor { Stop(__func__); }
- (CGFloat)maxZoomFactor { Stop(__func__); }
- (BOOL)containsZoomFactor:(CGFloat)zoomFactor { Stop(__func__); }
@end

@implementation NSCoder (AVFoundationPlaceholders)
- (void)encodeCMTime:(CMTime)time forKey:(nonnull NSString *)key { Stop(__func__); }
- (CMTime)decodeCMTimeForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)encodeCMTimeRange:(CMTimeRange)timeRange forKey:(nonnull NSString *)key { Stop(__func__); }
- (CMTimeRange)decodeCMTimeRangeForKey:(nonnull NSString *)key { Stop(__func__); }
- (void)encodeCMTimeMapping:(CMTimeMapping)timeMapping forKey:(nonnull NSString *)key { Stop(__func__); }
- (CMTimeMapping)decodeCMTimeMappingForKey:(nonnull NSString *)key { Stop(__func__); }
@end

@implementation NSValue (AVFoundationPlaceholders)
+ (NSValue *)valueWithCMVideoDimensions:(CMVideoDimensions)dimensions { Stop(__func__); }
- (CMVideoDimensions)CMVideoDimensionsValue { Stop(__func__); }
+ (nonnull NSValue *)valueWithCMTime:(CMTime)time { Stop(__func__); }
- (CMTime)CMTimeValue { Stop(__func__); }
+ (nonnull NSValue *)valueWithCMTimeRange:(CMTimeRange)timeRange { Stop(__func__); }
- (CMTimeRange)CMTimeRangeValue { Stop(__func__); }
+ (nonnull NSValue *)valueWithCMTimeMapping:(CMTimeMapping)timeMapping { Stop(__func__); }
- (CMTimeMapping)CMTimeMappingValue { Stop(__func__); }
@end
