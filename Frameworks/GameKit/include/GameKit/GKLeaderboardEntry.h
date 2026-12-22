#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class GKPlayer;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// A score on a leaderboard.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0)) __attribute__((swift_name("GKLeaderboard.Entry")))
@interface GKLeaderboardEntry : NSObject
/// The player.
@property (readonly, nonatomic, strong) GKPlayer * _Nonnull player;
/// Its place, from 1.
@property (readonly, nonatomic) NSInteger rank;
/// The score.
@property (readonly, nonatomic) NSInteger score;
/// The score as text.
@property (readonly, nonatomic, strong) NSString * _Nonnull formattedScore;
/// A number for the game.
@property (readonly, assign, nonatomic) NSUInteger context;
/// When it was reached.
@property (readonly, nonatomic, strong) NSDate * _Nonnull date;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#endif

#ifdef __cplusplus
}
#endif
