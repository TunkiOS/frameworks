#import "Values.h"

/// The player of an archive, which is a guest or the local player.
static GKPlayer *DecodePlayer(NSCoder *coder) {
    NSString *guest = [coder decodeObjectOfClass:NSString.class forKey:@"guest"];
    return guest ? [GKPlayer anonymousGuestPlayerWithIdentifier:guest] : nil;
}

@implementation GKAchievement {
    GKPlayer *_player;
}
@synthesize player = _player;

- (instancetype)init {
    NSString *none = nil;
    return [self initWithIdentifier:none];
}
- (instancetype)initWithIdentifier:(NSString *)identifier {
    if ((self = [super init])) {
        _identifier = [identifier copy];
        // QUIRK: a new achievement has the current date and shows its banner, though the documentation says that it doesn't.
        // Observed by making one, on macOS 27.0. Pinned by testAchievements() in Tests/main.swift.
        _lastReportedDate = [NSDate date];
        _showsCompletionBanner = YES;
    }
    return self;
}
- (instancetype)initWithIdentifier:(NSString *)identifier player:(GKPlayer *)player {
    if ((self = [self initWithIdentifier:identifier])) _player = player;
    return self;
}
- (instancetype)initWithIdentifier:(NSString *)identifier forPlayer:(NSString *)playerID { return [self initWithIdentifier:identifier]; }

- (GKPlayer *)player { return _player ?: GKLocalPlayer.local; }
- (NSString *)playerID { return GKPlayerIDNoLongerAvailable; }
- (BOOL)isCompleted { return GKIsComplete(self.percentComplete); }
- (BOOL)isHidden { return NO; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.identifier forKey:@"identifier"];
    [coder encodeDouble:self.percentComplete forKey:@"percentComplete"];
    [coder encodeObject:self.lastReportedDate forKey:@"lastReportedDate"];
    [coder encodeBool:self.showsCompletionBanner forKey:@"showsCompletionBanner"];
    [coder encodeObject:_player.guestIdentifier forKey:@"guest"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _identifier = [coder decodeObjectOfClass:NSString.class forKey:@"identifier"];
        _percentComplete = [coder decodeDoubleForKey:@"percentComplete"];
        _lastReportedDate = [coder decodeObjectOfClass:NSDate.class forKey:@"lastReportedDate"];
        _showsCompletionBanner = [coder decodeBoolForKey:@"showsCompletionBanner"];
        _player = DecodePlayer(coder);
    }
    return self;
}

- (void)issueChallengeToPlayers:(NSArray<NSString *> *)playerIDs message:(NSString *)message {}
- (GKController *)challengeComposeControllerWithMessage:(NSString *)message players:(NSArray<GKPlayer *> *)players
                                      completionHandler:(GKChallengeComposeCompletionBlock)completionHandler {
    return [[GKChallengeComposer alloc] initWithHandler:^(GKController *it) { if (completionHandler) completionHandler(it, NO, nil); }];
}
- (GKController *)challengeComposeControllerWithMessage:(NSString *)message players:(NSArray<GKPlayer *> *)players
                                             completion:(GKChallengeComposeHandler)completionHandler {
    return [[GKChallengeComposer alloc] initWithHandler:^(GKController *it) { if (completionHandler) completionHandler(it, NO, nil); }];
}
- (GKController *)challengeComposeControllerWithPlayers:(NSArray<NSString *> *)playerIDs message:(NSString *)message
                                      completionHandler:(GKChallengeComposeCompletionBlock)completionHandler {
    return [self challengeComposeControllerWithMessage:message players:@[] completionHandler:completionHandler];
}

