#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVPlayer.h>
#import <AVFoundation/AVPlayerItem.h>
#import <AVFoundation/AVPlayerInterstitialEventController.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVPlayerItemSegmentType : NSInteger;
typedef enum AVPlayerItemSegmentType AVPlayerItemSegmentType;

enum __attribute__((swift_name("AVPlayerItemSegment.SegmentType"))) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0)) AVPlayerItemSegmentType : NSInteger {
    AVPlayerItemSegmentTypePrimary = 0,
    AVPlayerItemSegmentTypeInterstitial = 1
};

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0))
@interface AVPlayerItemSegment : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) AVPlayerItemSegmentType segmentType;
@property (readonly, nonatomic) CMTimeMapping timeMapping;
@property (readonly, nonnull) NSArray<NSValue *> *loadedTimeRanges __attribute__((swift_private));
/// When it begins to hold, or nil.
@property (readonly, nonatomic, nullable) NSDate *startDate;
@property (readonly, nonatomic, nullable) AVPlayerInterstitialEvent *interstitialEvent;
@end

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0))
@interface AVPlayerItemIntegratedTimelineSnapshot : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) CMTime duration;
@property (readonly, nullable) AVPlayerItemSegment *currentSegment;
@property (readonly) NSArray<AVPlayerItemSegment *> * _Nonnull segments;
@property (readonly) CMTime currentTime;
@property (readonly, nullable) NSDate *currentDate;
- (void)mapTime:(CMTime)time toSegment:(AVPlayerItemSegment * _Nonnull * _Nullable)timeSegmentOut atSegmentOffset:(nonnull CMTime *)segmentOffsetOut __attribute__((swift_private));
@end

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0))
@interface AVPlayerItemIntegratedTimeline : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly) AVPlayerItemIntegratedTimelineSnapshot * _Nonnull currentSnapshot;
@property (readonly) CMTime currentTime;
@property (readonly, nullable) NSDate *currentDate;
@end

API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0))
@interface AVPlayerItemIntegratedTimeline(AVPlayerItemIntegratedTimelineControl)
/// Goes to a time or one that is near enough, and calls back. Here it is always the time itself.
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)toleranceBefore toleranceAfter:(CMTime)toleranceAfter completionHandler:(void (^ _Nullable)(BOOL))completionHandler;
/// Goes to a date, and calls back. Files have none, so the answer is NO here.
- (void)seekToDate:(nonnull NSDate *)date completionHandler:(void (^ _Nullable)(BOOL))completionHandler;
@end

@protocol AVPlayerItemIntegratedTimelineObserver <NSObject>
@end

API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0))
@interface AVPlayerItemIntegratedTimeline(AVPlayerItemIntegratedTimelineObserver)
/// Calls a block at every interval while the time goes on, and when it jumps. The result has to be kept and given to
/// removeTimeObserver:.
- (nonnull id<AVPlayerItemIntegratedTimelineObserver>)addPeriodicTimeObserverForInterval:(CMTime)interval queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(CMTime))block __attribute__((swift_private));
- (nonnull id<AVPlayerItemIntegratedTimelineObserver>)addBoundaryTimeObserverForSegment:(nonnull AVPlayerItemSegment *)segment offsetsIntoSegment:(nonnull NSArray *)offsetsIntoSegment queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(BOOL))block __attribute__((swift_private));
/// Ends what one of the methods for observers began.
- (void)removeTimeObserver:(nonnull id<AVPlayerItemIntegratedTimelineObserver>)observer __attribute__((swift_private));
@end

/// Sent when a snapshot of the times isn't right any more.
extern const NSNotificationName _Nonnull AVPlayerIntegratedTimelineSnapshotsOutOfSyncNotification API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// Why, in that notification.
extern NSString *const _Nonnull AVPlayerIntegratedTimelineSnapshotsOutOfSyncReasonKey API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// Why such a snapshot isn't right any more.
typedef NSString *AVPlayerIntegratedTimelineSnapshotsOutOfSyncReason __attribute__((swift_wrapper(enum)));
/// Not right for this reason: segments changed.
extern const AVPlayerIntegratedTimelineSnapshotsOutOfSyncReason _Nonnull AVPlayerIntegratedTimelineSnapshotsOutOfSyncReasonSegmentsChanged API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// Not right for this reason: current segment changed.
extern const AVPlayerIntegratedTimelineSnapshotsOutOfSyncReason _Nonnull AVPlayerIntegratedTimelineSnapshotsOutOfSyncReasonCurrentSegmentChanged API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// Not right for this reason: loaded time ranges changed.
extern const AVPlayerIntegratedTimelineSnapshotsOutOfSyncReason _Nonnull AVPlayerIntegratedTimelineSnapshotsOutOfSyncReasonLoadedTimeRangesChanged API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));

/// Its time with everything that is played in between.
@interface AVPlayerItem(AVPlayerItemIntegratedTimelineSupport)
/// That time. Nil here.
@property (readonly) AVPlayerItemIntegratedTimeline * _Nonnull integratedTimeline API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0));
@end

#ifdef __cplusplus
}
#endif
