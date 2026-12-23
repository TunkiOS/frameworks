#import "Values.h"

@implementation GKLeaderboard {
    NSString *_identifier;
    GKLeaderboardTimeScope _timeScope;
    GKLeaderboardPlayerScope _playerScope;
    NSRange _range;
}

- (instancetype)init {
    if ((self = [super init])) {
        _timeScope = GKLeaderboardTimeScopeAllTime;
        _playerScope = GKLeaderboardPlayerScopeGlobal;
        _range = NSMakeRange(1, 25);
    }
    return self;
}
- (instancetype)initWithPlayers:(NSArray<GKPlayer *> *)players { return [self init]; }
- (instancetype)initWithPlayerIDs:(NSArray<NSString *> *)playerIDs { return [self init]; }

- (NSString *)identifier { return _identifier; }
- (void)setIdentifier:(NSString *)identifier { _identifier = [identifier copy]; }
- (NSString *)category { return self.identifier; }
- (void)setCategory:(NSString *)category { self.identifier = category; }
- (GKLeaderboardTimeScope)timeScope { return _timeScope; }
- (void)setTimeScope:(GKLeaderboardTimeScope)timeScope { _timeScope = timeScope; }
- (GKLeaderboardPlayerScope)playerScope { return _playerScope; }
- (void)setPlayerScope:(GKLeaderboardPlayerScope)playerScope { _playerScope = playerScope; }

- (NSRange)range { return _range; }
- (void)setRange:(NSRange)range {
    // QUIRK: a range that no request may have raises an NSRangeException at once. Observed by setting {0, 5}, on macOS 27.0.
    // Pinned by limits() in GameKitPrivate's tests, for the text.
    NSString *problem = GKRangeProblem(range);
    if (problem) [NSException raise:NSRangeException format:@"%@", problem];
    _range = range;
}

// The scores are those of the last request, and none succeeds.
- (NSArray<GKScore *> *)scores { return nil; }
- (NSUInteger)maxRange { return 0; }
- (GKScore *)localPlayerScore { return nil; }
- (BOOL)isLoading { return NO; }

+ (void)loadLeaderboardsWithIDs:(NSArray<NSString *> *)leaderboardIDs completionHandler:(void (^)(NSArray<GKLeaderboard *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)loadPreviousOccurrenceWithCompletionHandler:(void (^)(GKLeaderboard *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
+ (void)submitScore:(NSInteger)score context:(NSUInteger)context player:(GKPlayer *)player leaderboardIDs:(NSArray<NSString *> *)leaderboardIDs completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)submitScore:(NSInteger)score context:(NSUInteger)context player:(GKPlayer *)player completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)loadEntriesForPlayerScope:(GKLeaderboardPlayerScope)playerScope timeScope:(GKLeaderboardTimeScope)timeScope range:(NSRange)range completionHandler:(void (^)(GKLeaderboardEntry *, NSArray<GKLeaderboardEntry *> *, NSInteger, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, nil, 0, GKUnauthenticated()); });
}
- (void)loadEntriesForPlayers:(NSArray<GKPlayer *> *)players timeScope:(GKLeaderboardTimeScope)timeScope completionHandler:(void (^)(GKLeaderboardEntry *, NSArray<GKLeaderboardEntry *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, nil, GKUnauthenticated()); });
}
+ (void)loadCategoriesWithCompletionHandler:(void (^)(NSArray<NSString *> *, NSArray<NSString *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, nil, GKUnauthenticated()); });
}
+ (void)setDefaultLeaderboard:(NSString *)leaderboardIdentifier withCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)loadScoresWithCompletionHandler:(void (^)(NSArray<GKScore *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
+ (void)loadLeaderboardsWithCompletionHandler:(void (^)(NSArray<GKLeaderboard *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)loadImageWithCompletionHandler:(void (^)(GKPicture *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
@end

@implementation GKLeaderboardEntry
- (GKController *)challengeComposeControllerWithMessage:(NSString *)message players:(NSArray<GKPlayer *> *)players
                                      completionHandler:(GKChallengeComposeCompletionBlock)completionHandler {
    return [[GKChallengeComposer alloc] initWithHandler:^(GKController *it) { if (completionHandler) completionHandler(it, NO, nil); }];
}
- (GKController *)challengeComposeControllerWithMessage:(NSString *)message players:(NSArray<GKPlayer *> *)players
                                             completion:(GKChallengeComposeHandler)completionHandler {
    return [[GKChallengeComposer alloc] initWithHandler:^(GKController *it) { if (completionHandler) completionHandler(it, NO, nil); }];
}
@end

@implementation GKLeaderboardScore
- (instancetype)initWithValue:(NSInteger)value context:(NSUInteger)context leaderboard:(NSString *)leaderboard {
    if ((self = [super init])) {
        _player = GKLocalPlayer.local;
        _value = value;
        _context = context;
        _leaderboardID = [leaderboard copy];
    }
    return self;
}
@end

@implementation GKLeaderboardSet
- (void)loadLeaderboardsWithHandler:(void (^)(NSArray<GKLeaderboard *> *, NSError *))handler {
    if (handler) GKLater(^{ handler(nil, GKUnauthenticated()); });
}
+ (void)loadLeaderboardSetsWithCompletionHandler:(void (^)(NSArray<GKLeaderboardSet *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)loadLeaderboardsWithCompletionHandler:(void (^)(NSArray<GKLeaderboard *> *, NSError *))completionHandler {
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
