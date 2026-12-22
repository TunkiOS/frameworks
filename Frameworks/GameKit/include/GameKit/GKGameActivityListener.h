#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>

@class GKGameActivity;
@class GKPlayer;

#ifdef __cplusplus
extern "C" {
#endif

/// Is told of activities.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@protocol GKGameActivityListener
@optional
/// The player wants to start one. The handler is told whether the game does.
- (void)player:(nonnull GKPlayer *)player wantsToPlayGameActivity:(nonnull GKGameActivity *)activity completionHandler:(nonnull void (^)(BOOL))completionHandler;
@end

#ifdef __cplusplus
}
#endif
