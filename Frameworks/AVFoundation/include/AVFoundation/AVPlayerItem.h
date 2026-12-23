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

/// Sent when the time of an item changed at once.
extern const NSNotificationName _Nonnull AVPlayerItemTimeJumpedNotification API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Sent when an item was played to its end.
extern const NSNotificationName _Nonnull AVPlayerItemDidPlayToEndTimeNotification API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Sent when an item stopped before its end.
extern const NSNotificationName _Nonnull AVPlayerItemFailedToPlayToEndTimeNotification API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// Sent when data didn't come in time.
extern const NSNotificationName _Nonnull AVPlayerItemPlaybackStalledNotification API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Sent when something was loaded from a server.
extern const NSNotificationName _Nonnull AVPlayerItemNewAccessLogEntryNotification API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Sent when something went wrong with a server.
extern const NSNotificationName _Nonnull AVPlayerItemNewErrorLogEntryNotification API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Sent when a live stream should be played at another distance from the present.
extern const NSNotificationName _Nonnull AVPlayerItemRecommendedTimeOffsetFromLiveDidChangeNotification API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// Sent when other choices were made.
extern const NSNotificationName _Nonnull AVPlayerItemMediaSelectionDidChangeNotification API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// The error, in the notification about an item that stopped.
extern NSString *const _Nonnull AVPlayerItemFailedToPlayToEndTimeErrorKey API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0));
/// Who changed the time, if several people watch together.
extern NSString *const _Nonnull AVPlayerItemTimeJumpedOriginatingParticipantKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
enum __attribute__((enum_extensibility(open))) AVPlayerItemStatus : NSInteger;
typedef enum AVPlayerItemStatus AVPlayerItemStatus;

