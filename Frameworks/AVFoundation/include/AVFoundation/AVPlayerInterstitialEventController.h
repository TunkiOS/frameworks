#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVPlayer.h>
#import <AVFoundation/AVPlayerItem.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVPlayerInterstitialEventRestrictions : NSUInteger;
typedef enum AVPlayerInterstitialEventRestrictions AVPlayerInterstitialEventRestrictions;

enum __attribute__((swift_name("AVPlayerInterstitialEvent.Restrictions"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0)) AVPlayerInterstitialEventRestrictions : NSUInteger {
    AVPlayerInterstitialEventRestrictionNone = 0UL,
    AVPlayerInterstitialEventRestrictionConstrainsSeekingForwardInPrimaryContent = (1UL << 0),
    AVPlayerInterstitialEventRestrictionRequiresPlaybackAtPreferredRateForAdvancement = (1UL << 2),
    AVPlayerInterstitialEventRestrictionDefaultPolicy = AVPlayerInterstitialEventRestrictionNone
};
/// Where something is played in between.
typedef NSString *AVPlayerInterstitialEventCue __attribute__((swift_wrapper(enum))) __attribute__((swift_name("AVPlayerInterstitialEvent.Cue"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// At a time of its own.
extern const AVPlayerInterstitialEventCue _Nonnull AVPlayerInterstitialEventNoCue API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// Before the start.
extern const AVPlayerInterstitialEventCue _Nonnull AVPlayerInterstitialEventJoinCue API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// After the end.
extern const AVPlayerInterstitialEventCue _Nonnull AVPlayerInterstitialEventLeaveCue API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
enum __attribute__((enum_extensibility(open))) AVPlayerInterstitialEventTimelineOccupancy : NSInteger;
typedef enum AVPlayerInterstitialEventTimelineOccupancy AVPlayerInterstitialEventTimelineOccupancy;

enum __attribute__((swift_name("AVPlayerInterstitialEvent.TimelineOccupancy"))) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0)) AVPlayerInterstitialEventTimelineOccupancy : NSInteger {
    AVPlayerInterstitialEventTimelineOccupancySinglePoint = 0,
    AVPlayerInterstitialEventTimelineOccupancyFill = 1
};
@class AVPlayerInterstitialEvent;
enum __attribute__((enum_extensibility(open))) AVPlayerInterstitialEventAssetListResponseStatus : NSInteger;
typedef enum AVPlayerInterstitialEventAssetListResponseStatus AVPlayerInterstitialEventAssetListResponseStatus;

enum API_AVAILABLE(macos(13.3), ios(16.4), tvos(16.4), watchos(9.4), visionos(1.0)) AVPlayerInterstitialEventAssetListResponseStatus : NSInteger {
    AVPlayerInterstitialEventAssetListResponseStatusAvailable = 0,
    AVPlayerInterstitialEventAssetListResponseStatusCleared = 1,
    AVPlayerInterstitialEventAssetListResponseStatusUnavailable = 2
};
enum __attribute__((enum_extensibility(open))) AVPlayerInterstitialEventSkippableEventState : NSInteger;
typedef enum AVPlayerInterstitialEventSkippableEventState AVPlayerInterstitialEventSkippableEventState;

enum __attribute__((swift_name("AVPlayerInterstitialEvent.SkippableEventState"))) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) AVPlayerInterstitialEventSkippableEventState : NSInteger {
    AVPlayerInterstitialEventSkippableEventStateNotSkippable = 0,
    AVPlayerInterstitialEventSkippableEventStateNotYetEligible = 1,
    AVPlayerInterstitialEventSkippableEventStateEligible = 2,
    AVPlayerInterstitialEventSkippableEventStateNoLongerEligible = 3
};

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0))
@interface AVPlayerInterstitialEvent : NSObject <NSCopying>
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)interstitialEventWithPrimaryItem:(nonnull AVPlayerItem *)primaryItem identifier:(nullable NSString *)identifier time:(CMTime)time templateItems:(nonnull NSArray<AVPlayerItem *> *)templateItems restrictions:(AVPlayerInterstitialEventRestrictions)restrictions resumptionOffset:(CMTime)resumptionOffset playoutLimit:(CMTime)playoutLimit userDefinedAttributes:(nullable NSDictionary *)userDefinedAttributes __attribute__((swift_private)) API_DEPRECATED("No longer supported.", macos(12.0, 15.0), ios(15.0, 18.0), tvos(15.0, 18.0), watchos(8.0, 11.0)) API_UNAVAILABLE(visionos);
+ (nonnull instancetype)interstitialEventWithPrimaryItem:(nonnull AVPlayerItem *)primaryItem identifier:(nullable NSString *)identifier date:(nonnull NSDate *)date templateItems:(nonnull NSArray<AVPlayerItem *> *)templateItems restrictions:(AVPlayerInterstitialEventRestrictions)restrictions resumptionOffset:(CMTime)resumptionOffset playoutLimit:(CMTime)playoutLimit userDefinedAttributes:(nullable NSDictionary *)userDefinedAttributes __attribute__((swift_private)) API_DEPRECATED("No longer supported.", macos(12.0, 15.0), ios(15.0, 18.0), tvos(15.0, 18.0), watchos(8.0, 11.0)) API_UNAVAILABLE(visionos);
+ (nonnull instancetype)interstitialEventWithPrimaryItem:(nonnull AVPlayerItem *)primaryItem time:(CMTime)time API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
+ (nonnull instancetype)interstitialEventWithPrimaryItem:(nonnull AVPlayerItem *)primaryItem date:(nonnull NSDate *)date API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readonly, nonatomic, weak) AVPlayerItem * _Nullable primaryItem;
@property (readonly, nonatomic) NSString * _Nonnull identifier;
@property (readonly, nonatomic) CMTime time;
@property (readonly, nonatomic, nullable) NSDate *date;
@property (readonly, nonatomic) NSArray<AVPlayerItem *> * _Nonnull templateItems;
@property (readonly, nonatomic) AVPlayerInterstitialEventRestrictions restrictions;
@property (readonly, nonatomic) CMTime resumptionOffset;
@property (readonly, nonatomic) CMTime playoutLimit;
@property (readonly, nonatomic) BOOL alignsStartWithPrimarySegmentBoundary API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readonly, nonatomic) BOOL alignsResumptionWithPrimarySegmentBoundary API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readonly, nonatomic) AVPlayerInterstitialEventCue _Nonnull cue API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readonly, nonatomic) BOOL willPlayOnce API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readonly, nonatomic) NSDictionary * _Nonnull userDefinedAttributes;
@property (readonly, nullable) NSDictionary *assetListResponse API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4), visionos(1.0));
@property (readonly, nullable) NSString *scheduleIdentifier API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4));
@property (readonly, nonatomic) AVPlayerInterstitialEventTimelineOccupancy timelineOccupancy API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readonly, nonatomic) BOOL supplementsPrimaryContent API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readonly, nonatomic) BOOL contentMayVary API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readonly, nonatomic) CMTimeRange skipControlTimeRange API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly, nonatomic, nullable) NSString *skipControlLocalizedLabelBundleKey API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

