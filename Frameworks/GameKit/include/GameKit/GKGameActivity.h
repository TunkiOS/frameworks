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

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface GKGameActivity : NSObject
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@property (readonly, nonatomic, strong) GKGameActivityDefinition * _Nonnull activityDefinition;
@property (readwrite, copy, nonatomic) NSDictionary<NSString *,NSString *> * _Nonnull properties;
@property (readonly, assign, nonatomic) GKGameActivityState state;
@property (readonly, copy, nonatomic, nullable) NSString *partyCode;
@property (readonly, nonatomic, strong, nullable) NSURL *partyURL;
@property (readonly, nonatomic, strong) NSDate * _Nonnull creationDate;
@property (readonly, nonatomic, strong, nullable) NSDate *startDate;
@property (readonly, nonatomic, strong, nullable) NSDate *lastResumeDate;
@property (readonly, nonatomic, strong, nullable) NSDate *endDate;
@property (readonly, assign, nonatomic) NSTimeInterval duration;
@property (readonly, copy, nonatomic) NSSet<GKAchievement *> * _Nonnull achievements;
@property (readonly, copy, nonatomic) NSSet<GKLeaderboardScore *> * _Nonnull leaderboardScores;
@property (readonly, copy, class) NSArray<NSString *> * _Nonnull validPartyCodeAlphabet;
- (nonnull instancetype)init __attribute__((unavailable));
+ (GKGameActivity * _Nullable)startWithDefinition:(nonnull GKGameActivityDefinition *)activityDefinition partyCode:(nonnull NSString *)partyCode error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("start(definition:partyCode:)")));
+ (GKGameActivity * _Nullable)startWithDefinition:(nonnull GKGameActivityDefinition *)activityDefinition error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("start(definition:)")));
+ (BOOL)isValidPartyCode:(nonnull NSString *)partyCode;
- (nonnull instancetype)initWithDefinition:(nonnull GKGameActivityDefinition *)activityDefinition;
- (void)start;
- (void)pause;
- (void)resume;
- (void)end;
- (void)setScoreOnLeaderboard:(nonnull GKLeaderboard *)leaderboard toScore:(NSInteger)score context:(NSUInteger)context __attribute__((swift_name("setScore(on:to:context:)")));
- (void)setScoreOnLeaderboard:(nonnull GKLeaderboard *)leaderboard toScore:(NSInteger)score __attribute__((swift_name("setScore(on:to:)")));
- (GKLeaderboardScore * _Nullable)getScoreOnLeaderboard:(nonnull GKLeaderboard *)leaderboard __attribute__((swift_name("score(on:)")));
- (void)removeScoresFromLeaderboards:(nonnull NSArray<GKLeaderboard *> *)leaderboards __attribute__((swift_name("removeScores(from:)")));
- (void)setProgressOnAchievement:(nonnull GKAchievement *)achievement toPercentComplete:(double)percentComplete __attribute__((swift_name("setProgress(on:to:)")));
- (void)setAchievementCompleted:(nonnull GKAchievement *)achievement __attribute__((swift_name("setAchievementCompleted(_:)")));
- (double)getProgressOnAchievement:(nonnull GKAchievement *)achievement __attribute__((swift_name("progress(on:)")));
- (void)removeAchievements:(nonnull NSArray<GKAchievement *> *)achievements __attribute__((swift_name("removeAchievements(_:)")));
@end

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface GKGameActivity(Multiplayer)
- (GKMatchRequest * _Nullable)makeMatchRequest;
- (void)findMatchWithCompletionHandler:(nonnull void (^)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("findMatch(completionHandler:)")));
- (void)findPlayersForHostedMatchWithCompletionHandler:(nonnull void (^)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("findPlayersForHostedMatch(completionHandler:)")));
@end

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface GKGameActivity(State)
+ (void)checkPendingGameActivityExistenceWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler __attribute__((swift_async_name("getter:hasPendingGameActivities()")));
@end

#ifdef __cplusplus
}
#endif
