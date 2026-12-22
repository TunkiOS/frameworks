#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVAudioProcessingSettings.h>
#import <AVFoundation/AVVideoSettings.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>
#import <CoreMedia/CMSync.h>
#import <CoreGraphics/CGGeometry.h>
#import <AVFoundation/AVMetrics.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSNotificationName _Nonnull AVPlayerItemTimeJumpedNotification API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const NSNotificationName _Nonnull AVPlayerItemDidPlayToEndTimeNotification API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const NSNotificationName _Nonnull AVPlayerItemFailedToPlayToEndTimeNotification API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
extern const NSNotificationName _Nonnull AVPlayerItemPlaybackStalledNotification API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const NSNotificationName _Nonnull AVPlayerItemNewAccessLogEntryNotification API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const NSNotificationName _Nonnull AVPlayerItemNewErrorLogEntryNotification API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const NSNotificationName _Nonnull AVPlayerItemRecommendedTimeOffsetFromLiveDidChangeNotification API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern const NSNotificationName _Nonnull AVPlayerItemMediaSelectionDidChangeNotification API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern NSString *const _Nonnull AVPlayerItemFailedToPlayToEndTimeErrorKey API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
extern NSString *const AVPlayerItemTimeJumpedOriginatingParticipantKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
enum __attribute__((enum_extensibility(open))) AVPlayerItemStatus : NSInteger;
typedef enum AVPlayerItemStatus AVPlayerItemStatus;

enum AVPlayerItemStatus : NSInteger {
    AVPlayerItemStatusUnknown = 0,
    AVPlayerItemStatusReadyToPlay = 1,
    AVPlayerItemStatusFailed = 2
};
@class AVPlayer;
@class AVAsset;
@class AVAssetTrack;
@class AVAudioMix;
@class AVVideoComposition;
@class AVMediaSelection;
@class AVMediaSelectionGroup;
@class AVCustomMediaSelectionScheme;
@class AVMediaSelectionOption;
@class AVMediaPresentationSelector;
@class AVMediaPresentationSetting;
@class AVPlayerItemInternal;
@protocol AVVideoCompositing;

__attribute__((swift_attr("@MainActor"))) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItem : NSObject <NSCopying> {
@private
    AVPlayerItemInternal *_playerItem;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)playerItemWithURL:(nonnull NSURL *)URL;
+ (nonnull instancetype)playerItemWithAsset:(nonnull AVAsset *)asset;
+ (nonnull instancetype)playerItemWithAsset:(nonnull AVAsset *)asset automaticallyLoadedAssetKeys:(nullable NSArray<NSString *> *)automaticallyLoadedAssetKeys API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL;
- (nonnull instancetype)initWithAsset:(nonnull AVAsset *)asset;
- (nonnull instancetype)initWithAsset:(nonnull AVAsset *)asset automaticallyLoadedAssetKeys:(nullable NSArray<NSString *> *)automaticallyLoadedAssetKeys __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (nonnull id)copyWithZone:(nullable NSZone *)zone;
- (nonnull id)copy;
@property (readonly) AVPlayerItemStatus status;
@property (readonly, nullable) NSError *error;
@end

@class AVPlayerItemTrack;
@class AVMetadataItem;

@interface AVPlayerItem(AVPlayerItemInspection)
@property (readonly, nonatomic) AVAsset * _Nonnull asset;
@property (readonly) NSArray<AVPlayerItemTrack *> * _Nonnull tracks;
@property (readonly) CMTime duration API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly) CGSize presentationSize;
@property (readonly, nonatomic, nullable) NSArray<AVMetadataItem *> *timedMetadata API_DEPRECATED("No longer supported.", ios(4.0, 13.0), macos(10.7, 10.15), tvos(9.0, 13.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull automaticallyLoadedAssetKeys API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVPlayerItem(AVPlayerItemRateAndSteppingSupport)
@property (readonly) BOOL canPlayFastForward API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly) BOOL canPlaySlowForward API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly) BOOL canPlayReverse API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly) BOOL canPlaySlowReverse API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly) BOOL canPlayFastReverse API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly) BOOL canStepForward API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly) BOOL canStepBackward API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@property CMTime configuredTimeOffsetFromLive API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
@property (readonly) CMTime recommendedTimeOffsetFromLive API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
@property (nonatomic) BOOL automaticallyPreservesTimeOffsetFromLive API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
@end

