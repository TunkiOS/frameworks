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

enum AVPlayerLooperStatus : NSInteger {
    AVPlayerLooperStatusUnknown = 0,
    AVPlayerLooperStatusReady = 1,
    AVPlayerLooperStatusFailed = 2,
    AVPlayerLooperStatusCancelled = 3
};
enum __attribute__((enum_extensibility(open))) AVPlayerLooperItemOrdering : NSInteger;
typedef enum AVPlayerLooperItemOrdering AVPlayerLooperItemOrdering;

enum __attribute__((swift_name("AVPlayerLooper.ItemOrdering"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos) AVPlayerLooperItemOrdering : NSInteger {
    AVPlayerLooperItemOrderingLoopingItemsPrecedeExistingItems = 0,
    AVPlayerLooperItemOrderingLoopingItemsFollowExistingItems = 1
};

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerLooper : NSObject {
@private
    AVPlayerLooperInternal *_looper;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)playerLooperWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange;
+ (nonnull instancetype)playerLooperWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop;
- (nonnull instancetype)initWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange;
- (nonnull instancetype)initWithPlayer:(nonnull AVQueuePlayer *)player templateItem:(nonnull AVPlayerItem *)itemToLoop timeRange:(CMTimeRange)loopRange existingItemsOrdering:(AVPlayerLooperItemOrdering)itemOrdering __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly) AVPlayerLooperStatus status;
@property (readonly, nullable) NSError *error;
- (void)disableLooping;
@property (readonly) NSInteger loopCount;
@property (readonly) NSArray<AVPlayerItem *> * _Nonnull loopingPlayerItems;
@end

#ifdef __cplusplus
}
#endif