@interface AVPlayerInterstitialEvent(MutableEvents)
@property (readwrite, nonatomic, weak) AVPlayerItem * _Nullable primaryItem API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, copy, nonatomic) NSString * _Nonnull identifier API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, nonatomic) CMTime time API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, copy, nonatomic, nullable) NSDate *date API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, copy, nonatomic) NSArray<AVPlayerItem *> * _Nonnull templateItems API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, nonatomic) AVPlayerInterstitialEventRestrictions restrictions API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, nonatomic) CMTime resumptionOffset API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, nonatomic) CMTime playoutLimit API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, nonatomic) BOOL alignsStartWithPrimarySegmentBoundary API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, nonatomic) BOOL alignsResumptionWithPrimarySegmentBoundary API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, retain, nonatomic) AVPlayerInterstitialEventCue _Nonnull cue API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, nonatomic) BOOL willPlayOnce API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, copy, nonatomic) NSDictionary * _Nonnull userDefinedAttributes API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readwrite, nonatomic) AVPlayerInterstitialEventTimelineOccupancy timelineOccupancy API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readwrite, nonatomic) BOOL supplementsPrimaryContent API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readwrite, nonatomic) BOOL contentMayVary API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readwrite, nonatomic) CMTime plannedDuration API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@property (readwrite, nonatomic) CMTimeRange skipControlTimeRange API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readwrite, copy, nonatomic, nullable) NSString *skipControlLocalizedLabelBundleKey API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0))
@interface AVPlayerInterstitialEventMonitor : NSObject
+ (nonnull instancetype)interstitialEventMonitorWithPrimaryPlayer:(nonnull AVPlayer *)primaryPlayer;
- (nonnull instancetype)initWithPrimaryPlayer:(nonnull AVPlayer *)primaryPlayer __attribute__((objc_designated_initializer));
@property (readonly, nonatomic, weak) AVPlayer * _Nullable primaryPlayer;
@property (readonly, nonatomic) AVQueuePlayer * _Nonnull interstitialPlayer;
@property (readonly, copy) NSArray<AVPlayerInterstitialEvent *> * _Nonnull events;
@property (readonly, nullable) AVPlayerInterstitialEvent *currentEvent;
@property (readonly) AVPlayerInterstitialEventSkippableEventState currentEventSkippableState API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly, nullable) NSString *currentEventSkipControlLabel API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

