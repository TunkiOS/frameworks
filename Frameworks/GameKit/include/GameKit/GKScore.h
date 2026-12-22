#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKLeaderboard.h>

@class GKPlayer;

#ifdef __cplusplus
extern "C" {
#endif

/// A score, the older way.
API_DEPRECATED("No longer supported.", ios(4.1, 14.0), tvos(9.0, 14.0), macos(10.8, 11.0), visionos(1.0, 1.0), watchos(3.0, 7.0))
@interface GKScore : NSObject <NSCoding, NSSecureCoding>
/// Makes one for the player on this device.
- (nonnull instancetype)initWithLeaderboardIdentifier:(nonnull NSString *)identifier;
/// Makes one for a player.
- (nonnull instancetype)initWithLeaderboardIdentifier:(nonnull NSString *)identifier player:(nonnull GKPlayer *)player API_DEPRECATED("No longer supported.", ios(8.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0), visionos(1.0, 1.0), watchos(3.0, 7.0));
/// The score.
@property (assign, atomic) int64_t value;
/// The score as text.
@property (readonly, copy, atomic, nullable) NSString *formattedValue;
/// The leaderboard.
@property (copy, atomic) NSString * _Nonnull leaderboardIdentifier API_DEPRECATED("No longer supported.", ios(7.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0), visionos(1.0, 1.0));
/// A number for the game.
@property (assign, atomic) uint64_t context API_DEPRECATED("No longer supported.", ios(5.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0), visionos(1.0, 1.0));
/// When it was reached.
@property (readonly, retain, atomic) NSDate * _Nonnull date;
/// The player.
@property (readonly, retain, atomic, nullable) GKPlayer *player API_DEPRECATED("No longer supported.", ios(8.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0), visionos(1.0, 1.0));
/// Its place, from 1.
@property (readonly, assign, atomic) NSInteger rank;
/// Whether to show this leaderboard first from now on.
@property (assign, nonatomic) BOOL shouldSetDefaultLeaderboard API_DEPRECATED("No longer supported.", ios(5.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0), visionos(1.0, 1.0));
/// Sends scores.
+ (void)reportScores:(nonnull NSArray<GKScore *> *)scores withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), visionos(1.0, 1.0), watchos(3.0, 7.0));
@end

/// Even older ways.
@interface GKScore(Deprecated)
/// Sends the score.
- (void)reportScoreWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
/// Makes one for a leaderboard by its oldest name.
- (nonnull instancetype)initWithCategory:(nullable NSString *)category API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
/// The leaderboard by its oldest name.
@property (copy, atomic, nullable) NSString *category API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@end

/// Ways that are gone.
API_UNAVAILABLE(tvos)
@interface GKScore(Obsoleted)
/// Makes one for a player by their identifier.
- (nullable instancetype)initWithLeaderboardIdentifier:(nonnull NSString *)identifier forPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(7.0, 8.0), macos(10.9, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
/// What tells a player from others, the older way.
@property (readonly, retain, atomic, nullable) NSString *playerID API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
