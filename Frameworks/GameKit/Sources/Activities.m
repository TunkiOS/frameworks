#import "Values.h"

@implementation GKGameActivityDefinition
- (void)loadAchievementDescriptionsWithCompletionHandler:(void (^)(NSArray<GKAchievementDescription *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)loadLeaderboardsWithCompletionHandler:(void (^)(NSArray<GKLeaderboard *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)loadImageWithCompletionHandler:(void (^)(GKPicture *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
+ (void)loadGameActivityDefinitionsWithCompletionHandler:(void (^)(NSArray<GKGameActivityDefinition *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
+ (void)loadGameActivityDefinitionsWithIDs:(NSArray<NSString *> *)activityDefinitionIDs completionHandler:(void (^)(NSArray<GKGameActivityDefinition *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
@end

/// What a leaderboard's scores are kept under.
static NSString *Name(GKLeaderboard *leaderboard) { return leaderboard.baseLeaderboardID ?: leaderboard.identifier ?: @""; }

@implementation GKGameActivity {
    NSObject *_progress;
}

- (instancetype)initWithDefinition:(GKGameActivityDefinition *)activityDefinition {
    if ((self = [super init])) {
        _identifier = NSUUID.UUID.UUIDString;
        _activityDefinition = activityDefinition;
        _properties = [activityDefinition.defaultProperties copy] ?: @{};
        _partyCode = activityDefinition.supportsPartyCode ? GKNewPartyCode() : nil;
        _creationDate = [NSDate date];
        _progress = GKNewProgress();
    }
    return self;
}
+ (GKGameActivity *)startWithDefinition:(GKGameActivityDefinition *)activityDefinition error:(NSError **)error {
    GKGameActivity *activity = [[self alloc] initWithDefinition:activityDefinition];
    [activity start];
    return activity;
}
+ (GKGameActivity *)startWithDefinition:(GKGameActivityDefinition *)activityDefinition partyCode:(NSString *)partyCode error:(NSError **)error {
    NSString *code = partyCode.uppercaseString;
    if (!code || !GKIsPartyCode(code)) {
        if (error) *error = GKFailure(GKErrorInvalidParameter);
        return nil;
    }
    GKGameActivity *activity = [[self alloc] initWithDefinition:activityDefinition];
    activity->_partyCode = code;
    [activity start];
    return activity;
}

+ (NSArray<NSString *> *)validPartyCodeAlphabet { return GKPartyCodeCharacters(); }
+ (BOOL)isValidPartyCode:(NSString *)partyCode { return partyCode && GKIsPartyCode(partyCode); }

- (GKGameActivityState)state { return GKProgressState(_progress); }
- (NSDate *)startDate { return GKProgressDate(_progress, 0); }
- (NSDate *)lastResumeDate { return GKProgressDate(_progress, 1); }
- (NSDate *)endDate { return GKProgressDate(_progress, 2); }
- (NSTimeInterval)duration { return GKProgressDuration(_progress); }
- (void)start { GKStartProgress(_progress); }
- (void)pause { GKPauseProgress(_progress); }
- (void)resume { GKResumeProgress(_progress); }
- (void)end {
    if (!GKEndProgress(_progress)) return;
    [GKAchievement reportAchievements:self.achievements.allObjects withCompletionHandler:nil];
    for (GKLeaderboardScore *score in self.leaderboardScores)
        [GKLeaderboard submitScore:score.value context:score.context player:score.player leaderboardIDs:@[score.leaderboardID]
                 completionHandler:^(NSError *error) {}];
}

- (void)setScoreOnLeaderboard:(GKLeaderboard *)leaderboard toScore:(NSInteger)score context:(NSUInteger)context {
    GKSetProgressScore(_progress, Name(leaderboard), score, context);
}
- (void)setScoreOnLeaderboard:(GKLeaderboard *)leaderboard toScore:(NSInteger)score {
    [self setScoreOnLeaderboard:leaderboard toScore:score context:0];
}
- (GKLeaderboardScore *)scoreNamed:(NSString *)name {
    NSInteger value;
    NSUInteger context;
    if (!GKGetProgressScore(_progress, name, &value, &context)) return nil;
    return [[GKLeaderboardScore alloc] initWithValue:value context:context leaderboard:name];
}
- (GKLeaderboardScore *)getScoreOnLeaderboard:(GKLeaderboard *)leaderboard { return [self scoreNamed:Name(leaderboard)]; }
- (void)removeScoresFromLeaderboards:(NSArray<GKLeaderboard *> *)leaderboards {
    for (GKLeaderboard *leaderboard in leaderboards) GKRemoveProgressScore(_progress, Name(leaderboard));
}
- (NSSet<GKLeaderboardScore *> *)leaderboardScores {
    NSMutableSet *scores = [NSMutableSet set];
    for (NSString *name in GKProgressLeaderboards(_progress)) {
        GKLeaderboardScore *score = [self scoreNamed:name];
        if (score) [scores addObject:score];
    }
    return scores;
}

- (void)setProgressOnAchievement:(GKAchievement *)achievement toPercentComplete:(double)percentComplete {
    GKSetProgressPercent(_progress, achievement.identifier ?: @"", percentComplete);
}
- (void)setAchievementCompleted:(GKAchievement *)achievement { [self setProgressOnAchievement:achievement toPercentComplete:100]; }
- (double)getProgressOnAchievement:(GKAchievement *)achievement {
    return GKProgressPercents(_progress)[achievement.identifier ?: @""].doubleValue;
}
- (void)removeAchievements:(NSArray<GKAchievement *> *)achievements {
    for (GKAchievement *achievement in achievements) GKRemoveProgressPercent(_progress, achievement.identifier ?: @"");
}
- (NSSet<GKAchievement *> *)achievements {
    NSMutableSet *achievements = [NSMutableSet set];
    [GKProgressPercents(_progress) enumerateKeysAndObjectsUsingBlock:^(NSString *name, NSNumber *percent, BOOL *stop) {
        GKAchievement *achievement = [[GKAchievement alloc] initWithIdentifier:name];
        achievement.percentComplete = percent.doubleValue;
        [achievements addObject:achievement];
    }];
    return achievements;
}

- (GKMatchRequest *)makeMatchRequest {
    GKGameActivityDefinition *definition = self.activityDefinition;
    if (!definition.maxPlayers) return nil;
    GKMatchRequest *request = [GKMatchRequest new];
    request.maxPlayers = definition.maxPlayers.unsignedIntegerValue;
    if (definition.minPlayers) request.minPlayers = definition.minPlayers.unsignedIntegerValue;
    return request;
}
- (void)findMatchWithCompletionHandler:(void (^)(GKMatch *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)findPlayersForHostedMatchWithCompletionHandler:(void (^)(NSArray<GKPlayer *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
+ (void)checkPendingGameActivityExistenceWithCompletionHandler:(void (^)(BOOL))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(NO); });
}
@end