/// Whether an item can be played.
enum AVPlayerItemStatus : NSInteger {
    /// That isn't known yet.
    AVPlayerItemStatusUnknown = 0,
    /// It can.
    AVPlayerItemStatusReadyToPlay = 1,
    /// It can't, and the error says why.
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

/// An asset as it is played: where it is, and what was chosen.
__attribute__((swift_attr("@MainActor"))) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItem : NSObject <NSCopying> {
@private
    AVPlayerItemInternal *_playerItem;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One for what is at an address.
+ (nonnull instancetype)playerItemWithURL:(nonnull NSURL *)URL;
/// One for an asset.
+ (nonnull instancetype)playerItemWithAsset:(nonnull AVAsset *)asset;
/// One for an asset, with the properties that are loaded before it is ready.
+ (nonnull instancetype)playerItemWithAsset:(nonnull AVAsset *)asset automaticallyLoadedAssetKeys:(nullable NSArray<NSString *> *)automaticallyLoadedAssetKeys API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Makes one for what is at an address.
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL;
/// Makes one for an asset.
- (nonnull instancetype)initWithAsset:(nonnull AVAsset *)asset;
/// Makes one for an asset, with the properties that are loaded before it is ready.
- (nonnull instancetype)initWithAsset:(nonnull AVAsset *)asset automaticallyLoadedAssetKeys:(nullable NSArray<NSString *> *)automaticallyLoadedAssetKeys __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Another one for the same asset, with the same settings.
- (nonnull id)copyWithZone:(nullable NSZone *)zone;
/// Another one for the same asset, with the same settings.
- (nonnull id)copy;
/// Whether it can be played. It is found out once the item has a player. Can be observed.
@property (readonly) AVPlayerItemStatus status;
/// Why it failed. Nil unless the status says that it did.
@property (readonly, nullable) NSError *error;
@end

@class AVPlayerItemTrack;
@class AVMetadataItem;

/// What is known about it.
@interface AVPlayerItem(AVPlayerItemInspection)
/// What it plays.
@property (readonly, nonatomic) AVAsset * _Nonnull asset;
/// Its tracks, once it is ready. Can be observed.
@property (readonly) NSArray<AVPlayerItemTrack *> * _Nonnull tracks;
/// How long it is, or indefinite as long as that isn't known.
@property (readonly) CMTime duration API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The size of its pictures when they are upright. Can be observed.
@property (readonly) CGSize presentationSize;
/// The metadata that holds now. Nil here.
@property (readonly, nonatomic, nullable) NSArray<AVMetadataItem *> *timedMetadata API_DEPRECATED("No longer supported.", ios(4.0, 13.0), macos(10.7, 10.15), tvos(9.0, 13.0)) API_UNAVAILABLE(watchos, visionos);
/// The properties of the asset that are loaded before it is ready.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull automaticallyLoadedAssetKeys API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// How it can be played.
@interface AVPlayerItem(AVPlayerItemRateAndSteppingSupport)
/// Whether it plays faster than 1.
@property (readonly) BOOL canPlayFastForward API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether it plays between 0 and 1.
@property (readonly) BOOL canPlaySlowForward API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether it plays at -1.
@property (readonly) BOOL canPlayReverse API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether it plays between -1 and 0.
@property (readonly) BOOL canPlaySlowReverse API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether it plays faster than -1.
@property (readonly) BOOL canPlayFastReverse API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether one can go to the next picture.
@property (readonly) BOOL canStepForward API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether one can go to the picture before.
@property (readonly) BOOL canStepBackward API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
/// How far behind the present a live stream is played.
@property CMTime configuredTimeOffsetFromLive API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
/// How far behind the present it should be played. Invalid for files.
@property (readonly) CMTime recommendedTimeOffsetFromLive API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
/// Whether it stays that far behind after it had to wait.
@property (nonatomic) BOOL automaticallyPreservesTimeOffsetFromLive API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
@end

/// Where it is.
@interface AVPlayerItem(AVPlayerItemTimeControl)
/// The time that is played now.
- (CMTime)currentTime;
/// Where it ends when it is played forwards, or invalid for its own end.
@property CMTime forwardPlaybackEndTime;
/// Where it ends when it is played backwards, or invalid for its own start.
@property CMTime reversePlaybackEndTime;
/// Where one can go. Can be observed.
@property (readonly) NSArray<NSValue *> * _Nonnull seekableTimeRanges;
/// Goes to a time, and calls back on the main queue. The answer is NO if another call came first.
- (void)seekToTime:(CMTime)time completionHandler:(void (^ _Nullable)(BOOL))completionHandler API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Goes to a time or one that is near enough, and calls back. Here it is always the time itself.
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter completionHandler:(void (^ _Nullable)(BOOL))completionHandler API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Doesn't go to the time that was asked for. The answer is NO then.
- (void)cancelPendingSeeks API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The date that is played now. Nil, as files have none.
- (nullable NSDate *)currentDate;
/// Goes to a date, and calls back. Files have none, so the answer is NO here.
- (BOOL)seekToDate:(nonnull NSDate *)date completionHandler:(void (^ _Nullable)(BOOL))completionHandler API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Goes some pictures on, or back for less than 0. The player stops for it.
- (void)stepByCount:(NSInteger)stepCount;
/// The clock it follows. Read only.
@property (readonly, nonatomic, nullable) CMTimebaseRef timebase API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@class AVTextStyleRule;

/// How its pictures are shown.
@interface AVPlayerItem(AVPlayerItemVisualPresentation)
/// How several tracks of pictures become one. Not offered here.
@property (copy, nonatomic, nullable) AVVideoComposition *videoComposition API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The object that does this. Nil, as there is none.
@property (readonly, nonatomic, nullable) id<AVVideoCompositing> customVideoCompositor API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether going to a time waits for the pictures. Kept, but not used here.
@property BOOL seekingWaitsForVideoCompositionRendering API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What subtitles look like. Kept, but none are drawn here.
@property (copy, nullable) NSArray<AVTextStyleRule *> *textStyleRules API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Which part of the pictures is shown.
@property (copy, nonnull) AVVideoApertureMode videoApertureMode API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether each bright picture is shown in its own way. Kept, but not used here.
@property (nonatomic) BOOL appliesPerFrameHDRDisplayMetadata API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// How it sounds.
@interface AVPlayerItem(AVPlayerItemAudioProcessing)
/// How the pitch is kept when the rate isn't 1.
@property (copy) AVAudioTimePitchAlgorithm _Nonnull audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether it may be made spatial. Kept, but nothing here does it.
@property (getter=isAudioSpatializationAllowed, assign, nonatomic) BOOL audioSpatializationAllowed API_DEPRECATED("No longer supported.", ios(13.0, 18.0), macos(10.15, 15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// Which sound may be made spatial. Kept, but nothing here does it.
@property (assign, nonatomic) AVAudioSpatializationFormats allowedAudioSpatializationFormats API_AVAILABLE(ios(14.0), macos(11.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How loud each track is. A change over time only works for one track that is heard.
@property (copy, nonatomic, nullable) AVAudioMix *audioMix;
@end

/// Whether there is enough to play.
@interface AVPlayerItem(AVPlayerItemPlayability)
/// What is there already. Can be observed.
@property (readonly) NSArray<NSValue *> * _Nonnull loadedTimeRanges;
/// Whether it will probably play on without a stop. Can be observed.
@property (readonly, getter=isPlaybackLikelyToKeepUp) BOOL playbackLikelyToKeepUp;
/// Whether no more fits. Can be observed.
@property (readonly, getter=isPlaybackBufferFull) BOOL playbackBufferFull;
/// Whether there is nothing to play. Can be observed.
@property (readonly, getter=isPlaybackBufferEmpty) BOOL playbackBufferEmpty;
/// Whether a live stream is loaded on while it stands.
@property (assign) BOOL canUseNetworkResourcesForLiveStreamingWhilePaused API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
/// How many seconds should be there in advance. 0 leaves it to the player.
@property NSTimeInterval preferredForwardBufferDuration API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0), visionos(1.0));
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVVariantPreferences : NSUInteger;
typedef enum AVVariantPreferences AVVariantPreferences;

/// What a version of a stream should have.
enum API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), watchos(7.4), visionos(1.0)) AVVariantPreferences : NSUInteger {
    /// Nothing special.
    AVVariantPreferenceNone = 0,
    /// Sound without any loss, if the network is fast enough.
    AVVariantPreferenceScalabilityToLosslessAudio = 1U << 0
};

/// Which version of a stream is played. Kept, but files have only one.
@interface AVPlayerItem(AVPlayerItemVariantControl)
/// The most bits a second. 0 is no limit.
@property double preferredPeakBitRate API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// The most bits a second on an expensive network.
@property double preferredPeakBitRateForExpensiveNetworks API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The largest pictures. Zero is no limit.
@property CGSize preferredMaximumResolution API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The largest pictures on an expensive network.
@property CGSize preferredMaximumResolutionForExpensiveNetworks API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether it starts with the first version that is possible.
@property (nonatomic) BOOL startsOnFirstEligibleVariant API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// What else a version should have.
@property AVVariantPreferences variantPreferences API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), watchos(7.4), visionos(1.0));
@end

