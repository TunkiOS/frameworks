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

/// Whether a player can play.
enum AVPlayerStatus : NSInteger {
    /// It never had an item that was ready.
    AVPlayerStatusUnknown = 0,
    /// It can.
    AVPlayerStatusReadyToPlay = 1,
    /// It can't any more, and has to be replaced.
    AVPlayerStatusFailed = 2
};

/// Plays an item: the sound to the loudspeaker, the pictures to its layers.
__attribute__((swift_attr("@MainActor"))) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVPlayer : NSObject {
@private
    AVPlayerInternal *_player;
}
/// Makes one with nothing to play.
- (nonnull instancetype)init;
/// One that plays what is at an address.
+ (nonnull instancetype)playerWithURL:(nonnull NSURL *)URL;
/// One that plays an item, or nothing for nil.
+ (nonnull instancetype)playerWithPlayerItem:(nullable AVPlayerItem *)item;
/// Makes one that plays what is at an address.
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL;
/// Makes one that plays an item, or nothing for nil.
- (nonnull instancetype)initWithPlayerItem:(nullable AVPlayerItem *)item;
/// Whether it can play. Can be observed.
@property (readonly) AVPlayerStatus status;
/// Why it failed. Nil unless the status says that it did.
@property (readonly, nullable) NSError *error;
@end

/// Sent when the rate of a player changes.
extern const NSNotificationName _Nonnull AVPlayerRateDidChangeNotification API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// Why the rate changed, in that notification.
extern NSString *const _Nonnull AVPlayerRateDidChangeReasonKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Who changed the rate, if several people watch together.
extern NSString *const _Nonnull AVPlayerRateDidChangeOriginatingParticipantKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Why the rate of a player changed.
typedef NSString *AVPlayerRateDidChangeReason __attribute__((swift_wrapper(enum)));
/// Somebody asked for it.
extern const AVPlayerRateDidChangeReason _Nonnull AVPlayerRateDidChangeReasonSetRateCalled API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Somebody asked for it, but it couldn't be done.
extern const AVPlayerRateDidChangeReason _Nonnull AVPlayerRateDidChangeReasonSetRateFailed API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Something else needed the loudspeaker.
extern const AVPlayerRateDidChangeReason _Nonnull AVPlayerRateDidChangeReasonAudioSessionInterrupted API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The program was hidden.
extern const AVPlayerRateDidChangeReason _Nonnull AVPlayerRateDidChangeReasonAppBackgrounded API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The present was reached.
extern const AVPlayerRateDidChangeReason _Nonnull AVPlayerRateDidChangeReasonPlayheadReachedLiveEdge API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), watchos(26.4), visionos(26.4));
/// The start was reached backwards.
extern const AVPlayerRateDidChangeReason _Nonnull AVPlayerRateDidChangeReasonReversePlaybackReachedStartOfSeekableRange API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), watchos(26.4), visionos(26.4));
enum __attribute__((enum_extensibility(open))) AVPlayerTimeControlStatus : NSInteger;
typedef enum AVPlayerTimeControlStatus AVPlayerTimeControlStatus;

/// What a player does.
enum API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0)) AVPlayerTimeControlStatus : NSInteger {
    /// It stands.
    AVPlayerTimeControlStatusPaused = 0,
    /// It wants to play, and waits for something.
    AVPlayerTimeControlStatusWaitingToPlayAtSpecifiedRate = 1,
    /// It plays.
    AVPlayerTimeControlStatusPlaying = 2
};
/// Why a player waits.
typedef NSString *AVPlayerWaitingReason __attribute__((swift_wrapper(enum)));
/// It gets more, so that it doesn't have to stop again.
extern const AVPlayerWaitingReason _Nonnull AVPlayerWaitingToMinimizeStallsReason API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
/// It finds out if it gets data fast enough.
extern const AVPlayerWaitingReason _Nonnull AVPlayerWaitingWhileEvaluatingBufferingRateReason API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
/// It has nothing to play.
extern const AVPlayerWaitingReason _Nonnull AVPlayerWaitingWithNoItemToPlayReason API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
/// Others aren't ready yet.
extern const AVPlayerWaitingReason _Nonnull AVPlayerWaitingForCoordinatedPlaybackReason API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Playing and stopping.
@interface AVPlayer(AVPlayerPlaybackControl)
/// How fast it plays or wants to. 0 is not at all, and below that is backwards.
@property float rate;
/// The rate that play sets.
@property (nonatomic) float defaultRate API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// Plays at the default rate.
- (void)play;
/// Stops.
- (void)pause;
/// Whether it plays, waits or stands. Can be observed.
@property (readonly) AVPlayerTimeControlStatus timeControlStatus API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0), visionos(1.0));
/// Why it waits, or nil. Can be observed.
@property (readonly, nullable) AVPlayerWaitingReason reasonForWaitingToPlay API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0), visionos(1.0));
/// Plays with what there is, without waiting for more.
- (void)playImmediatelyAtRate:(float)rate API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
@end