@interface AVPlayerItem(AVPlayerItemTimeControl)
- (CMTime)currentTime;
@property CMTime forwardPlaybackEndTime;
@property CMTime reversePlaybackEndTime;
@property (readonly) NSArray<NSValue *> * _Nonnull seekableTimeRanges;
- (void)seekToTime:(CMTime)time completionHandler:(void (^ _Nullable)(BOOL))completionHandler API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter completionHandler:(void (^ _Nullable)(BOOL))completionHandler API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)cancelPendingSeeks API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (nullable NSDate *)currentDate;
- (BOOL)seekToDate:(nonnull NSDate *)date completionHandler:(void (^ _Nullable)(BOOL))completionHandler API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)stepByCount:(NSInteger)stepCount;
@property (readonly, nonatomic, nullable) CMTimebaseRef timebase API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@class AVTextStyleRule;

@interface AVPlayerItem(AVPlayerItemVisualPresentation)
@property (copy, nonatomic, nullable) AVVideoComposition *videoComposition API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) id<AVVideoCompositing> customVideoCompositor API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property BOOL seekingWaitsForVideoCompositionRendering API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSArray<AVTextStyleRule *> *textStyleRules API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy) AVVideoApertureMode videoApertureMode API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL appliesPerFrameHDRDisplayMetadata API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@interface AVPlayerItem(AVPlayerItemAudioProcessing)
@property (copy) AVAudioTimePitchAlgorithm _Nonnull audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@property (getter=isAudioSpatializationAllowed, assign, nonatomic) BOOL audioSpatializationAllowed API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (assign, nonatomic) AVAudioSpatializationFormats allowedAudioSpatializationFormats API_AVAILABLE(ios(14.0), macos(11.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) AVAudioMix *audioMix;
@end

@interface AVPlayerItem(AVPlayerItemPlayability)
@property (readonly) NSArray<NSValue *> * _Nonnull loadedTimeRanges;
@property (readonly, getter=isPlaybackLikelyToKeepUp) BOOL playbackLikelyToKeepUp;
@property (readonly, getter=isPlaybackBufferFull) BOOL playbackBufferFull;
@property (readonly, getter=isPlaybackBufferEmpty) BOOL playbackBufferEmpty;
@property (assign) BOOL canUseNetworkResourcesForLiveStreamingWhilePaused API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
@property NSTimeInterval preferredForwardBufferDuration API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0), visionos(1.0));
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVVariantPreferences : NSUInteger;
typedef enum AVVariantPreferences AVVariantPreferences;

enum API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), watchos(7.4), visionos(1.0)) AVVariantPreferences : NSUInteger {
    AVVariantPreferenceNone = 0,
    AVVariantPreferenceScalabilityToLosslessAudio = 1U << 0
};

@interface AVPlayerItem(AVPlayerItemVariantControl)
@property double preferredPeakBitRate API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property double preferredPeakBitRateForExpensiveNetworks API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
@property CGSize preferredMaximumResolution API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property CGSize preferredMaximumResolutionForExpensiveNetworks API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) BOOL startsOnFirstEligibleVariant API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0), visionos(1.0));
@property AVVariantPreferences variantPreferences API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), watchos(7.4), visionos(1.0));
@end

@interface AVPlayerItem(AVPlayerItemMediaSelection)
- (void)selectMediaOption:(nullable AVMediaSelectionOption *)mediaSelectionOption inMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)selectMediaOptionAutomaticallyInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly) AVMediaSelection * _Nonnull currentMediaSelection API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
- (nonnull NSArray<AVMediaSelectionOption *> *)selectableMediaSelectionOptionsInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
@end

