#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>
#import <MediaPlayer/MPMediaItem.h>
#import <MediaPlayer/MPMusicPlayerController.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What is going to be played.
API_AVAILABLE(ios(10.3), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerControllerQueue : NSObject
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// The songs.
@property (readonly, copy, nonatomic) NSArray<MPMediaItem *> * _Nonnull items;
@end

/// What is going to be played, to be changed.
API_AVAILABLE(ios(10.3), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerControllerMutableQueue : MPMusicPlayerControllerQueue
/// Adds songs after one, or at the start with nil.
- (void)insertQueueDescriptor:(nonnull MPMusicPlayerQueueDescriptor *)queueDescriptor afterItem:(nullable MPMediaItem *)afterItem;
/// Takes a song out.
- (void)removeItem:(nonnull MPMediaItem *)item;
@end

/// A player whose queue can be changed.
API_AVAILABLE(ios(10.3), tvos(14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(watchos, macos)
@interface MPMusicPlayerApplicationController : MPMusicPlayerController
/// Lets a block change the queue, and then calls another.
- (void)performQueueTransaction:(nonnull void (^)(MPMusicPlayerControllerMutableQueue * _Nonnull))queueTransaction completionHandler:(nonnull void (^)(MPMusicPlayerControllerQueue * _Nonnull __strong, NSError * _Nullable))completionHandler;
@end

/// Something else is going to be played.
__attribute__((visibility("default"))) extern NSString *const _Nonnull MPMusicPlayerControllerQueueDidChangeNotification API_AVAILABLE(ios(10.3), tvos(14.0)) API_UNAVAILABLE(watchos, macos);

#ifdef __cplusplus
}
#endif
