#import "Values.h"

@implementation GKChallengeComposer {
    void (^_handler)(GKController *);
}
- (instancetype)initWithHandler:(void (^)(GKController *))handler {
    if ((self = [super initWithNibName:nil bundle:nil])) _handler = [handler copy];
    return self;
}
- (void)finish {
    void (^handler)(GKController *) = _handler;
    _handler = nil;
    if (handler) handler(self);
}
GK_NOTHING_TO_SHOW
@end

@implementation GKGameCenterViewController {
    GKGameCenterViewControllerState _viewState;
    GKLeaderboardTimeScope _leaderboardTimeScope;
    NSString *_leaderboardIdentifier;
}

- (instancetype)initWithNibName:(NSString *)name bundle:(NSBundle *)bundle {
    if ((self = [super initWithNibName:name bundle:bundle])) {
        _viewState = GKGameCenterViewControllerStateDefault;
        _leaderboardTimeScope = GKLeaderboardTimeScopeAllTime;
    }
    return self;
}
- (instancetype)initWithState:(GKGameCenterViewControllerState)state {
    if ((self = [self initWithNibName:nil bundle:nil])) _viewState = state;
    return self;
}
- (instancetype)initWithLeaderboardID:(NSString *)leaderboardID playerScope:(GKLeaderboardPlayerScope)playerScope
                            timeScope:(GKLeaderboardTimeScope)timeScope {
    if ((self = [self initWithState:GKGameCenterViewControllerStateLeaderboards])) {
        _leaderboardIdentifier = [leaderboardID copy];
        _leaderboardTimeScope = timeScope;
    }
    return self;
}
- (instancetype)initWithLeaderboard:(GKLeaderboard *)leaderboard playerScope:(GKLeaderboardPlayerScope)playerScope {
    return [self initWithLeaderboardID:leaderboard.baseLeaderboardID playerScope:playerScope timeScope:GKLeaderboardTimeScopeAllTime];
}
- (instancetype)initWithLeaderboardSetID:(NSString *)leaderboardSetID { return [self initWithState:GKGameCenterViewControllerStateLeaderboards]; }
- (instancetype)initWithAchievementID:(NSString *)achievementID { return [self initWithState:GKGameCenterViewControllerStateAchievements]; }
- (instancetype)initWithPlayer:(GKPlayer *)player { return [self initWithState:GKGameCenterViewControllerStateLocalPlayerProfile]; }

- (GKGameCenterViewControllerState)viewState { return _viewState; }
- (void)setViewState:(GKGameCenterViewControllerState)state { _viewState = state; }
- (GKLeaderboardTimeScope)leaderboardTimeScope { return _leaderboardTimeScope; }
- (void)setLeaderboardTimeScope:(GKLeaderboardTimeScope)scope { _leaderboardTimeScope = scope; }
- (NSString *)leaderboardIdentifier { return _leaderboardIdentifier; }
- (void)setLeaderboardIdentifier:(NSString *)identifier { _leaderboardIdentifier = [identifier copy]; }
- (NSString *)leaderboardCategory { return self.leaderboardIdentifier; }
- (void)setLeaderboardCategory:(NSString *)category { self.leaderboardIdentifier = category; }

- (void)finish { [self.gameCenterDelegate gameCenterViewControllerDidFinish:self]; }
GK_NOTHING_TO_SHOW
@end

@implementation GKAchievementViewController
- (void)finish {
    if (self.achievementDelegate) [self.achievementDelegate achievementViewControllerDidFinish:self];
    else [super finish];
}
@end

@implementation GKLeaderboardViewController
- (void)finish {
    if (self.leaderboardDelegate) [self.leaderboardDelegate leaderboardViewControllerDidFinish:self];
    else [super finish];
}
@end

@implementation GKFriendRequestComposeViewController
+ (NSUInteger)maxNumberOfRecipients { return 3; }
- (void)setMessage:(NSString *)message {}
- (void)addRecipientPlayers:(NSArray<GKPlayer *> *)players {}
- (void)addRecipientsWithPlayerIDs:(NSArray<NSString *> *)playerIDs {}
- (void)addRecipientsWithEmailAddresses:(NSArray<NSString *> *)emailAddresses {}
- (void)finish { [self.composeViewDelegate friendRequestComposeViewControllerDidFinish:self]; }
GK_NOTHING_TO_SHOW
@end

@implementation GKMatchmakerViewController
- (id)initWithMatchRequest:(GKMatchRequest *)request {
    if (!request) return nil;
    if ((self = [super initWithNibName:nil bundle:nil])) _matchRequest = request;
    return self;
}
- (id)initWithInvite:(GKInvite *)invite {
    if (!invite) return nil;
    return [super initWithNibName:nil bundle:nil];
}
- (void)addPlayersToMatch:(GKMatch *)match {}
- (void)setHostedPlayer:(GKPlayer *)player didConnect:(BOOL)connected {}
- (void)setHostedPlayer:(NSString *)playerID connected:(BOOL)connected {}
- (void)finish { [self.matchmakerDelegate matchmakerViewController:self didFailWithError:GKUnauthenticated()]; }
GK_NOTHING_TO_SHOW
@end

@implementation GKTurnBasedMatchmakerViewController
- (id)initWithMatchRequest:(GKMatchRequest *)request {
    if ((self = [super initWithNibName:nil bundle:nil])) _showExistingMatches = YES;
    return self;
}
- (void)finish { [self.turnBasedMatchmakerDelegate turnBasedMatchmakerViewController:self didFailWithError:GKUnauthenticated()]; }
GK_NOTHING_TO_SHOW
@end

#if TARGET_OS_OSX
@implementation GKChallengesViewController
- (void)finish { [self.challengeDelegate challengesViewControllerDidFinish:self]; }
GK_NOTHING_TO_SHOW
@end

@implementation GKDialogController {
    NSWindow *_sheet;
}
+ (GKDialogController *)sharedDialogController {
    static GKDialogController *controller;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ controller = [GKDialogController new]; });
    return controller;
}
- (BOOL)presentViewController:(NSViewController<GKViewController> *)viewController {
    NSWindow *parent = self.parentWindow;
    if (!parent || !viewController || _sheet) return NO;
    _sheet = [NSWindow windowWithContentViewController:viewController];
    [parent beginSheet:_sheet completionHandler:nil];
    return YES;
}
- (void)dismiss:(id)sender {
    NSWindow *sheet = _sheet;
    _sheet = nil;
    if (sheet) [sheet.sheetParent endSheet:sheet];
}
@end
#endif
