#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKScore.h>
#import <GameKit/GKLeaderboardEntry.h>
#import <GameKit/GKLeaderboardScore.h>
#import <GameKit/GKAchievement.h>

@class GKPlayer;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKChallengeState : NSInteger;
typedef enum GKChallengeState GKChallengeState;

/// What became of a challenge.
enum API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0), watchos(3.0, 26.0)) GKChallengeState : NSInteger {
    /// It isn't valid.
    GKChallengeStateInvalid = 0,
    /// Nothing yet.
    GKChallengeStatePending = 1,
    /// It was won.
    GKChallengeStateCompleted = 2,
    /// The player doesn't want it.
    GKChallengeStateDeclined = 3
};

/// Someone wants the player to be better than them.
API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos)
@interface GKChallenge : NSObject <NSCoding, NSSecureCoding>
/// Fetches the player's challenges.
+ (void)loadReceivedChallengesWithCompletionHandler:(void (^ _Nullable)(NSArray<GKChallenge *> * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Says no to it.
- (void)decline;
/// Who challenges.
@property (readonly, copy, nonatomic, nullable) GKPlayer *issuingPlayer API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Who is challenged.
@property (readonly, copy, nonatomic, nullable) GKPlayer *receivingPlayer API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What became of it.
@property (readonly, assign, nonatomic) GKChallengeState state;
/// When it was sent.
@property (readonly, retain, nonatomic) NSDate * _Nonnull issueDate;
/// When it was won, or nil.
@property (readonly, retain, nonatomic, nullable) NSDate *completionDate;
/// What they say.
@property (readonly, copy, nonatomic, nullable) NSString *message;
@end

/// Ways that are gone.
API_UNAVAILABLE(watchos)
@interface GKChallenge(Obsoleted)
/// Who challenges, by their identifier.
@property (readonly, copy, nonatomic, nullable) NSString *issuingPlayerID API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
/// Who is challenged, by their identifier.
@property (readonly, copy, nonatomic, nullable) NSString *receivingPlayerID API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

/// To have a better score.
API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos)
@interface GKScoreChallenge : GKChallenge
/// The score to beat, the older way.
@property (readonly, retain, nonatomic, nullable) GKScore *score API_DEPRECATED("No longer supported.", ios(6.0, 17.4), macos(10.8, 14.4), tvos(9.0, 17.4), visionos(1.0, 1.1)) API_UNAVAILABLE(watchos);
/// The score to beat.
@property (readonly, retain, nonatomic, nullable) GKLeaderboardEntry *leaderboardEntry API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4)) API_UNAVAILABLE(watchos);
@end

/// To reach something.
API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos)
@interface GKAchievementChallenge : GKChallenge
/// What to reach.
@property (readonly, retain, nonatomic, nullable) GKAchievement *achievement;
@end