enum __attribute__((enum_extensibility(open))) AVPlayerActionAtItemEnd : NSInteger;
typedef enum AVPlayerActionAtItemEnd AVPlayerActionAtItemEnd;

/// What a player does when an item ends.
enum AVPlayerActionAtItemEnd : NSInteger {
    /// Goes on with the next one. Only for a queue player.
    AVPlayerActionAtItemEndAdvance = 0,
    /// Stops.
    AVPlayerActionAtItemEndPause = 1,
    /// Nothing: the time goes on.
    AVPlayerActionAtItemEndNone = 2
};

/// What it plays.
@interface AVPlayer(AVPlayerItemControl)
/// The item that is played now, or nil. Can be observed.
@property (readonly, nullable) AVPlayerItem *currentItem;
/// Plays another item, or nothing. An item of another player throws.
- (void)replaceCurrentItemWithPlayerItem:(nullable AVPlayerItem *)item;
/// What it does when an item ends.
@property AVPlayerActionAtItemEnd actionAtItemEnd;
@end

/// Where it plays.
@interface AVPlayer(AVPlayerTimeControl)
/// The time that is played now.
- (CMTime)currentTime;
/// Goes to a date. Files have none, so nothing happens here.
- (void)seekToDate:(nonnull NSDate *)date;
/// Goes to a date, and calls back. Files have none, so the answer is NO here.
- (void)seekToDate:(nonnull NSDate *)date completionHandler:(nonnull void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Goes to a time.
- (void)seekToTime:(CMTime)time;
/// Goes to a time, or to one that is near enough.
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter;
/// Goes to a time, and calls back on the main queue. The answer is NO if another call came first.
- (void)seekToTime:(CMTime)time completionHandler:(nonnull void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Goes to a time or one that is near enough, and calls back. Here it is always the time itself.
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter completionHandler:(nonnull void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// Starting at an exact time.
@interface AVPlayer(AVPlayerAdvancedRateControl)
/// Whether it waits until there is enough to play on.
@property (nonatomic) BOOL automaticallyWaitsToMinimizeStalling API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0), visionos(1.0));
/// Plays so that a time of the item is heard at a time of the host's clock.
- (void)setRate:(float)rate time:(CMTime)itemTime atHostTime:(CMTime)hostClockTime API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Gets ready to play at a rate, and calls back.
- (void)prerollAtRate:(float)rate completionHandler:(nullable void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Stops getting ready. The answer is NO then.
- (void)cancelPendingPrerolls API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The clock it follows, or NULL for its own.
@property (retain, nonatomic, nullable) __attribute__((NSObject)) CMClockRef sourceClock API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

/// Being told the time.
@interface AVPlayer(AVPlayerTimeObservation)
/// Calls a block at every interval while the time goes on, and when it jumps. The result has to be kept and given to
/// removeTimeObserver:.
- (nonnull id)addPeriodicTimeObserverForInterval:(CMTime)interval queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(CMTime))block;
/// Calls a block when one of some times is passed. The result has to be kept and given to removeTimeObserver:.
- (nonnull id)addBoundaryTimeObserverForTimes:(nonnull NSArray<NSValue *> *)times queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block;
/// Ends what one of the methods for observers began.
- (void)removeTimeObserver:(nonnull id)observer;
@end

/// How loud it is.
@interface AVPlayer(AVPlayerMediaControl)
/// How loud it is, from 0 to 1.
@property float volume API_AVAILABLE(ios(7.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether it is silent, whatever its volume.
@property (getter=isMuted) BOOL muted API_AVAILABLE(ios(7.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// Not offered on a Mac.
@interface AVPlayer(AVPlayerAudioSessionParticipation)
@property (readonly, nonatomic) BOOL disconnectedFromSystemAudio API_AVAILABLE(ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) API_UNAVAILABLE(macCatalyst, macos);
- (void)setDisconnectedFromSystemAudio:(BOOL)disconnected completionHandler:(nullable void (^)(void))completionHandler __attribute__((swift_private)) API_AVAILABLE(ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) API_UNAVAILABLE(macos, macCatalyst);
@end

@class AVPlayerMediaSelectionCriteria;

/// Choosing languages.
@interface AVPlayer(AVPlayerAutomaticMediaSelection)
/// Whether it chooses for every new item what fits the criteria.
@property BOOL appliesMediaSelectionCriteriaAutomatically API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
/// Sets what is wanted for a characteristic, or nothing special for nil.
- (void)setMediaSelectionCriteria:(nullable AVPlayerMediaSelectionCriteria *)criteria forMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// What is wanted for a characteristic, or nil.
- (nullable AVPlayerMediaSelectionCriteria *)mediaSelectionCriteriaForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// Where it is heard.
@interface AVPlayer(AVPlayerAudioDeviceSupport)
/// The device it is heard on, or nil. Kept, but there is one loudspeaker here.
@property (copy, nullable) NSString *audioOutputDeviceUniqueID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

/// Playing on another device. Not offered here.
@interface AVPlayer(AVPlayerExternalPlaybackSupport)
/// Whether another device may play. Kept, but not used here.
@property BOOL allowsExternalPlayback API_AVAILABLE(ios(6.0), macos(10.11), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Whether another device plays. Never here.
@property (readonly, getter=isExternalPlaybackActive) BOOL externalPlaybackActive API_AVAILABLE(ios(6.0), macos(10.11), tvos(9.0)) API_UNAVAILABLE(watchos, visionos);
/// Not offered on a Mac.
@property BOOL usesExternalPlaybackWhileExternalScreenIsActive API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos, visionos);
/// Not offered on a Mac.
@property (copy, nonatomic) AVLayerVideoGravity _Nonnull externalPlaybackVideoGravity API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

/// Protected media.
@interface AVPlayer(AVPlayerProtectedContent)
/// Whether the picture is hidden from a display that isn't protected. Never here.
@property (readonly) BOOL outputObscuredDueToInsufficientExternalProtection API_AVAILABLE(ios(6.0), macos(10.12), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVPlayerHDRMode : NSInteger;
typedef enum AVPlayerHDRMode AVPlayerHDRMode;

/// A kind of bright pictures.
enum API_DEPRECATED("No longer supported.", ios(11.2, 26.0), tvos(11.2, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(macos, watchos) AVPlayerHDRMode : NSInteger {
    /// HLG.
    AVPlayerHDRModeHLG = 1,
    /// HDR10.
    AVPlayerHDRModeHDR10 = 2,
    /// Dolby Vision.
    AVPlayerHDRModeDolbyVision = 4
};
/// Sent when other bright pictures can be shown.
API_DEPRECATED("No longer supported.", ios(11.2, 26.0), tvos(11.2, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(macos, watchos) extern const NSNotificationName _Nonnull AVPlayerAvailableHDRModesDidChangeNotification;
/// Sent when it changes whether bright pictures can be shown.
API_AVAILABLE(macos(10.15), ios(13.4), tvos(13.4), visionos(1.0)) API_UNAVAILABLE(watchos) extern const NSNotificationName _Nonnull AVPlayerEligibleForHDRPlaybackDidChangeNotification;

/// Bright pictures.
@interface AVPlayer(AVPlayerPlaybackCapabilities)
/// The kinds of bright pictures that can be shown. None here.
@property (readonly, class) AVPlayerHDRMode availableHDRModes API_DEPRECATED("No longer supported.", ios(11.2, 26.0), tvos(11.2, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(macos, watchos);
/// Whether bright pictures can be shown. Never here.
@property (readonly, class) BOOL eligibleForHDRPlayback API_AVAILABLE(ios(13.4), macos(10.15), tvos(13.4), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// Which graphics processor decodes.
@interface AVPlayer(AVPlayerVideoDecoderGPUSupport)
/// The number of the graphics processor. Kept, but not used here.
@property (nonatomic) uint64_t preferredVideoDecoderGPURegistryID API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

/// Keeping the display on.
@interface AVPlayer(AVPlayerVideoDisplaySleepPrevention)
/// Whether the display stays on while pictures play. Kept, but it has no effect here.
@property (nonatomic) BOOL preventsDisplaySleepDuringVideoPlayback API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// Not offered on a Mac.
@interface AVPlayer(AVPlayerAutomaticBackgroundPrevention)
/// Whether the program stays in front while pictures play. Not offered on a Mac.
@property (nonatomic) BOOL preventsAutomaticBackgroundingDuringVideoPlayback API_AVAILABLE(visionos(1.0)) API_UNAVAILABLE(ios, macos, tvos, watchos);
@end

enum __attribute__((enum_extensibility(open))) AVPlayerAudiovisualBackgroundPlaybackPolicy : NSInteger;
typedef enum AVPlayerAudiovisualBackgroundPlaybackPolicy AVPlayerAudiovisualBackgroundPlaybackPolicy;

/// What happens to pictures while the program is hidden.
enum API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0)) AVPlayerAudiovisualBackgroundPlaybackPolicy : NSInteger {
    /// The system decides.
    AVPlayerAudiovisualBackgroundPlaybackPolicyAutomatic = 1,
    /// They stop.
    AVPlayerAudiovisualBackgroundPlaybackPolicyPauses = 2,
    /// They go on if they can.
    AVPlayerAudiovisualBackgroundPlaybackPolicyContinuesIfPossible = 3
};

/// Playing while the program is hidden.
@interface AVPlayer(AVPlayerBackgroundSupport)
/// What happens to pictures then. Kept, but it changes nothing here.
@property (nonatomic) AVPlayerAudiovisualBackgroundPlaybackPolicy audiovisualBackgroundPlaybackPolicy API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

/// Playing together with others.
@interface AVPlayer(PlaybackCoordination)
/// What keeps several players together. Nil here.
@property (readonly, strong, nonnull) AVPlayerPlaybackCoordinator *playbackCoordinator API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// Pictures for the program.
API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), watchos(10.2), visionos(1.1))
@interface AVPlayer(AVPlayerOutputSupport)
/// Where the pictures go besides its layers. Kept, but nothing is sent here.
@property (readwrite, nonatomic, nullable) AVPlayerVideoOutput *videoOutput;
@end

enum __attribute__((enum_extensibility(open))) AVPlayerNetworkResourcePriority : NSInteger;
typedef enum AVPlayerNetworkResourcePriority AVPlayerNetworkResourcePriority;

/// How important a player is to the network.
enum __attribute__((swift_name("AVPlayer.NetworkResourcePriority"))) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) AVPlayerNetworkResourcePriority : NSInteger {
    /// As important as others.
    AVPlayerNetworkResourcePriorityDefault = 0,
    /// Less.
    AVPlayerNetworkResourcePriorityLow = 1,
    /// More.
    AVPlayerNetworkResourcePriorityHigh = 2
};

/// Sharing the network.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface AVPlayer(AVPlayerResourceArbitrationSupport)
/// How important it is compared with others. Kept, but not used here.
@property (nonatomic) AVPlayerNetworkResourcePriority networkResourcePriority API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

/// Spatial sound.
API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, macos, tvos, watchos)
@interface AVPlayer(AVPlayerSpatialAudioExperience)
/// What spatial sound should be like. Not offered here.
@property (copy, nonatomic, nonnull) CASpatialAudioExperience *intendedSpatialAudioExperience __attribute__((swift_private));
@end

/// Not offered on a Mac.
@interface AVPlayer(AVPlayerRoutingPlaybackArbitrationSupport)
@property (readonly, nonatomic) BOOL audioOutputSuppressedDueToNonMixableAudioRoute API_AVAILABLE(ios(26.0), tvos(26.0)) API_UNAVAILABLE(macos, watchos, visionos);
@end

/// Watching it from SwiftUI.
@interface AVPlayer(AVPlayerObservation)
@property (getter=isObservationEnabled, readwrite, class) BOOL observationEnabled API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

/// Recording protected pictures.
@interface AVPlayer(AVPlayerAllowsCaptureOfClearKeyVideo)
/// Whether recordings may have pictures that only a simple key protects.
@property (nonatomic) BOOL allowsCaptureOfClearKeyVideo API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4));
@end

/// Its older properties.
@interface AVPlayer(AVPlayerDeprecated)
/// Whether captions are shown. Kept, but none are drawn here.
@property (getter=isClosedCaptionDisplayEnabled) BOOL closedCaptionDisplayEnabled API_DEPRECATED("No longer supported.", ios(4.0, 11.0), macos(10.7, 10.13), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
/// The clock it follows, or NULL for its own.
@property (retain, nonatomic, nullable) __attribute__((NSObject)) CMClockRef masterClock API_DEPRECATED("No longer supported.", ios(6.0, 18.0), macos(10.8, 15.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
@end

@class AVQueuePlayerInternal;

/// Plays several items, one after another.
API_AVAILABLE(macos(10.7), ios(4.1), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVQueuePlayer : AVPlayer {
@private
    AVQueuePlayerInternal *_queuePlayer;
}
/// One for some items.
+ (nonnull instancetype)queuePlayerWithItems:(nonnull NSArray<AVPlayerItem *> *)items;
/// Makes one for some items. The same item twice throws.
- (nonnull instancetype)initWithItems:(nonnull NSArray<AVPlayerItem *> *)items;
/// The items that are played now and later.
- (nonnull NSArray<AVPlayerItem *> *)items;
/// Ends the current item, and goes on with the next one.
- (void)advanceToNextItem;
/// Whether an item can come after another, or at the end for nil.
- (BOOL)canInsertItem:(nonnull AVPlayerItem *)item afterItem:(nullable AVPlayerItem *)afterItem;
/// Puts an item after another, or at the end for nil.
- (void)insertItem:(nonnull AVPlayerItem *)item afterItem:(nullable AVPlayerItem *)afterItem;
/// Takes out an item. The next one follows if it was playing.
- (void)removeItem:(nonnull AVPlayerItem *)item;
/// Takes out all items, and stops.
- (void)removeAllItems;
@end

#ifdef __cplusplus
}
#endif
