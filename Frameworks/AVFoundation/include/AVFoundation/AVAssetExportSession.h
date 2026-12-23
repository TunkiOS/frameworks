#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVAudioProcessingSettings.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>
#import <CoreGraphics/CoreGraphics.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A small file for slow networks.
extern NSString *const _Nonnull AVAssetExportPresetLowQuality API_AVAILABLE(macos(10.11), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// A file for wireless networks.
extern NSString *const _Nonnull AVAssetExportPresetMediumQuality API_AVAILABLE(macos(10.11), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 as good as the source allows.
extern NSString *const _Nonnull AVAssetExportPresetHighestQuality API_AVAILABLE(macos(10.11), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC as good as the source allows.
extern NSString *const _Nonnull AVAssetExportPresetHEVCHighestQuality API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC as good as the source allows, with transparency.
extern NSString *const _Nonnull AVAssetExportPresetHEVCHighestQualityWithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 with pictures of at most 640x480.
extern NSString *const _Nonnull AVAssetExportPreset640x480 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 with pictures of at most 960x540.
extern NSString *const _Nonnull AVAssetExportPreset960x540 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 with pictures of at most 1280x720.
extern NSString *const _Nonnull AVAssetExportPreset1280x720 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 with pictures of at most 1920x1080.
extern NSString *const _Nonnull AVAssetExportPreset1920x1080 API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 with pictures of at most 3840x2160.
extern NSString *const _Nonnull AVAssetExportPreset3840x2160 API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC with pictures of at most 1920x1080.
extern NSString *const _Nonnull AVAssetExportPresetHEVC1920x1080 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC with pictures of at most 1920x1080, with transparency.
extern NSString *const _Nonnull AVAssetExportPresetHEVC1920x1080WithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC with pictures of at most 3840x2160.
extern NSString *const _Nonnull AVAssetExportPresetHEVC3840x2160 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC with pictures of at most 3840x2160, with transparency.
extern NSString *const _Nonnull AVAssetExportPresetHEVC3840x2160WithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC with pictures of at most 4320x2160.
extern NSString *const _Nonnull AVAssetExportPresetHEVC4320x2160 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// HEVC with pictures of at most 7680x4320.
extern NSString *const _Nonnull AVAssetExportPresetHEVC7680x4320 API_AVAILABLE(macos(12.1), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// HEVC for two eyes, with pictures of at most 960x960 for each. Not offered here.
extern NSString *const _Nonnull AVAssetExportPresetMVHEVC960x960 API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// HEVC for two eyes, with pictures of at most 1440x1440 for each. Not offered here.
extern NSString *const _Nonnull AVAssetExportPresetMVHEVC1440x1440 API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// HEVC for two eyes, with pictures of at most 4320x4320 for each. Not offered here.
extern NSString *const _Nonnull AVAssetExportPresetMVHEVC4320x4320 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// HEVC for two eyes, with pictures of at most 7680x7680 for each. Not offered here.
extern NSString *const _Nonnull AVAssetExportPresetMVHEVC7680x7680 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// Only the sound, as AAC.
extern NSString *const _Nonnull AVAssetExportPresetAppleM4A API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The coded samples as they are.
extern NSString *const _Nonnull AVAssetExportPresetPassthrough API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// ProRes 422 with plain sound.
extern NSString *const _Nonnull AVAssetExportPresetAppleProRes422LPCM API_AVAILABLE(macos(10.7), ios(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// ProRes 4444 with plain sound.
extern NSString *const _Nonnull AVAssetExportPresetAppleProRes4444LPCM API_AVAILABLE(macos(10.15), ios(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// A file for the devices or networks of this kind: Cellular.
extern NSString *const _Nonnull AVAssetExportPresetAppleM4VCellular API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// A file for the devices or networks of this kind: iPod.
extern NSString *const _Nonnull AVAssetExportPresetAppleM4ViPod API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// A file for the devices or networks of this kind: 480pSD.
extern NSString *const _Nonnull AVAssetExportPresetAppleM4V480pSD API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// A file for the devices or networks of this kind: AppleTV.
extern NSString *const _Nonnull AVAssetExportPresetAppleM4VAppleTV API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// A file for the devices or networks of this kind: WiFi.
extern NSString *const _Nonnull AVAssetExportPresetAppleM4VWiFi API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// A file for the devices or networks of this kind: 720pHD.
extern NSString *const _Nonnull AVAssetExportPresetAppleM4V720pHD API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// A file for the devices or networks of this kind: 1080pHD.
extern NSString *const _Nonnull AVAssetExportPresetAppleM4V1080pHD API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@class AVAsset;
@class AVAssetExportSessionInternal;
@class AVAudioMix;
@class AVVideoComposition;
@class AVMetadataItemFilter;
@protocol AVVideoCompositing;
@class AVMetadataItem;
enum __attribute__((enum_extensibility(open))) AVAssetExportSessionStatus : NSInteger;
typedef enum AVAssetExportSessionStatus AVAssetExportSessionStatus;

/// How far an export is.
enum AVAssetExportSessionStatus : NSInteger {
    /// It wasn't started.
    AVAssetExportSessionStatusUnknown = 0,
    /// It is about to start.
    AVAssetExportSessionStatusWaiting = 1,
    /// It is writing.
    AVAssetExportSessionStatusExporting = 2,
    /// The file is there.
    AVAssetExportSessionStatusCompleted = 3,
    /// It went wrong.
    AVAssetExportSessionStatusFailed = 4,
    /// It was stopped.
    AVAssetExportSessionStatusCancelled = 5
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAssetTrackGroupOutputHandling : NSUInteger;
typedef enum AVAssetTrackGroupOutputHandling AVAssetTrackGroupOutputHandling;

/// What an export does with tracks that are alternatives.
enum API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos) AVAssetTrackGroupOutputHandling : NSUInteger {
    /// Mixes the one that is played.
    AVAssetTrackGroupOutputHandlingNone = 0UL,
    /// Keeps them apart if the preset can.
    AVAssetTrackGroupOutputHandlingPreserveAlternateTracks = (1UL << 0),
    /// What holds if nothing is asked for.
    AVAssetTrackGroupOutputHandlingDefaultPolicy = AVAssetTrackGroupOutputHandlingNone
};
/// Why an export can't go on where it stopped.
typedef NSString *AVAssetExportSessionResumptionFailureReason __attribute__((swift_name("AVAssetExportSession.ResumptionFailureReason"))) __attribute__((swift_wrapper(struct))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// An export can't go on because of this: unsupported for preset on platform.
extern const AVAssetExportSessionResumptionFailureReason _Nonnull AVAssetExportSessionResumptionFailureReasonUnsupportedForPresetOnPlatform API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// An export can't go on because of this: temporary directory does not exist.
extern const AVAssetExportSessionResumptionFailureReason _Nonnull AVAssetExportSessionResumptionFailureReasonTemporaryDirectoryDoesNotExist API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// An export can't go on because of this: incompatible session settings.
extern const AVAssetExportSessionResumptionFailureReason _Nonnull AVAssetExportSessionResumptionFailureReasonIncompatibleSessionSettings API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// An export can't go on because of this: incompatible temporary directory contents.
extern const AVAssetExportSessionResumptionFailureReason _Nonnull AVAssetExportSessionResumptionFailureReasonIncompatibleTemporaryDirectoryContents API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) __attribute__((swift_private))
@interface AVAssetExportSessionResumptionState : NSObject
@property (readonly, getter=isResumptionConfigured) BOOL resumptionConfigured;
@property (readonly, getter=isResumingFromPreviousState) BOOL resumingFromPreviousState;
@property (readonly, nullable) AVAssetExportSessionResumptionFailureReason configurationFailureReason;
@end

/// Writes an asset, or a part of it, into a new file.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession : NSObject {
@private
    AVAssetExportSessionInternal *_exportSession;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One for an asset, or nil if the preset isn't known.
+ (nullable instancetype)exportSessionWithAsset:(nonnull AVAsset *)asset presetName:(nonnull NSString *)presetName API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Makes one for an asset, or nil if the preset isn't known.
- (nullable instancetype)initWithAsset:(nonnull AVAsset *)asset presetName:(nonnull NSString *)presetName __attribute__((objc_designated_initializer));
/// What the file will be like.
@property (readonly, nonatomic) NSString * _Nonnull presetName;
/// The asset it belongs to.
@property (readonly, retain, nonatomic, nonnull) AVAsset *asset API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What kind of file is written. Setting one that isn't among the supported types throws.
@property (copy, nonatomic, nullable) AVFileType outputFileType API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Where the file is written.
@property (copy, nonatomic, nullable) NSURL *outputURL API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether the file begins with its index, so that it can be played while it arrives.
@property (nonatomic) BOOL shouldOptimizeForNetworkUse;
/// Whether several parts may be worked on at once. Kept, but it changes nothing here.
@property (nonatomic) BOOL allowsParallelizedExport API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// How far it is.
@property (readonly, nonatomic) AVAssetExportSessionStatus status API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Why it failed. Nil unless the status says that it did.
@property (readonly, nonatomic, nullable) NSError *error API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Begins to write, and calls back when that is over, however it ended.
- (void)exportAsynchronouslyWithCompletionHandler:(nonnull void (^)(void))handler;
/// How much is done, from 0 to 1.
@property (readonly, nonatomic) float progress API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Stops writing.
- (void)cancelExport;
@end

/// What a file can be like.
API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionPresets)
/// The names of the presets there are, without the one that leaves everything as it is.
+ (nonnull NSArray<NSString *> *)allExportPresets;
/// The presets that an asset can be written with.
+ (nonnull NSArray<NSString *> *)exportPresetsCompatibleWithAsset:(nonnull AVAsset *)asset API_DEPRECATED("No longer supported.", macos(10.7, 13.0), ios(4.0, 16.0), tvos(9.0, 16.0)) API_UNAVAILABLE(watchos, visionos);
/// Finds out if an asset can be written with a preset into a kind of file.
+ (void)determineCompatibilityOfExportPreset:(nonnull NSString *)presetName withAsset:(nonnull AVAsset *)asset outputFileType:(nullable AVFileType)outputFileType completionHandler:(nonnull void (^)(BOOL))handler API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((swift_async_name("compatibility(ofExportPreset:with:outputFileType:)")));
@end

/// What kinds of files there are.
API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionFileTypes)
/// The kinds of files the session can write.
@property (readonly, nonatomic) NSArray<AVFileType> * _Nonnull supportedFileTypes;
/// Finds the kinds of files that this asset fits into.
- (void)determineCompatibleFileTypesWithCompletionHandler:(nonnull void (^)(NSArray<AVFileType> * _Nonnull))handler API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((swift_async_name("getter:compatibleFileTypes()")));
@end

/// How much is written.
API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionDurationAndLength)
/// The part of the asset that is written. All of it at first.
@property (nonatomic) CMTimeRange timeRange;
/// How long the file could be at most.
@property (readonly, nonatomic) CMTime maxDuration API_DEPRECATED("No longer supported.", ios(4.0, 18.0), macos(10.14, 15.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
/// About how many bytes the file will have.
@property (readonly, nonatomic) long long estimatedOutputFileLength API_DEPRECATED("No longer supported.", ios(5.0, 18.0), macos(10.9, 15.0), tvos(5.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
/// How many bytes the file may have. Zero is no limit.
@property (nonatomic) long long fileLengthLimit API_AVAILABLE(ios(4.0), macos(10.14), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Finds out how much fits into the limit.
- (void)estimateMaximumDurationWithCompletionHandler:(nonnull void (^)(CMTime, NSError * _Nullable))handler API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((swift_async_name("getter:estimatedMaximumDuration()")));
/// Finds out about how large the file will be.
- (void)estimateOutputFileLengthWithCompletionHandler:(nonnull void (^)(int64_t, NSError * _Nullable))handler API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((swift_async_name("getter:estimatedOutputFileLengthInBytes()")));
@end

/// What the file says about itself.
API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionMetadata)
/// What is written into the file. Nil takes over that of the asset.
@property (copy, nonatomic, nullable) NSArray<AVMetadataItem *> *metadata;
/// What leaves out some of the metadata, or nil.
@property (retain, nonatomic, nullable) AVMetadataItemFilter *metadataItemFilter API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// What is done to sound and pictures.
API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionMediaProcessing)
/// How the pitch is kept when the rate isn't 1.
@property (copy, nonatomic, nonnull) AVAudioTimePitchAlgorithm audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How loud each track is. Nil leaves them as they are.
@property (copy, nonatomic, nullable) AVAudioMix *audioMix;
/// How several tracks of pictures become one. Not offered here.
@property (copy, nonatomic, nullable) AVVideoComposition *videoComposition;
/// The object that does this. Nil, as there is none.
@property (readonly, nonatomic, nullable) id<AVVideoCompositing> customVideoCompositor API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What is done with tracks that are alternatives.
@property (nonatomic) AVAssetTrackGroupOutputHandling audioTrackGroupHandling API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// Working in several passes.
API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionMultipass)
/// Whether the source may be read more than once. Kept, but there is always one pass here.
@property (nonatomic) BOOL canPerformMultiplePassesOverSourceMediaData API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The folder for files that are only needed while it works.
@property (copy, nonatomic, nullable) NSURL *directoryForTemporaryFiles API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// Going on with an export later.
API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionResumable)
/// Gets ready for an export that can go on later.
- (void)configureForResumableExportWithCompletionHandler:(nonnull void (^)(AVAssetExportSessionResumptionState * _Nonnull))handler __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
