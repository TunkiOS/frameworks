#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVPlayer.h>
#import <AVFoundation/AVPlaybackCoordinationMedium.h>
#import <CoreMedia/CMTime.h>

@class AVPlaybackCoordinator;
@class AVCoordinatedPlaybackParticipant;
/// Why somebody who watches with others has to wait.
typedef NSString *AVCoordinatedPlaybackSuspensionReason API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

/// Waits for this reason: audio session interrupted.
extern const AVCoordinatedPlaybackSuspensionReason _Nonnull AVCoordinatedPlaybackSuspensionReasonAudioSessionInterrupted API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Waits for this reason: stall recovery.
extern const AVCoordinatedPlaybackSuspensionReason _Nonnull AVCoordinatedPlaybackSuspensionReasonStallRecovery API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Waits for this reason: playing interstitial.
extern const AVCoordinatedPlaybackSuspensionReason _Nonnull AVCoordinatedPlaybackSuspensionReasonPlayingInterstitial API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Waits for this reason: coordinated playback not possible.
extern const AVCoordinatedPlaybackSuspensionReason _Nonnull AVCoordinatedPlaybackSuspensionReasonCoordinatedPlaybackNotPossible API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Waits for this reason: user action required.
extern const AVCoordinatedPlaybackSuspensionReason _Nonnull AVCoordinatedPlaybackSuspensionReasonUserActionRequired API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Waits for this reason: user is changing current time.
extern const AVCoordinatedPlaybackSuspensionReason _Nonnull AVCoordinatedPlaybackSuspensionReasonUserIsChangingCurrentTime API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCoordinatedPlaybackSuspension : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) AVCoordinatedPlaybackSuspensionReason _Nonnull reason;
@property (readonly, nonatomic) NSDate * _Nonnull beginDate;
- (void)end;
- (void)endProposingNewTime:(CMTime)time;
@end

/// Sent when this has changed for people who watch together: other participants.
extern const NSNotificationName _Nonnull AVPlaybackCoordinatorOtherParticipantsDidChangeNotification API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Sent when this has changed for people who watch together: suspension reasons.
extern const NSNotificationName _Nonnull AVPlaybackCoordinatorSuspensionReasonsDidChangeNotification API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlaybackCoordinator : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSArray<AVCoordinatedPlaybackParticipant *> * _Nonnull otherParticipants;
@property (readonly, nonatomic) NSArray<AVCoordinatedPlaybackSuspensionReason> * _Nonnull suspensionReasons;
- (nonnull AVCoordinatedPlaybackSuspension *)beginSuspensionForReason:(nonnull AVCoordinatedPlaybackSuspensionReason)suspensionReason;
- (CMTime)expectedItemTimeAtHostTime:(CMTime)hostClockTime;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVCoordinatedPlaybackParticipant : NSObject
@property (readonly, nonatomic) NSArray<AVCoordinatedPlaybackSuspensionReason> * _Nonnull suspensionReasons;
@property (readonly, getter=isReadyToPlay, nonatomic) BOOL readyToPlay;
@property (readonly, nonatomic) NSUUID * _Nonnull identifier;
@end

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlaybackCoordinator(AVCoordinatedPlaybackPolicies)
- (void)setParticipantLimit:(NSInteger)participantLimit forWaitingOutSuspensionsWithReason:(nonnull AVCoordinatedPlaybackSuspensionReason)reason;
- (NSInteger)participantLimitForWaitingOutSuspensionsWithReason:(nonnull AVCoordinatedPlaybackSuspensionReason)reason;
@property (copy, nonatomic) NSArray<AVCoordinatedPlaybackSuspensionReason> * _Nonnull suspensionReasonsThatTriggerWaiting;
@property (assign, nonatomic) BOOL pauseSnapsToMediaTimeOfOriginator;
@end

@protocol AVPlayerPlaybackCoordinatorDelegate;

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerPlaybackCoordinator : AVPlaybackCoordinator
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, weak) AVPlayer * _Nullable player;
/// Who is asked and told. Not kept alive.
@property (weak) id<AVPlayerPlaybackCoordinatorDelegate> _Nullable delegate;
@end

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerPlaybackCoordinator(AVPlaybackCoordinationMediumSupport)
- (BOOL)coordinateUsingCoordinationMedium:(AVPlaybackCoordinationMedium * _Nullable)coordinationMedium error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) AVPlaybackCoordinationMedium *playbackCoordinationMedium API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVPlayerPlaybackCoordinatorDelegate <NSObject>
@optional
- (nonnull NSString *)playbackCoordinator:(nonnull AVPlayerPlaybackCoordinator *)coordinator identifierForPlayerItem:(nonnull AVPlayerItem *)playerItem;
- (nonnull NSArray<NSValue *> *)playbackCoordinator:(nonnull AVPlayerPlaybackCoordinator *)coordinator interstitialTimeRangesForPlayerItem:(nonnull AVPlayerItem *)playerItem API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@protocol AVPlaybackCoordinatorPlaybackControlDelegate;
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVDelegatingPlaybackCoordinatorRateChangeOptions : NSUInteger;
typedef enum AVDelegatingPlaybackCoordinatorRateChangeOptions AVDelegatingPlaybackCoordinatorRateChangeOptions API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);

