#pragma once
#include <os/availability.h>

@class GKPlayer;

#ifdef __cplusplus
extern "C" {
#endif

/// A score to send when a match ends.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0))
@interface GKLeaderboardScore : NSObject
/// The player.
@property (nonatomic, strong) GKPlayer * _Nonnull player;
/// The score.
@property (assign, nonatomic) NSInteger value;
/// A number for the game.
@property (assign, nonatomic) NSUInteger context;
/// The leaderboard.
@property (nonatomic, strong) NSString * _Nonnull leaderboardID;
@end

#ifdef __cplusplus
}
#endif