/// Choosing languages.
@interface AVPlayerItem(AVPlayerItemMediaSelection)
/// Makes a choice in a group. Nil is none, if the group allows it.
- (void)selectMediaOption:(nullable AVMediaSelectionOption *)mediaSelectionOption inMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Leaves a choice to the player's criteria.
- (void)selectMediaOptionAutomaticallyInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The choices as they are now.
@property (readonly) AVMediaSelection * _Nonnull currentMediaSelection API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
/// The options of a group that can be chosen now.
- (nonnull NSArray<AVMediaSelectionOption *> *)selectableMediaSelectionOptionsInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
@end

/// Choices in more than one way. Not offered here.
@interface AVPlayerItem(AVPlayerItemCustomMediaSelectionScheme)
/// The other ways of choosing that the program has controls for.
@property (copy, nonatomic) NSArray<AVCustomMediaSelectionScheme *> * _Nonnull preferredCustomMediaSelectionSchemes API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Chooses a language in a group.
- (void)selectMediaPresentationLanguage:(nonnull NSString *)language forMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The language chosen in a group, or nil.
- (nullable NSString *)selectedMediaPresentationLanguageForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Chooses a setting in a group.
- (void)selectMediaPresentationSetting:(nonnull AVMediaPresentationSetting *)mediaPresentationSetting forMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The settings chosen in a group.
- (nonnull NSDictionary<AVMediaPresentationSelector *,id> *)selectedMediaPresentationSettingsForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The settings that hold in a group.
- (nonnull NSDictionary<AVMediaPresentationSelector *,id> *)effectiveMediaPresentationSettingsForMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

@class AVPlayerItemAccessLog;
@class AVPlayerItemErrorLog;
@class AVPlayerItemAccessLogInternal;
@class AVPlayerItemErrorLogInternal;
@class AVPlayerItemAccessLogEventInternal;
@class AVPlayerItemErrorLogEventInternal;