enum AVDelegatingPlaybackCoordinatorRateChangeOptions : NSUInteger {
    AVDelegatingPlaybackCoordinatorRateChangeOptionPlayImmediately = (1UL << 0)
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVDelegatingPlaybackCoordinatorSeekOptions : NSUInteger;
typedef enum AVDelegatingPlaybackCoordinatorSeekOptions AVDelegatingPlaybackCoordinatorSeekOptions API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);

enum AVDelegatingPlaybackCoordinatorSeekOptions : NSUInteger {
    AVDelegatingPlaybackCoordinatorSeekOptionResumeImmediately = (1UL << 0)
};

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVDelegatingPlaybackCoordinator : AVPlaybackCoordinator
- (nonnull instancetype)initWithPlaybackControlDelegate:(nonnull id<AVPlaybackCoordinatorPlaybackControlDelegate>)playbackControlDelegate;
@property (readonly, nonatomic, weak) id<AVPlaybackCoordinatorPlaybackControlDelegate> _Nullable playbackControlDelegate;
- (void)coordinateRateChangeToRate:(float)rate options:(AVDelegatingPlaybackCoordinatorRateChangeOptions)options;
- (void)coordinateSeekToTime:(CMTime)time options:(AVDelegatingPlaybackCoordinatorSeekOptions)options;
- (void)transitionToItemWithIdentifier:(NSString * _Nullable)itemIdentifier proposingInitialTimingBasedOnTimebase:(CMTimebaseRef _Nullable)snapshotTimebase;
@property (readonly, nonatomic, nullable) NSString *currentItemIdentifier;
- (void)reapplyCurrentItemStateToPlaybackControlDelegate;
@end

@class AVDelegatingPlaybackCoordinatorPlayCommand;
@class AVDelegatingPlaybackCoordinatorPauseCommand;
@class AVDelegatingPlaybackCoordinatorSeekCommand;
@class AVDelegatingPlaybackCoordinatorBufferingCommand;

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVPlaybackCoordinatorPlaybackControlDelegate <NSObject>
- (void)playbackCoordinator:(nonnull AVDelegatingPlaybackCoordinator *)coordinator didIssuePlayCommand:(nonnull AVDelegatingPlaybackCoordinatorPlayCommand *)playCommand completionHandler:(nonnull void (^)(void))completionHandler;
- (void)playbackCoordinator:(nonnull AVDelegatingPlaybackCoordinator *)coordinator didIssuePauseCommand:(nonnull AVDelegatingPlaybackCoordinatorPauseCommand *)pauseCommand completionHandler:(nonnull void (^)(void))completionHandler;
- (void)playbackCoordinator:(nonnull AVDelegatingPlaybackCoordinator *)coordinator didIssueSeekCommand:(nonnull AVDelegatingPlaybackCoordinatorSeekCommand *)seekCommand completionHandler:(nonnull void (^)(void))completionHandler;
- (void)playbackCoordinator:(nonnull AVDelegatingPlaybackCoordinator *)coordinator didIssueBufferingCommand:(nonnull AVDelegatingPlaybackCoordinatorBufferingCommand *)bufferingCommand completionHandler:(nonnull void (^)(void))completionHandler;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVDelegatingPlaybackCoordinatorPlaybackControlCommand : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, nullable) AVCoordinatedPlaybackParticipant *originator;
@property (readonly, nonatomic) NSString * _Nonnull expectedCurrentItemIdentifier;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVDelegatingPlaybackCoordinatorPlayCommand : AVDelegatingPlaybackCoordinatorPlaybackControlCommand
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) float rate;
@property (readonly, nonatomic) CMTime itemTime;
@property (readonly, nonatomic) CMTime hostClockTime;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVDelegatingPlaybackCoordinatorBufferingCommand : AVDelegatingPlaybackCoordinatorPlaybackControlCommand
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) float anticipatedPlaybackRate;
@property (readonly, nonatomic, nullable) NSDate *completionDueDate;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVDelegatingPlaybackCoordinatorPauseCommand : AVDelegatingPlaybackCoordinatorPlaybackControlCommand
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) BOOL shouldBufferInAnticipationOfPlayback;
@property (readonly, nonatomic) float anticipatedPlaybackRate;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVDelegatingPlaybackCoordinatorSeekCommand : AVDelegatingPlaybackCoordinatorPlaybackControlCommand
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) CMTime itemTime;
@property (readonly, nonatomic) BOOL shouldBufferInAnticipationOfPlayback;
@property (readonly, nonatomic) float anticipatedPlaybackRate;
@property (readonly, nonatomic, nullable) NSDate *completionDueDate;
@end

#ifdef __cplusplus
}
#endif
