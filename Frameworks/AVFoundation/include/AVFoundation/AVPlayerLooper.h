#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVPlayer.h>
#import <AVFoundation/AVPlayerItem.h>

@class AVPlayerLooperInternal;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVPlayerLooperStatus : NSInteger;
typedef enum AVPlayerLooperStatus AVPlayerLooperStatus;

/// Whether a looper can repeat.
enum AVPlayerLooperStatus : NSInteger {
    /// That isn't known yet.
    AVPlayerLooperStatusUnknown = 0,
    /// It can.
    AVPlayerLooperStatusReady = 1,
    /// It can't, and the error says why.
    AVPlayerLooperStatusFailed = 2,
    /// It was told to stop.
    AVPlayerLooperStatusCancelled = 3
};
enum __attribute__((enum_extensibility(open))) AVPlayerLooperItemOrdering : NSInteger;
typedef enum AVPlayerLooperItemOrdering AVPlayerLooperItemOrdering;

/// Where repeated items go in a queue.
enum __attribute__((swift_name("AVPlayerLooper.ItemOrdering"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos) AVPlayerLooperItemOrdering : NSInteger {
    /// Before the others.
    AVPlayerLooperItemOrderingLoopingItemsPrecedeExistingItems = 0,
    /// After the others.
    AVPlayerLooperItemOrderingLoopingItemsFollowExistingItems = 1
};

/// Plays a part of an item again and again.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerLooper : NSObject {
@private
    AVPlayerLooperInternal *_looper;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// One for a queue player, an item and the part to repeat.
+ (nonnull instancetype)playerLooperWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange;
/// One for a queue player and the whole of an item.
+ (nonnull instancetype)playerLooperWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop;
/// Makes one for a queue player, an item and the part to repeat.
- (nonnull instancetype)initWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange;
/// Makes one that comes before or after what the player already has.
- (nonnull instancetype)initWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange existingItemsOrdering:(AVPlayerLooperItemOrdering)itemOrdering __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How far it is.
@property (readonly) AVPlayerLooperStatus status;
/// Why it failed. Nil unless the status says that it did.
@property (readonly, nullable) NSError *error;
/// Repeats no more. What is playing goes on to its end.
- (void)disableLooping;
/// How many times it was repeated. Can be observed.
@property (readonly) NSInteger loopCount;
/// The copies of the item that take turns.
@property (readonly) NSArray<AVPlayerItem *> * _Nonnull loopingPlayerItems;
@end

#ifdef __cplusplus
}
#endif
