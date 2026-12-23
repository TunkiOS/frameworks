#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKGameActivityState.h>

@class GKAchievement;
@class GKGameActivityDefinition;
@class GKLeaderboard;
@class GKLeaderboardScore;
@class GKMatch;
@class GKMatchRequest;
@class GKPlayer;
@class GKTurnBasedMatch;

#ifdef __cplusplus
extern "C" {
#endif

/// Something the player does in the game, such as a level.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface GKGameActivity : NSObject
/// What tells it from others.
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
/// Which kind it is.
@property (readonly, nonatomic, strong) GKGameActivityDefinition * _Nonnull activityDefinition;
/// What the game wants to know of it.
@property (readwrite, copy, nonatomic) NSDictionary<NSString *,NSString *> * _Nonnull properties;
/// Whether it is going on.
@property (readonly, assign, nonatomic) GKGameActivityState state;
/// The code by which others can join.
@property (readonly, copy, nonatomic, nullable) NSString *partyCode;
/// The link by which others can join.
@property (readonly, nonatomic, strong, nullable) NSURL *partyURL;
/// When it was made.
@property (readonly, nonatomic, strong) NSDate * _Nonnull creationDate;
/// When it was started.
@property (readonly, nonatomic, strong, nullable) NSDate *startDate;
/// When it was last gone on with.
@property (readonly, nonatomic, strong, nullable) NSDate *lastResumeDate;
/// When it was ended.
@property (readonly, nonatomic, strong, nullable) NSDate *endDate;
/// How many seconds it went on, without pauses.
@property (readonly, assign, nonatomic) NSTimeInterval duration;
/// What was reached in it.
@property (readonly, copy, nonatomic) NSSet<GKAchievement *> * _Nonnull achievements;
/// The scores in it.
@property (readonly, copy, nonatomic) NSSet<GKLeaderboardScore *> * _Nonnull leaderboardScores;
/// What codes can be made of.
@property (readonly, copy, class) NSArray<NSString *> * _Nonnull validPartyCodeAlphabet;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Starts one that has a code already.
+ (GKGameActivity * _Nullable)startWithDefinition:(nonnull GKGameActivityDefinition *)activityDefinition partyCode:(nonnull NSString *)partyCode error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("start(definition:partyCode:)")));
/// Starts one, with a new code if it can have one.
+ (GKGameActivity * _Nullable)startWithDefinition:(nonnull GKGameActivityDefinition *)activityDefinition error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("start(definition:)")));
/// Whether a code can be used.
+ (BOOL)isValidPartyCode:(nonnull NSString *)partyCode;
/// Makes one that hasn't started.
- (nonnull instancetype)initWithDefinition:(nonnull GKGameActivityDefinition *)activityDefinition;
/// Starts it.
- (void)start;
/// Stops it for now.
- (void)pause;
/// Goes on with it.
- (void)resume;
/// Ends it, and sends its scores and achievements.
- (void)end;
/// Sets a score, with a number for the game.
- (void)setScoreOnLeaderboard:(nonnull GKLeaderboard *)leaderboard toScore:(NSInteger)score context:(NSUInteger)context __attribute__((swift_name("setScore(on:to:context:)")));
/// Sets a score.
- (void)setScoreOnLeaderboard:(nonnull GKLeaderboard *)leaderboard toScore:(NSInteger)score __attribute__((swift_name("setScore(on:to:)")));
/// The score for a leaderboard, or nil.
- (GKLeaderboardScore * _Nullable)getScoreOnLeaderboard:(nonnull GKLeaderboard *)leaderboard __attribute__((swift_name("score(on:)")));
/// Takes back the scores for some leaderboards.
- (void)removeScoresFromLeaderboards:(nonnull NSArray<GKLeaderboard *> *)leaderboards __attribute__((swift_name("removeScores(from:)")));
/// Sets how far the player is with something, from 0 to 100.
- (void)setProgressOnAchievement:(nonnull GKAchievement *)achievement toPercentComplete:(double)percentComplete __attribute__((swift_name("setProgress(on:to:)")));
/// Says that the player has reached something.
- (void)setAchievementCompleted:(nonnull GKAchievement *)achievement __attribute__((swift_name("setAchievementCompleted(_:)")));
/// How far the player is with something, from 0 to 100.
- (double)getProgressOnAchievement:(nonnull GKAchievement *)achievement __attribute__((swift_name("progress(on:)")));
/// Takes back how far the player is with some things.
- (void)removeAchievements:(nonnull NSArray<GKAchievement *> *)achievements __attribute__((swift_name("removeAchievements(_:)")));
@end

/// Activities with others.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface GKGameActivity(Multiplayer)
/// A request for a match with those who have the code, or nil.
- (GKMatchRequest * _Nullable)makeMatchRequest;
/// Finds those who have the code, and makes a match.
- (void)findMatchWithCompletionHandler:(nonnull void (^)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("findMatch(completionHandler:)")));
/// Finds those who have the code, for a match on the game's own server.
- (void)findPlayersForHostedMatchWithCompletionHandler:(nonnull void (^)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("findPlayersForHostedMatch(completionHandler:)")));
@end

/// What is going on.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface GKGameActivity(State)
/// Finds whether an activity is waiting to be started.
+ (void)checkPendingGameActivityExistenceWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler __attribute__((swift_async_name("getter:hasPendingGameActivities()")));
@end

#ifdef __cplusplus
}
#endif