@interface AVPlayerItem(AVPlayerItemCustomMediaSelectionScheme)
@property (copy, nonatomic) NSArray<AVCustomMediaSelectionScheme *> * _Nonnull preferredCustomMediaSelectionSchemes API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
- (void)selectMediaPresentationLanguage:(nonnull NSString *)language forMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
- (nullable NSString *)selectedMediaPresentationLanguageForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
- (void)selectMediaPresentationSetting:(nonnull AVMediaPresentationSetting *)mediaPresentationSetting forMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
- (nonnull NSDictionary<AVMediaPresentationSelector *,id> *)selectedMediaPresentationSettingsForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
- (nonnull NSDictionary<AVMediaPresentationSelector *,id> *)effectiveMediaPresentationSettingsForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

@class AVPlayerItemAccessLog;
@class AVPlayerItemErrorLog;
@class AVPlayerItemAccessLogInternal;
@class AVPlayerItemErrorLogInternal;
@class AVPlayerItemAccessLogEventInternal;
@class AVPlayerItemErrorLogEventInternal;

@interface AVPlayerItem(AVPlayerItemLogging)
- (nullable AVPlayerItemAccessLog *)accessLog API_DEPRECATED("No longer supported.", macos(10.7, 27.0), ios(4.3, 27.0), tvos(9.0, 27.0), watchos(1.0, 27.0), visionos(1.0, 27.0));
- (nullable AVPlayerItemErrorLog *)errorLog API_DEPRECATED("No longer supported.", macos(10.7, 27.0), ios(4.3, 27.0), tvos(9.0, 27.0), watchos(1.0, 27.0), visionos(1.0, 27.0));
- (void)fetchAccessLogWithCompletionHandler:(nonnull void (^)(AVPlayerItemAccessLog * _Nullable))completionHandler __attribute__((swift_async_name("getter:accessLog()"))) API_AVAILABLE(macos(27), ios(27), tvos(27), watchos(27), visionos(27));
- (void)fetchErrorLogWithCompletionHandler:(nonnull void (^)(AVPlayerItemErrorLog * _Nullable))completionHandler __attribute__((swift_async_name("getter:errorLog()"))) API_AVAILABLE(macos(27), ios(27), tvos(27), watchos(27), visionos(27));
@end

@class AVPlayerItemOutput;

@interface AVPlayerItem(AVPlayerItemOutputs)
- (void)addOutput:(nonnull AVPlayerItemOutput *)output API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)removeOutput:(nonnull AVPlayerItemOutput *)output API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) NSArray<AVPlayerItemOutput *> * _Nonnull outputs API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@class AVPlayerItemMediaDataCollector;

@interface AVPlayerItem(AVPlayerItemMediaDataCollectors)
- (void)addMediaDataCollector:(nonnull AVPlayerItemMediaDataCollector *)collector API_AVAILABLE(macos(10.11.3), ios(9.3), tvos(9.2), watchos(2.3), visionos(1.0));
- (void)removeMediaDataCollector:(nonnull AVPlayerItemMediaDataCollector *)collector API_AVAILABLE(macos(10.11.3), ios(9.3), tvos(9.2), watchos(2.3), visionos(1.0));
@property (readonly, nonatomic) NSArray<AVPlayerItemMediaDataCollector *> * _Nonnull mediaDataCollectors API_AVAILABLE(ios(9.3), macos(10.11.3), tvos(9.2), watchos(2.3), visionos(1.0));
@end

