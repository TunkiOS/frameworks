#pragma once
#include <os/availability.h>
#import <Foundation/NSObjCRuntime.h>
#import <objc/NSObject.h>

@class NSArray<__covariant ObjectType>;
@class GKPlayer;
@class GKSavedGame;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(8.0), macos(10.10)) API_UNAVAILABLE(tvos, watchos)
@protocol GKSavedGameListener <NSObject>
@optional
- (void)player:(nonnull GKPlayer *)player didModifySavedGame:(nonnull GKSavedGame *)savedGame;
- (void)player:(nonnull GKPlayer *)player hasConflictingSavedGames:(nonnull NSArray<GKSavedGame *> *)savedGames;
@end

#ifdef __cplusplus
}
#endif
