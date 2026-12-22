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

extern NSString *const AVAssetExportPresetLowQuality API_AVAILABLE(macos(10.11), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPresetMediumQuality API_AVAILABLE(macos(10.11), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPresetHighestQuality API_AVAILABLE(macos(10.11), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPresetHEVCHighestQuality API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPresetHEVCHighestQualityWithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPreset640x480 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPreset960x540 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPreset1280x720 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPreset1920x1080 API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPreset3840x2160 API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPresetHEVC1920x1080 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPresetHEVC1920x1080WithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPresetHEVC3840x2160 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPresetHEVC3840x2160WithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const _Nonnull AVAssetExportPresetHEVC4320x2160 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const _Nonnull AVAssetExportPresetHEVC7680x4320 API_AVAILABLE(macos(12.1), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const AVAssetExportPresetMVHEVC960x960 API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const AVAssetExportPresetMVHEVC1440x1440 API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const _Nonnull AVAssetExportPresetMVHEVC4320x4320 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const _Nonnull AVAssetExportPresetMVHEVC7680x7680 API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const AVAssetExportPresetAppleM4A API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetExportPresetPassthrough API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const _Nonnull AVAssetExportPresetAppleProRes422LPCM API_AVAILABLE(macos(10.7), ios(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
extern NSString *const _Nonnull AVAssetExportPresetAppleProRes4444LPCM API_AVAILABLE(macos(10.15), ios(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
extern NSString *const AVAssetExportPresetAppleM4VCellular API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const AVAssetExportPresetAppleM4ViPod API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const AVAssetExportPresetAppleM4V480pSD API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const AVAssetExportPresetAppleM4VAppleTV API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const AVAssetExportPresetAppleM4VWiFi API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const AVAssetExportPresetAppleM4V720pHD API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const AVAssetExportPresetAppleM4V1080pHD API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@class AVAsset;
@class AVAssetExportSessionInternal;
@class AVAudioMix;
@class AVVideoComposition;
@class AVMetadataItemFilter;
@protocol AVVideoCompositing;
@class AVMetadataItem;
enum __attribute__((enum_extensibility(open))) AVAssetExportSessionStatus : NSInteger;
typedef enum AVAssetExportSessionStatus AVAssetExportSessionStatus;

enum AVAssetExportSessionStatus : NSInteger {
    AVAssetExportSessionStatusUnknown = 0,
    AVAssetExportSessionStatusWaiting = 1,
    AVAssetExportSessionStatusExporting = 2,
    AVAssetExportSessionStatusCompleted = 3,
    AVAssetExportSessionStatusFailed = 4,
    AVAssetExportSessionStatusCancelled = 5
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAssetTrackGroupOutputHandling : NSUInteger;
typedef enum AVAssetTrackGroupOutputHandling AVAssetTrackGroupOutputHandling;

enum API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos) AVAssetTrackGroupOutputHandling : NSUInteger {
    AVAssetTrackGroupOutputHandlingNone = 0UL,
    AVAssetTrackGroupOutputHandlingPreserveAlternateTracks = (1UL << 0),
    AVAssetTrackGroupOutputHandlingDefaultPolicy = AVAssetTrackGroupOutputHandlingNone
};
typedef NSString *AVAssetExportSessionResumptionFailureReason __attribute__((swift_name("AVAssetExportSession.ResumptionFailureReason"))) __attribute__((swift_wrapper(struct))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
extern const AVAssetExportSessionResumptionFailureReason AVAssetExportSessionResumptionFailureReasonUnsupportedForPresetOnPlatform API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
extern const AVAssetExportSessionResumptionFailureReason AVAssetExportSessionResumptionFailureReasonTemporaryDirectoryDoesNotExist API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
extern const AVAssetExportSessionResumptionFailureReason AVAssetExportSessionResumptionFailureReasonIncompatibleSessionSettings API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
extern const AVAssetExportSessionResumptionFailureReason AVAssetExportSessionResumptionFailureReasonIncompatibleTemporaryDirectoryContents API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) __attribute__((swift_private))
@interface AVAssetExportSessionResumptionState : NSObject
@property (readonly, getter=isResumptionConfigured) BOOL resumptionConfigured;
@property (readonly, getter=isResumingFromPreviousState) BOOL resumingFromPreviousState;
@property (readonly, nullable) AVAssetExportSessionResumptionFailureReason configurationFailureReason;
@end

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession : NSObject {
@private
    AVAssetExportSessionInternal *_exportSession;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nullable instancetype)exportSessionWithAsset:(nonnull AVAsset *)asset presetName:(nonnull NSString *)presetName API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (nullable instancetype)initWithAsset:(nonnull AVAsset *)asset presetName:(nonnull NSString *)presetName __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) NSString * _Nonnull presetName;
@property (readonly, retain, nonatomic) AVAsset *asset API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) AVFileType outputFileType API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSURL *outputURL API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL shouldOptimizeForNetworkUse;
@property (nonatomic) BOOL allowsParallelizedExport API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (readonly, nonatomic) AVAssetExportSessionStatus status API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NSError *error API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)exportAsynchronouslyWithCompletionHandler:(nonnull void (^)(void))handler;
@property (readonly, nonatomic) float progress API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)cancelExport;
@end

API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionPresets)
+ (nonnull NSArray<NSString *> *)allExportPresets;
+ (nonnull NSArray<NSString *> *)exportPresetsCompatibleWithAsset:(nonnull AVAsset *)asset API_DEPRECATED("No longer supported.", macos(10.7, 13.0), ios(4.0, 16.0), tvos(9.0, 16.0)) API_UNAVAILABLE(watchos, visionos);
+ (void)determineCompatibilityOfExportPreset:(nonnull NSString *)presetName withAsset:(nonnull AVAsset *)asset outputFileType:(nullable AVFileType)outputFileType completionHandler:(nonnull void (^)(BOOL))handler API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((swift_async_name("compatibility(ofExportPreset:with:outputFileType:)")));
@end

API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionFileTypes)
@property (readonly, nonatomic) NSArray<AVFileType> * _Nonnull supportedFileTypes;
- (void)determineCompatibleFileTypesWithCompletionHandler:(nonnull void (^)(NSArray<AVFileType> * _Nonnull))handler API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((swift_async_name("getter:compatibleFileTypes()")));
@end

API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionDurationAndLength)
@property (nonatomic) CMTimeRange timeRange;
@property (readonly, nonatomic) CMTime maxDuration API_DEPRECATED("No longer supported.", ios(4.0, 18.0), macos(10.14, 15.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) long long estimatedOutputFileLength API_DEPRECATED("No longer supported.", ios(5.0, 18.0), macos(10.9, 15.0), tvos(5.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
@property (nonatomic) long long fileLengthLimit API_AVAILABLE(ios(4.0), macos(10.14), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)estimateMaximumDurationWithCompletionHandler:(nonnull void (^)(CMTime, NSError * _Nullable))handler API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((swift_async_name("getter:estimatedMaximumDuration()")));
- (void)estimateOutputFileLengthWithCompletionHandler:(nonnull void (^)(int64_t, NSError * _Nullable))handler API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((swift_async_name("getter:estimatedOutputFileLengthInBytes()")));
@end

API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionMetadata)
@property (copy, nonatomic, nullable) NSArray<AVMetadataItem *> *metadata;
@property (retain, nonatomic, nullable) AVMetadataItemFilter *metadataItemFilter API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionMediaProcessing)
@property (copy, nonatomic) AVAudioTimePitchAlgorithm audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) AVAudioMix *audioMix;
@property (copy, nonatomic, nullable) AVVideoComposition *videoComposition;
@property (readonly, nonatomic, nullable) id<AVVideoCompositing> customVideoCompositor API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) AVAssetTrackGroupOutputHandling audioTrackGroupHandling API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionMultipass)
@property (nonatomic) BOOL canPerformMultiplePassesOverSourceMediaData API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSURL *directoryForTemporaryFiles API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface AVAssetExportSession(AVAssetExportSessionResumable)
- (void)configureForResumableExportWithCompletionHandler:(nonnull void (^)(AVAssetExportSessionResumptionState * _Nonnull))handler __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