+ (void)loadAchievementsWithCompletionHandler:(void (^)(NSArray<GKAchievement *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
+ (void)resetAchievementsWithCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
+ (void)reportAchievements:(NSArray<GKAchievement *> *)achievements withCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)reportAchievementWithCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)selectChallengeablePlayers:(NSArray<GKPlayer *> *)players withCompletionHandler:(void (^)(NSArray<GKPlayer *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
+ (void)reportAchievements:(NSArray<GKAchievement *> *)achievements withEligibleChallenges:(NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)selectChallengeablePlayerIDs:(NSArray<NSString *> *)playerIDs withCompletionHandler:(void (^)(NSArray<NSString *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
@end

@implementation GKAchievementDescription
- (GKPicture *)image { return nil; }
+ (GKPicture *)incompleteAchievementImage { return [GKPicture new]; }
+ (GKPicture *)placeholderCompletedAchievementImage { return [GKPicture new]; }
+ (void)loadAchievementDescriptionsWithCompletionHandler:(void (^)(NSArray<GKAchievementDescription *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)loadImageWithCompletionHandler:(void (^)(GKPicture *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:self.identifier forKey:@"identifier"]; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) _identifier = [coder decodeObjectOfClass:NSString.class forKey:@"identifier"];
    return self;
}
@end

@implementation GKScore {
    GKPlayer *_player;
}
@synthesize player = _player;

- (instancetype)init {
    NSString *none = nil;
    return [self initWithLeaderboardIdentifier:none];
}
- (instancetype)initWithLeaderboardIdentifier:(NSString *)identifier {
    if ((self = [super init])) {
        _leaderboardIdentifier = [identifier copy];
        _date = [NSDate date];
    }
    return self;
}
- (instancetype)initWithLeaderboardIdentifier:(NSString *)identifier player:(GKPlayer *)player {
    if ((self = [self initWithLeaderboardIdentifier:identifier])) _player = player;
    return self;
}
- (instancetype)initWithLeaderboardIdentifier:(NSString *)identifier forPlayer:(NSString *)playerID {
    return [self initWithLeaderboardIdentifier:identifier];
}
- (instancetype)initWithCategory:(NSString *)category { return [self initWithLeaderboardIdentifier:category]; }

- (GKPlayer *)player { return _player ?: GKLocalPlayer.local; }
- (NSString *)playerID { return GKPlayerIDNoLongerAvailable; }
- (NSString *)category { return self.leaderboardIdentifier; }
- (void)setCategory:(NSString *)category { self.leaderboardIdentifier = category; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.leaderboardIdentifier forKey:@"leaderboardIdentifier"];
    [coder encodeInt64:self.value forKey:@"value"];
    [coder encodeInt64:(int64_t)self.context forKey:@"context"];
    [coder encodeObject:self.date forKey:@"date"];
    [coder encodeObject:_player.guestIdentifier forKey:@"guest"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _leaderboardIdentifier = [coder decodeObjectOfClass:NSString.class forKey:@"leaderboardIdentifier"];
        _value = [coder decodeInt64ForKey:@"value"];
        _context = (uint64_t)[coder decodeInt64ForKey:@"context"];
        _date = [coder decodeObjectOfClass:NSDate.class forKey:@"date"];
        _player = DecodePlayer(coder);
    }
    return self;
}

- (void)issueChallengeToPlayers:(NSArray<NSString *> *)playerIDs message:(NSString *)message {}
- (GKController *)challengeComposeControllerWithMessage:(NSString *)message players:(NSArray<GKPlayer *> *)players
                                      completionHandler:(GKChallengeComposeCompletionBlock)completionHandler {
    return [[GKChallengeComposer alloc] initWithHandler:^(GKController *it) { if (completionHandler) completionHandler(it, NO, nil); }];
}
- (GKController *)challengeComposeControllerWithMessage:(NSString *)message players:(NSArray<GKPlayer *> *)players
                                             completion:(GKChallengeComposeHandler)completionHandler {
    return [[GKChallengeComposer alloc] initWithHandler:^(GKController *it) { if (completionHandler) completionHandler(it, NO, nil); }];
}
- (GKController *)challengeComposeControllerWithPlayers:(NSArray<NSString *> *)playerIDs message:(NSString *)message
                                      completionHandler:(GKChallengeComposeCompletionBlock)completionHandler {
    return [self challengeComposeControllerWithMessage:message players:@[] completionHandler:completionHandler];
}

+ (void)reportScores:(NSArray<GKScore *> *)scores withCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
+ (void)reportScores:(NSArray<GKScore *> *)scores withEligibleChallenges:(NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
+ (void)reportLeaderboardScores:(NSArray<GKLeaderboardScore *> *)scores withEligibleChallenges:(NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)reportScoreWithCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
@end
