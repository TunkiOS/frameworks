#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

@class MPPlayableContentManager;
@class MPContentItem;
@class MPPlayableContentManagerContext;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(7.1, 14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol MPPlayableContentDelegate <NSObject>
@optional
- (void)playableContentManager:(nonnull MPPlayableContentManager *)contentManager initiatePlaybackOfContentItemAtIndexPath:(nonnull NSIndexPath *)indexPath completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(7.1, 14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, macos, watchos);
- (void)playableContentManager:(nonnull MPPlayableContentManager *)contentManager initializePlaybackQueueWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(9.0, 9.3)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, macos, watchos);
- (void)playableContentManager:(nonnull MPPlayableContentManager *)contentManager initializePlaybackQueueWithContentItems:(nullable NSArray *)contentItems completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(9.3, 12.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, macos, watchos);
- (void)playableContentManager:(nonnull MPPlayableContentManager *)contentManager didUpdateContext:(nonnull MPPlayableContentManagerContext *)context API_DEPRECATED("No longer supported.", ios(8.4, 14.0)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, macos, watchos);
@end

#ifdef __cplusplus
}
#endif