/// Scores that win challenges.
API_UNAVAILABLE(watchos)
@interface GKScore(GKChallenge)
/// Sends scores that can win only some challenges.
+ (void)reportScores:(nonnull NSArray<GKScore *> *)scores withEligibleChallenges:(nonnull NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 14.0), macos(10.10, 11.0)) API_UNAVAILABLE(watchos);
/// Sends scores of leaderboards that can win only some challenges.
+ (void)reportLeaderboardScores:(nonnull NSArray<GKLeaderboardScore *> *)scores withEligibleChallenges:(nonnull NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(14.0, 26.0), macos(11.0, 26.0), tvos(14.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos);
@end

/// Things to reach that win challenges.
@interface GKAchievement(GKChallenge)
/// Finds those of some players who haven't reached it.
- (void)selectChallengeablePlayers:(nonnull NSArray<GKPlayer *> *)players withCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(8.0, 26.0), macos(10.10, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos);
/// Sends how far players are, which can win only some challenges.
+ (void)reportAchievements:(nonnull NSArray<GKAchievement *> *)achievements withEligibleChallenges:(nonnull NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(7.0, 26.0), macos(10.10, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos);
@end

/// Ways that are gone.
@interface GKScore(GKChallengeObsoleted)
/// Challenges friends, the older way.
- (void)issueChallengeToPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

/// Ways that are gone.
@interface GKAchievement(GKChallengeObsoleted)
/// Challenges friends, the older way.
- (void)issueChallengeToPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
/// Finds those of some players who haven't reached it, by their identifiers.
- (void)selectChallengeablePlayerIDs:(nullable NSArray<NSString *> *)playerIDs withCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

#if TARGET_OS_OSX
@class NSViewController;
/// Is told whether a challenge was sent, and to whom by their identifiers.
typedef void (^GKChallengeComposeCompletionBlock)(NSViewController * _Nonnull __strong, BOOL, NSArray<NSString *> * _Nullable) API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
/// Is told whether a challenge was sent, and to whom.
typedef void (^GKChallengeComposeHandler)(NSViewController * _Nonnull __strong, BOOL, NSArray<GKPlayer *> * _Nullable) API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#else
@class UIViewController;
typedef void (^GKChallengeComposeCompletionBlock)(UIViewController * _Nonnull __strong, BOOL, NSArray<NSString *> * _Nullable) API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
typedef void (^GKChallengeComposeHandler)(UIViewController * _Nonnull __strong, BOOL, NSArray<GKPlayer *> * _Nullable) API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#endif

/// Challenges with a score.
@interface GKScore(GKChallengeUI)
#if TARGET_OS_OSX
/// A view to challenge friends with.
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
/// A view to challenge friends with, whose handler gets the players themselves.
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completion:(nullable GKChallengeComposeHandler)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#else
/// A view to challenge friends with.
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
/// A view to challenge friends with, whose handler gets the players themselves.
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completion:(nullable GKChallengeComposeHandler)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#endif
@end

/// Challenges with a score.
@interface GKLeaderboardEntry(GKChallengeUI)
#if TARGET_OS_OSX
/// A view to challenge friends with.
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_DEPRECATED("No longer supported.", macos(11.0, 14.0)) API_UNAVAILABLE(watchos);
/// A view to challenge friends with, whose handler gets the players themselves.
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completion:(nullable GKChallengeComposeHandler)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#else
/// A view to challenge friends with.
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_DEPRECATED("No longer supported.", macos(11.0, 14.0)) API_UNAVAILABLE(watchos);
/// A view to challenge friends with, whose handler gets the players themselves.
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completion:(nullable GKChallengeComposeHandler)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#endif
@end

/// Challenges to reach something.
@interface GKAchievement(GKChallengeUI)
#if TARGET_OS_OSX
/// A view to challenge friends with.
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nonnull NSArray<GKPlayer *> *)players completionHandler:(GKChallengeComposeCompletionBlock _Nullable)completionHandler API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
/// A view to challenge friends with, whose handler gets the players themselves.
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nonnull NSArray<GKPlayer *> *)players completion:(GKChallengeComposeHandler _Nullable)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#else
/// A view to challenge friends with.
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nonnull NSArray<GKPlayer *> *)players completionHandler:(GKChallengeComposeCompletionBlock _Nullable)completionHandler API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
/// A view to challenge friends with, whose handler gets the players themselves.
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nonnull NSArray<GKPlayer *> *)players completion:(GKChallengeComposeHandler _Nullable)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#endif
@end

/// Ways that are gone.
@interface GKScore(GKChallengeObsoletedUI)
#if TARGET_OS_OSX
/// A view to challenge friends with, the older way.
- (nullable NSViewController *)challengeComposeControllerWithPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message completionHandler:(GKChallengeComposeCompletionBlock _Nullable)completionHandler API_UNAVAILABLE(macos, watchos);
#else
/// A view to challenge friends with, the older way.
- (nullable UIViewController *)challengeComposeControllerWithPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message completionHandler:(GKChallengeComposeCompletionBlock _Nullable)completionHandler API_UNAVAILABLE(macos, watchos);
#endif
@end

/// Ways that are gone.
@interface GKAchievement(GKChallengeObsoletedUI)
#if TARGET_OS_OSX
/// A view to challenge friends with, the older way.
- (nullable NSViewController *)challengeComposeControllerWithPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_UNAVAILABLE(macos, watchos);
#else
/// A view to challenge friends with, the older way.
- (nullable UIViewController *)challengeComposeControllerWithPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_UNAVAILABLE(macos, watchos);
#endif
@end

#ifdef __cplusplus
}
#endif