/// Sent by a monitor of what is played in between, for this: events did change.
extern const NSNotificationName _Nonnull AVPlayerInterstitialEventMonitorEventsDidChangeNotification API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// Sent by a monitor of what is played in between, for this: current event did change.
extern const NSNotificationName _Nonnull AVPlayerInterstitialEventMonitorCurrentEventDidChangeNotification API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// Sent by a monitor of what is played in between, for this: asset list response status did change.
extern const NSNotificationName _Nonnull AVPlayerInterstitialEventMonitorAssetListResponseStatusDidChangeNotification API_AVAILABLE(macos(13.3), ios(16.4), tvos(16.4), watchos(9.4), visionos(1.0));
/// What a notification of such a monitor has with it: asset list response status did change event.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorAssetListResponseStatusDidChangeEventKey API_AVAILABLE(macos(13.3), ios(16.4), tvos(16.4), watchos(9.4), visionos(1.0));
/// What a notification of such a monitor has with it: asset list response status did change status.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorAssetListResponseStatusDidChangeStatusKey API_AVAILABLE(macos(13.3), ios(16.4), tvos(16.4), watchos(9.4), visionos(1.0));
/// What a notification of such a monitor has with it: asset list response status did change error.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorAssetListResponseStatusDidChangeErrorKey API_AVAILABLE(macos(13.3), ios(16.4), tvos(16.4), watchos(9.4), visionos(1.0));
/// Sent by a monitor of what is played in between, for this: current event skippable state did change.
extern const NSNotificationName _Nonnull AVPlayerInterstitialEventMonitorCurrentEventSkippableStateDidChangeNotification API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What a notification of such a monitor has with it: current event skippable state did change event.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorCurrentEventSkippableStateDidChangeEventKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What a notification of such a monitor has with it: current event skippable state did change state.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorCurrentEventSkippableStateDidChangeStateKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What a notification of such a monitor has with it: current event skippable state did change skip control label.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorCurrentEventSkippableStateDidChangeSkipControlLabelKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Sent by a monitor of what is played in between, for this: current event skipped.
extern const NSNotificationName _Nonnull AVPlayerInterstitialEventMonitorCurrentEventSkippedNotification API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What a notification of such a monitor has with it: current event skipped event.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorCurrentEventSkippedEventKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Sent by a monitor of what is played in between, for this: interstitial event was unscheduled.
extern const NSNotificationName _Nonnull AVPlayerInterstitialEventMonitorInterstitialEventWasUnscheduledNotification API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What a notification of such a monitor has with it: interstitial event was unscheduled event.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorInterstitialEventWasUnscheduledEventKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What a notification of such a monitor has with it: interstitial event was unscheduled error.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorInterstitialEventWasUnscheduledErrorKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Sent by a monitor of what is played in between, for this: interstitial event did finish.
extern const NSNotificationName _Nonnull AVPlayerInterstitialEventMonitorInterstitialEventDidFinishNotification API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What a notification of such a monitor has with it: interstitial event did finish event.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorInterstitialEventDidFinishEventKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What a notification of such a monitor has with it: interstitial event did finish playout time.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorInterstitialEventDidFinishPlayoutTimeKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What a notification of such a monitor has with it: interstitial event did finish did play entire event.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorInterstitialEventDidFinishDidPlayEntireEventKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Sent by a monitor of what is played in between, for this: schedule request completed.
extern const NSNotificationName _Nonnull AVPlayerInterstitialEventMonitorScheduleRequestCompletedNotification API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), watchos(26.4), visionos(26.4));
/// What a notification of such a monitor has with it: schedule request identifier.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorScheduleRequestIdentifierKey API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), watchos(26.4), visionos(26.4));
/// What a notification of such a monitor has with it: schedule request response.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorScheduleRequestResponseKey API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), watchos(26.4), visionos(26.4));
/// What a notification of such a monitor has with it: schedule request error.
extern NSString *const _Nonnull AVPlayerInterstitialEventMonitorScheduleRequestErrorKey API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), watchos(26.4), visionos(26.4));

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0))
@interface AVPlayerInterstitialEventController : AVPlayerInterstitialEventMonitor
+ (nonnull instancetype)interstitialEventControllerWithPrimaryPlayer:(nonnull AVPlayer *)primaryPlayer;
- (nonnull instancetype)initWithPrimaryPlayer:(nonnull AVPlayer *)primaryPlayer;
@property (copy, null_resettable) NSArray<AVPlayerInterstitialEvent *> *events;
- (void)cancelCurrentEventWithResumptionOffset:(CMTime)resumptionOffset;
- (void)skipCurrentEvent API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (copy, nullable) NSBundle *localizedStringsBundle API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (copy, nullable) NSString *localizedStringsTableName API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@end

/// Something is played in between.
extern const AVPlayerWaitingReason _Nonnull AVPlayerWaitingDuringInterstitialEventReason API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));

@interface AVPlayer(AVPlayerInterstitialSupport)
@end

@interface AVPlayerItem(AVPlayerInterstitialSupport)
@property (nonatomic) BOOL automaticallyHandlesInterstitialEvents API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
@property (readonly, nonatomic, nullable) AVPlayerItem *templatePlayerItem API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
@property (readonly, nonatomic, nullable) NSString *interstitialEventIdentifier API_AVAILABLE(ios(26.4), macos(26.4), tvos(26.4), watchos(26.4), visionos(26.4));
@end

#ifdef __cplusplus
}
#endif
