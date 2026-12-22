#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPMediaItem.h>
#import <MediaPlayer/MPMusicPlayerController.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.3), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerControllerQueue : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSArray<MPMediaItem *> * _Nonnull items;
@end

API_AVAILABLE(ios(10.3), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerControllerMutableQueue : MPMusicPlayerControllerQueue
- (void)insertQueueDescriptor:(nonnull MPMusicPlayerQueueDescriptor *)queueDescriptor afterItem:(nullable MPMediaItem *)afterItem;
- (void)removeItem:(nonnull MPMediaItem *)item;
@end

API_AVAILABLE(ios(10.3), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerApplicationController : MPMusicPlayerController
- (void)performQueueTransaction:(nonnull void (^)(MPMusicPlayerControllerMutableQueue * _Nonnull))queueTransaction completionHandler:(nonnull void (^)(MPMusicPlayerControllerQueue * _Nonnull __strong, NSError * _Nullable))completionHandler;
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMusicPlayerControllerQueueDidChangeNotification API_AVAILABLE(ios(10.3), tvos(14.0)) API_UNAVAILABLE(watchos, macos);

#ifdef __cplusplus
}
#endif
