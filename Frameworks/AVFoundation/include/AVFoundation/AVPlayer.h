#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVAnimation.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>
#import <CoreMedia/CMSync.h>
#import <Foundation/Foundation.h>

@class AVPlayerItem;
@class AVPlayerInternal;
@class AVPlayerPlaybackCoordinator;
@class AVPlayerVideoOutput;
@class CASpatialAudioExperience;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVPlayerStatus : NSInteger;
typedef enum AVPlayerStatus AVPlayerStatus;

enum AVPlayerStatus : NSInteger {
    AVPlayerStatusUnknown = 0,
    AVPlayerStatusReadyToPlay = 1,
    AVPlayerStatusFailed = 2
};

__attribute__((swift_attr("@MainActor"))) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayer : NSObject {
@private
    AVPlayerInternal *_player;
}
- (nonnull instancetype)init;
+ (nonnull instancetype)playerWithURL:(nonnull NSURL *)URL;
+ (nonnull instancetype)playerWithPlayerItem:(nullable AVPlayerItem *)item;
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL;
- (nonnull instancetype)initWithPlayerItem:(nullable AVPlayerItem *)item;
@property (readonly) AVPlayerStatus status;
@property (readonly, nullable) NSError *error;
@end

extern const NSNotificationName _Nonnull AVPlayerRateDidChangeNotification API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
extern NSString *const AVPlayerRateDidChangeReasonKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVPlayerRateDidChangeOriginatingParticipantKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
typedef NSString *AVPlayerRateDidChangeReason __attribute__((swift_wrapper(enum)));
extern const AVPlayerRateDidChangeReason AVPlayerRateDidChangeReasonSetRateCalled API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVPlayerRateDidChangeReason AVPlayerRateDidChangeReasonSetRateFailed API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVPlayerRateDidChangeReason AVPlayerRateDidChangeReasonAudioSessionInterrupted API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVPlayerRateDidChangeReason AVPlayerRateDidChangeReasonAppBackgrounded API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVPlayerRateDidChangeReason _Nonnull AVPlayerRateDidChangeReasonPlayheadReachedLiveEdge API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), watchos(26.4), visionos(26.4));
extern const AVPlayerRateDidChangeReason _Nonnull AVPlayerRateDidChangeReasonReversePlaybackReachedStartOfSeekableRange API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), watchos(26.4), visionos(26.4));
enum __attribute__((enum_extensibility(open))) AVPlayerTimeControlStatus : NSInteger;
typedef enum AVPlayerTimeControlStatus AVPlayerTimeControlStatus;

enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0)) AVPlayerTimeControlStatus : NSInteger {
    AVPlayerTimeControlStatusPaused = 0,
    AVPlayerTimeControlStatusWaitingToPlayAtSpecifiedRate = 1,
    AVPlayerTimeControlStatusPlaying = 2
};
typedef NSString *AVPlayerWaitingReason __attribute__((swift_wrapper(enum)));
extern const AVPlayerWaitingReason _Nonnull AVPlayerWaitingToMinimizeStallsReason API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
extern const AVPlayerWaitingReason _Nonnull AVPlayerWaitingWhileEvaluatingBufferingRateReason API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
extern const AVPlayerWaitingReason _Nonnull AVPlayerWaitingWithNoItemToPlayReason API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
extern const AVPlayerWaitingReason AVPlayerWaitingForCoordinatedPlaybackReason API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);

@interface AVPlayer(AVPlayerPlaybackControl)
@property float rate;
@property (nonatomic) float defaultRate API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
- (void)play;
- (void)pause;
@property (readonly) AVPlayerTimeControlStatus timeControlStatus API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0), visionos(1.0));
@property (readonly, nullable) AVPlayerWaitingReason reasonForWaitingToPlay API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0), visionos(1.0));
- (void)playImmediatelyAtRate:(float)rate API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
@end

enum __attribute__((enum_extensibility(open))) AVPlayerActionAtItemEnd : NSInteger;
typedef enum AVPlayerActionAtItemEnd AVPlayerActionAtItemEnd;

enum AVPlayerActionAtItemEnd : NSInteger {
    AVPlayerActionAtItemEndAdvance = 0,
    AVPlayerActionAtItemEndPause = 1,
    AVPlayerActionAtItemEndNone = 2
};

@interface AVPlayer(AVPlayerItemControl)
@property (readonly, nullable) AVPlayerItem *currentItem;
- (void)replaceCurrentItemWithPlayerItem:(nullable AVPlayerItem *)item;
@property AVPlayerActionAtItemEnd actionAtItemEnd;
@end