@interface AVPlayerItem(AVPlayerItemDeprecated)
- (void)seekToTime:(CMTime)time API_DEPRECATED("No longer supported.", macos(10.7, 10.13), ios(4.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter API_DEPRECATED("No longer supported.", macos(10.7, 10.13), ios(4.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
- (BOOL)seekToDate:(nonnull NSDate *)date API_DEPRECATED("No longer supported.", macos(10.7, 10.13), ios(4.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
- (nullable AVMediaSelectionOption *)selectedMediaOptionInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_DEPRECATED("No longer supported.", macos(10.8, 10.13), ios(5.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
@end

@class AVPlayerItemAccessLogEvent;

API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItemAccessLog : NSObject <NSCopying> {
@private
    AVPlayerItemAccessLogInternal *_playerItemAccessLog;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable NSData *)extendedLogData;
@property (readonly, nonatomic) NSStringEncoding extendedLogDataStringEncoding;
@property (readonly, nonatomic) NSArray<AVPlayerItemAccessLogEvent *> * _Nonnull events;
@end

@class AVPlayerItemErrorLogEvent;

API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItemErrorLog : NSObject <NSCopying> {
@private
    AVPlayerItemErrorLogInternal *_playerItemErrorLog;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable NSData *)extendedLogData;
@property (readonly, nonatomic) NSStringEncoding extendedLogDataStringEncoding;
@property (readonly, nonatomic) NSArray<AVPlayerItemErrorLogEvent *> * _Nonnull events;
@end

API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItemAccessLogEvent : NSObject <NSCopying> {
@private
    AVPlayerItemAccessLogEventInternal *_playerItemAccessLogEvent;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSInteger numberOfSegmentsDownloaded API_DEPRECATED("No longer supported.", ios(4.3, 7.0), macos(10.7, 10.9), tvos(9.0, 9.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) NSInteger numberOfMediaRequests API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic, nullable) NSDate *playbackStartDate;
@property (readonly, nonatomic, nullable) NSString *URI;
@property (readonly, nonatomic, nullable) NSString *serverAddress;
@property (readonly, nonatomic) NSInteger numberOfServerAddressChanges;
@property (readonly, nonatomic, nullable) NSString *playbackSessionID;
@property (readonly, nonatomic) NSTimeInterval playbackStartOffset;
@property (readonly, nonatomic) NSTimeInterval segmentsDownloadedDuration;
@property (readonly, nonatomic) NSTimeInterval durationWatched;
@property (readonly, nonatomic) NSInteger numberOfStalls;
@property (readonly, nonatomic) long long numberOfBytesTransferred;
@property (readonly, nonatomic) NSTimeInterval transferDuration API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) double observedBitrate;
@property (readonly, nonatomic) double indicatedBitrate;
@property (readonly, nonatomic) double indicatedAverageBitrate API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0), visionos(1.0));
@property (readonly, nonatomic) double averageVideoBitrate API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) double averageAudioBitrate API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0), visionos(1.0));
@property (readonly, nonatomic) NSInteger numberOfDroppedVideoFrames;
@property (readonly, nonatomic) NSTimeInterval startupTime API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) NSInteger downloadOverdue API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) double observedMaxBitrate API_DEPRECATED("No longer supported.", ios(7.0, 15.0), macos(10.9, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) double observedMinBitrate API_DEPRECATED("No longer supported.", ios(7.0, 15.0), macos(10.9, 12.0), tvos(9.0, 15.0), watchos(1.0, 8.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) double observedBitrateStandardDeviation API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic, nullable) NSString *playbackType API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) NSInteger mediaRequestsWWAN API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) double switchBitrate API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@end

API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItemErrorLogEvent : NSObject <NSCopying> {
@private
    AVPlayerItemErrorLogEventInternal *_playerItemErrorLogEvent;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, nullable) NSDate *date;
@property (readonly, nonatomic, nullable) NSString *URI;
@property (readonly, nonatomic, nullable) NSString *serverAddress;
@property (readonly, nonatomic, nullable) NSString *playbackSessionID;
@property (readonly, nonatomic) NSInteger errorStatusCode;
@property (readonly, nonatomic) NSString * _Nonnull errorDomain;
@property (readonly, nonatomic, nullable) NSString *errorComment;
@property (readonly, nonatomic, nullable) NSDictionary<NSString *,NSString *> *allHTTPResponseHeaderFields API_AVAILABLE(ios(17.5), macos(14.5), tvos(17.5), watchos(10.5), visionos(1.2));
@end

@interface AVPlayerItem(AVMetricEventStreamPublisher) <AVMetricEventStreamPublisher>
@end

#ifdef __cplusplus
}
#endif
