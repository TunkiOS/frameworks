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

enum API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0), watchos(3.0, 26.0)) GKChallengeState : NSInteger {
    GKChallengeStateInvalid = 0,
    GKChallengeStatePending = 1,
    GKChallengeStateCompleted = 2,
    GKChallengeStateDeclined = 3
};

API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos)
@interface GKChallenge : NSObject <NSCoding, NSSecureCoding>
+ (void)loadReceivedChallengesWithCompletionHandler:(void (^ _Nullable)(NSArray<GKChallenge *> * _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)decline;
@property (readonly, copy, nonatomic, nullable) GKPlayer *issuingPlayer API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy, nonatomic, nullable) GKPlayer *receivingPlayer API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, assign, nonatomic) GKChallengeState state;
@property (readonly, retain, nonatomic) NSDate * _Nonnull issueDate;
@property (readonly, retain, nonatomic, nullable) NSDate *completionDate;
@property (readonly, copy, nonatomic, nullable) NSString *message;
@end

API_UNAVAILABLE(watchos)
@interface GKChallenge(Obsoleted)
@property (readonly, copy, nonatomic, nullable) NSString *issuingPlayerID API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, copy, nonatomic, nullable) NSString *receivingPlayerID API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos)
@interface GKScoreChallenge : GKChallenge
@property (readonly, retain, nonatomic, nullable) GKScore *score API_DEPRECATED("No longer supported.", ios(6.0, 17.4), macos(10.8, 14.4), tvos(9.0, 17.4), visionos(1.0, 1.1)) API_UNAVAILABLE(watchos);
@property (readonly, retain, nonatomic, nullable) GKLeaderboardEntry *leaderboardEntry API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4)) API_UNAVAILABLE(watchos);
@end

API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos)
@interface GKAchievementChallenge : GKChallenge
@property (readonly, retain, nonatomic, nullable) GKAchievement *achievement;
@end

API_UNAVAILABLE(watchos)
@interface GKScore(GKChallenge)
+ (void)reportScores:(nonnull NSArray<GKScore *> *)scores withEligibleChallenges:(nonnull NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 14.0), macos(10.10, 11.0)) API_UNAVAILABLE(watchos);
+ (void)reportLeaderboardScores:(nonnull NSArray<GKLeaderboardScore *> *)scores withEligibleChallenges:(nonnull NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(14.0, 26.0), macos(11.0, 26.0), tvos(14.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos);
@end

@interface GKAchievement(GKChallenge)
- (void)selectChallengeablePlayers:(nonnull NSArray<GKPlayer *> *)players withCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(8.0, 26.0), macos(10.10, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos);
+ (void)reportAchievements:(nonnull NSArray<GKAchievement *> *)achievements withEligibleChallenges:(nonnull NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(7.0, 26.0), macos(10.10, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos);
@end

@interface GKScore(GKChallengeObsoleted)
- (void)issueChallengeToPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

@interface GKAchievement(GKChallengeObsoleted)
- (void)issueChallengeToPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
- (void)selectChallengeablePlayerIDs:(nullable NSArray<NSString *> *)playerIDs withCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

#if TARGET_OS_OSX
@class NSViewController;
typedef void (^GKChallengeComposeCompletionBlock)(NSViewController * _Nonnull __strong, BOOL, NSArray<NSString *> * _Nullable) API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
typedef void (^GKChallengeComposeHandler)(NSViewController * _Nonnull __strong, BOOL, NSArray<GKPlayer *> * _Nullable) API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#else
@class UIViewController;
typedef void (^GKChallengeComposeCompletionBlock)(UIViewController * _Nonnull __strong, BOOL, NSArray<NSString *> * _Nullable) API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
typedef void (^GKChallengeComposeHandler)(UIViewController * _Nonnull __strong, BOOL, NSArray<GKPlayer *> * _Nullable) API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#endif

@interface GKScore(GKChallengeUI)
#if TARGET_OS_OSX
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completion:(nullable GKChallengeComposeHandler)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#else
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completion:(nullable GKChallengeComposeHandler)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#endif
@end

@interface GKLeaderboardEntry(GKChallengeUI)
#if TARGET_OS_OSX
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_DEPRECATED("No longer supported.", macos(11.0, 14.0)) API_UNAVAILABLE(watchos);
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completion:(nullable GKChallengeComposeHandler)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#else
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_DEPRECATED("No longer supported.", macos(11.0, 14.0)) API_UNAVAILABLE(watchos);
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completion:(nullable GKChallengeComposeHandler)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#endif
@end

@interface GKAchievement(GKChallengeUI)
#if TARGET_OS_OSX
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nonnull NSArray<GKPlayer *> *)players completionHandler:(GKChallengeComposeCompletionBlock _Nullable)completionHandler API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nonnull NSArray<GKPlayer *> *)players completion:(GKChallengeComposeHandler _Nullable)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#else
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nonnull NSArray<GKPlayer *> *)players completionHandler:(GKChallengeComposeCompletionBlock _Nullable)completionHandler API_DEPRECATED("No longer supported.", macos(10.10, 14.0)) API_UNAVAILABLE(watchos);
- (nonnull UIViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nonnull NSArray<GKPlayer *> *)players completion:(GKChallengeComposeHandler _Nullable)completionHandler API_DEPRECATED("No longer supported.", macos(14.0, 26.0)) API_UNAVAILABLE(watchos);
#endif
@end

@interface GKScore(GKChallengeObsoletedUI)
#if TARGET_OS_OSX
- (nullable NSViewController *)challengeComposeControllerWithPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message completionHandler:(GKChallengeComposeCompletionBlock _Nullable)completionHandler API_UNAVAILABLE(macos, watchos);
#else
- (nullable UIViewController *)challengeComposeControllerWithPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message completionHandler:(GKChallengeComposeCompletionBlock _Nullable)completionHandler API_UNAVAILABLE(macos, watchos);
#endif
@end

@interface GKAchievement(GKChallengeObsoletedUI)
#if TARGET_OS_OSX
- (nullable NSViewController *)challengeComposeControllerWithPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_UNAVAILABLE(macos, watchos);
#else
- (nullable UIViewController *)challengeComposeControllerWithPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler API_UNAVAILABLE(macos, watchos);
#endif
@end

#ifdef __cplusplus
}
#endif