/// What happened with a stream.
@interface AVPlayerItem(AVPlayerItemLogging)
/// What was loaded from servers. Nil for a file.
- (nullable AVPlayerItemAccessLog *)accessLog API_DEPRECATED("No longer supported.", macos(10.7, 27.0), ios(4.3, 27.0), tvos(9.0, 27.0), watchos(1.0, 27.0), visionos(1.0, 27.0));
/// What went wrong with servers. Nil for a file.
- (nullable AVPlayerItemErrorLog *)errorLog API_DEPRECATED("No longer supported.", macos(10.7, 27.0), ios(4.3, 27.0), tvos(9.0, 27.0), watchos(1.0, 27.0), visionos(1.0, 27.0));
/// Finds what was loaded from servers.
- (void)fetchAccessLogWithCompletionHandler:(nonnull void (^)(AVPlayerItemAccessLog * _Nullable))completionHandler __attribute__((swift_async_name("getter:accessLog()"))) API_AVAILABLE(macos(27), ios(27), tvos(27), watchos(27), visionos(27));
/// Finds what went wrong with servers.
- (void)fetchErrorLogWithCompletionHandler:(nonnull void (^)(AVPlayerItemErrorLog * _Nullable))completionHandler __attribute__((swift_async_name("getter:errorLog()"))) API_AVAILABLE(macos(27), ios(27), tvos(27), watchos(27), visionos(27));
@end

@class AVPlayerItemOutput;

/// Where else its media goes.
@interface AVPlayerItem(AVPlayerItemOutputs)
/// Lets its media go to an output too.
- (void)addOutput:(nonnull AVPlayerItemOutput *)output API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Ends that.
- (void)removeOutput:(nonnull AVPlayerItemOutput *)output API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The outputs.
@property (readonly, nonatomic) NSArray<AVPlayerItemOutput *> * _Nonnull outputs API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@class AVPlayerItemMediaDataCollector;

/// Collecting metadata.
@interface AVPlayerItem(AVPlayerItemMediaDataCollectors)
/// Adds a collector. It is kept, but gets nothing here.
- (void)addMediaDataCollector:(nonnull AVPlayerItemMediaDataCollector *)collector API_AVAILABLE(macos(10.11.3), ios(9.3), tvos(9.2), watchos(2.3), visionos(1.0));
/// Takes out a collector.
- (void)removeMediaDataCollector:(nonnull AVPlayerItemMediaDataCollector *)collector API_AVAILABLE(macos(10.11.3), ios(9.3), tvos(9.2), watchos(2.3), visionos(1.0));
/// The collectors.
@property (readonly, nonatomic) NSArray<AVPlayerItemMediaDataCollector *> * _Nonnull mediaDataCollectors API_AVAILABLE(ios(9.3), macos(10.11.3), tvos(9.2), watchos(2.3), visionos(1.0));
@end

/// Its older methods.
@interface AVPlayerItem(AVPlayerItemDeprecated)
/// Goes to a time.
- (void)seekToTime:(CMTime)time API_DEPRECATED("No longer supported.", macos(10.7, 10.13), ios(4.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
/// Goes to a time, or to one that is near enough.
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter API_DEPRECATED("No longer supported.", macos(10.7, 10.13), ios(4.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
/// Goes to a date. Files have none, so nothing happens here.
- (BOOL)seekToDate:(nonnull NSDate *)date API_DEPRECATED("No longer supported.", macos(10.7, 10.13), ios(4.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
/// The choice in a group, or nil for none.
- (nullable AVMediaSelectionOption *)selectedMediaOptionInMediaSelectionGroup:(nonnull AVMediaSelectionGroup *)mediaSelectionGroup API_DEPRECATED("No longer supported.", macos(10.8, 10.13), ios(5.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
@end

@class AVPlayerItemAccessLogEvent;

API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayerItemAccessLog : NSObject <NSCopying> {
@private
    AVPlayerItemAccessLogInternal *_playerItemAccessLog;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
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
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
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
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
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
/// An older name for one of the counts above.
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
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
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

/// Measuring how it plays.
@interface AVPlayerItem(AVMetricEventStreamPublisher) <AVMetricEventStreamPublisher>
@end

#ifdef __cplusplus
}
#endif
