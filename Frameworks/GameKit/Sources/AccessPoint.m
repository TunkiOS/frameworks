#import "Values.h"

// Game Center has no overlay here: the access point keeps what it is told, and never shows.

@implementation GKAccessPoint
+ (GKAccessPoint *)shared {
    static GKAccessPoint *point;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ point = [GKAccessPoint new]; });
    return point;
}
- (BOOL)isVisible { return NO; }
- (BOOL)isPresentingGameCenter { return NO; }
- (CGRect)frameInScreenCoordinates { return CGRectZero; }

- (void)triggerAccessPointWithHandler:(void (^)(void))handler {}
- (void)triggerAccessPointWithState:(GKGameCenterViewControllerState)state handler:(void (^)(void))handler {}
- (void)triggerAccessPointWithAchievementID:(NSString *)achievementID handler:(void (^)(void))handler {}
- (void)triggerAccessPointWithLeaderboardSetID:(NSString *)leaderboardSetID handler:(void (^)(void))handler {}
- (void)triggerAccessPointWithLeaderboardID:(NSString *)leaderboardID playerScope:(GKLeaderboardPlayerScope)playerScope
                                  timeScope:(GKLeaderboardTimeScope)timeScope handler:(void (^)(void))handler {}
- (void)triggerAccessPointWithPlayer:(GKPlayer *)player handler:(void (^)(void))handler {}
- (void)triggerAccessPointForPlayTogetherWithHandler:(void (^)(void))handler {}
- (void)triggerAccessPointForChallengesWithHandler:(void (^)(void))handler {}
- (void)triggerAccessPointWithChallengeDefinitionID:(NSString *)challengeDefinitionID handler:(void (^)(void))handler {}
- (void)triggerAccessPointWithGameActivityDefinitionID:(NSString *)gameActivityDefinitionID handler:(void (^)(void))handler {}
- (void)triggerAccessPointWithGameActivity:(GKGameActivity *)gameActivity handler:(void (^)(void))handler {}
- (void)triggerAccessPointForFriendingWithHandler:(void (^)(void))handler {}
- (void)triggerAccessPointForArcadeWithHandler:(void (^)(void))handler {}
@end

@implementation GKNotificationBanner
+ (void)showBannerWithTitle:(NSString *)title message:(NSString *)message completionHandler:(void (^)(void))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(); });
}
+ (void)showBannerWithTitle:(NSString *)title message:(NSString *)message duration:(NSTimeInterval)duration completionHandler:(void (^)(void))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(); });
}
@end
