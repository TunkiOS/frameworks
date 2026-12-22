#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>

@class GKGameActivity;
@class GKPlayer;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@protocol GKGameActivityListener
@optional
- (void)player:(nonnull GKPlayer *)player wantsToPlayGameActivity:(nonnull GKGameActivity *)activity completionHandler:(nonnull void (^)(BOOL))completionHandler;
@end

#ifdef __cplusplus
}
#endif
