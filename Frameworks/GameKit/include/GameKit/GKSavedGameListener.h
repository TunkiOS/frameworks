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

/// Is told of saved games.
API_AVAILABLE(ios(8.0), macos(10.10)) API_UNAVAILABLE(tvos, watchos)
@protocol GKSavedGameListener <NSObject>
@optional
/// One was saved on another device.
- (void)player:(nonnull GKPlayer *)player didModifySavedGame:(nonnull GKSavedGame *)savedGame;
/// Several have the same name.
- (void)player:(nonnull GKPlayer *)player hasConflictingSavedGames:(nonnull NSArray<GKSavedGame *> *)savedGames;
@end

#ifdef __cplusplus
}
#endif