@interface AVPlayer(AVPlayerTimeControl)
- (CMTime)currentTime;
- (void)seekToDate:(nonnull NSDate *)date;
- (void)seekToDate:(nonnull NSDate *)date completionHandler:(nonnull void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)seekToTime:(CMTime)time;
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter;
- (void)seekToTime:(CMTime)time completionHandler:(nonnull void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter completionHandler:(nonnull void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVPlayer(AVPlayerAdvancedRateControl)
@property (nonatomic) BOOL automaticallyWaitsToMinimizeStalling API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0), visionos(1.0));
- (void)setRate:(float)rate time:(CMTime)itemTime atHostTime:(CMTime)hostClockTime API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)prerollAtRate:(float)rate completionHandler:(nullable void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)cancelPendingPrerolls API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
@property (retain, nonatomic, nullable) __attribute__((NSObject)) CMClockRef sourceClock API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@interface AVPlayer(AVPlayerTimeObservation)
- (nonnull id)addPeriodicTimeObserverForInterval:(CMTime)interval queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(CMTime))block;
- (nonnull id)addBoundaryTimeObserverForTimes:(nonnull NSArray<NSValue *> *)times queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block;
- (void)removeTimeObserver:(nonnull id)observer;
@end

@interface AVPlayer(AVPlayerMediaControl)
@property float volume API_AVAILABLE(ios(7.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (getter=isMuted) BOOL muted API_AVAILABLE(ios(7.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVPlayer(AVPlayerAudioSessionParticipation)
@property (readonly, nonatomic) BOOL disconnectedFromSystemAudio API_AVAILABLE(ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) API_UNAVAILABLE(macCatalyst, macos);
- (void)setDisconnectedFromSystemAudio:(BOOL)disconnected completionHandler:(nullable void (^)(void))completionHandler __attribute__((swift_private)) API_AVAILABLE(ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) API_UNAVAILABLE(macos, macCatalyst);
@end

@class AVPlayerMediaSelectionCriteria;

@interface AVPlayer(AVPlayerAutomaticMediaSelection)
@property BOOL appliesMediaSelectionCriteriaAutomatically API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)setMediaSelectionCriteria:(nullable AVPlayerMediaSelectionCriteria *)criteria forMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (nullable AVPlayerMediaSelectionCriteria *)mediaSelectionCriteriaForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVPlayer(AVPlayerAudioDeviceSupport)
@property (copy, nullable) NSString *audioOutputDeviceUniqueID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

@interface AVPlayer(AVPlayerExternalPlaybackSupport)
@property BOOL allowsExternalPlayback API_AVAILABLE(ios(6.0), macos(10.11), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, getter=isExternalPlaybackActive) BOOL externalPlaybackActive API_AVAILABLE(ios(6.0), macos(10.11), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
@property BOOL usesExternalPlaybackWhileExternalScreenIsActive API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (copy, nonatomic) AVLayerVideoGravity _Nonnull externalPlaybackVideoGravity API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

@interface AVPlayer(AVPlayerProtectedContent)
@property (readonly) BOOL outputObscuredDueToInsufficientExternalProtection API_AVAILABLE(ios(6.0), macos(10.12), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVPlayerHDRMode : NSInteger;
typedef enum AVPlayerHDRMode AVPlayerHDRMode;

enum API_DEPRECATED("No longer supported.", ios(11.2, 26.0), tvos(11.2, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(macos, watchos) AVPlayerHDRMode : NSInteger {
    AVPlayerHDRModeHLG = 1,
    AVPlayerHDRModeHDR10 = 2,
    AVPlayerHDRModeDolbyVision = 4
};
API_DEPRECATED("No longer supported.", ios(11.2, 26.0), tvos(11.2, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(macos, watchos) extern const NSNotificationName _Nonnull AVPlayerAvailableHDRModesDidChangeNotification;
API_AVAILABLE(macos(10.15), ios(13.4), tvos(13.4), visionos(1.0)) API_UNAVAILABLE(watchos) extern const NSNotificationName _Nonnull AVPlayerEligibleForHDRPlaybackDidChangeNotification;

@interface AVPlayer(AVPlayerPlaybackCapabilities)
@property (readonly, class) AVPlayerHDRMode availableHDRModes API_DEPRECATED("No longer supported.", ios(11.2, 26.0), tvos(11.2, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(macos, watchos);
@property (readonly, class) BOOL eligibleForHDRPlayback API_AVAILABLE(ios(13.4), macos(10.15), tvos(13.4), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@interface AVPlayer(AVPlayerVideoDecoderGPUSupport)
@property (nonatomic) uint64_t preferredVideoDecoderGPURegistryID API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

@interface AVPlayer(AVPlayerVideoDisplaySleepPrevention)
@property (nonatomic) BOOL preventsDisplaySleepDuringVideoPlayback API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0)) API_UNAVAILABLE(watchos, visionos);
@end

@interface AVPlayer(AVPlayerAutomaticBackgroundPrevention)
@property (nonatomic) BOOL preventsAutomaticBackgroundingDuringVideoPlayback API_AVAILABLE(visionos(1.0)) API_UNAVAILABLE(ios, macos, tvos, watchos);
@end

enum __attribute__((enum_extensibility(open))) AVPlayerAudiovisualBackgroundPlaybackPolicy : NSInteger;
typedef enum AVPlayerAudiovisualBackgroundPlaybackPolicy AVPlayerAudiovisualBackgroundPlaybackPolicy;

enum API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0)) AVPlayerAudiovisualBackgroundPlaybackPolicy : NSInteger {
    AVPlayerAudiovisualBackgroundPlaybackPolicyAutomatic = 1,
    AVPlayerAudiovisualBackgroundPlaybackPolicyPauses = 2,
    AVPlayerAudiovisualBackgroundPlaybackPolicyContinuesIfPossible = 3
};

@interface AVPlayer(AVPlayerBackgroundSupport)
@property (nonatomic) AVPlayerAudiovisualBackgroundPlaybackPolicy audiovisualBackgroundPlaybackPolicy API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@interface AVPlayer(PlaybackCoordination)
@property (readonly, strong) AVPlayerPlaybackCoordinator *playbackCoordinator API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), watchos(10.2), visionos(1.1))
@interface AVPlayer(AVPlayerOutputSupport)
@property (readwrite, nonatomic, nullable) AVPlayerVideoOutput *videoOutput;
@end

enum __attribute__((enum_extensibility(open))) AVPlayerNetworkResourcePriority : NSInteger;
typedef enum AVPlayerNetworkResourcePriority AVPlayerNetworkResourcePriority;

enum __attribute__((swift_name("AVPlayer.NetworkResourcePriority"))) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) AVPlayerNetworkResourcePriority : NSInteger {
    AVPlayerNetworkResourcePriorityDefault = 0,
    AVPlayerNetworkResourcePriorityLow = 1,
    AVPlayerNetworkResourcePriorityHigh = 2
};

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface AVPlayer(AVPlayerResourceArbitrationSupport)
@property (nonatomic) AVPlayerNetworkResourcePriority networkResourcePriority API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, macos, tvos, watchos)
@interface AVPlayer(AVPlayerSpatialAudioExperience)
@property (copy, nonatomic) CASpatialAudioExperience *intendedSpatialAudioExperience __attribute__((swift_private));
@end

@interface AVPlayer(AVPlayerRoutingPlaybackArbitrationSupport)
@property (readonly, nonatomic) BOOL audioOutputSuppressedDueToNonMixableAudioRoute API_AVAILABLE(ios(26.0), tvos(26.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

@interface AVPlayer(AVPlayerObservation)
@property (getter=isObservationEnabled, readwrite, class) BOOL observationEnabled API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

@interface AVPlayer(AVPlayerAllowsCaptureOfClearKeyVideo)
@property (nonatomic) BOOL allowsCaptureOfClearKeyVideo API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4));
@end

@interface AVPlayer(AVPlayerDeprecated)
@property (getter=isClosedCaptionDisplayEnabled) BOOL closedCaptionDisplayEnabled API_DEPRECATED("No longer supported.", ios(4.0, 11.0), macos(10.7, 10.13), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
@property (retain, nonatomic, nullable) __attribute__((NSObject)) CMClockRef masterClock API_DEPRECATED("No longer supported.", ios(6.0, 18.0), macos(10.8, 15.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
@end

@class AVQueuePlayerInternal;

API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVQueuePlayer : AVPlayer {
@private
    AVQueuePlayerInternal *_queuePlayer;
}
+ (nonnull instancetype)queuePlayerWithItems:(nonnull NSArray<AVPlayerItem *> *)items;
- (nonnull instancetype)initWithItems:(nonnull NSArray<AVPlayerItem *> *)items;
- (nonnull NSArray<AVPlayerItem *> *)items;
- (void)advanceToNextItem;
- (BOOL)canInsertItem:(nonnull AVPlayerItem *)item afterItem:(nullable AVPlayerItem *)afterItem;
- (void)insertItem:(nonnull AVPlayerItem *)item afterItem:(nullable AVPlayerItem *)afterItem;
- (void)removeItem:(nonnull AVPlayerItem *)item;
- (void)removeAllItems;
@end

#ifdef __cplusplus
}
#endif
