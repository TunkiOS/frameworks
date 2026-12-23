#import "Values.h"

@interface GKPlayer ()
@property (readwrite, copy, nullable) NSString *guestIdentifier;
@end

@implementation GKBasePlayer
- (NSString *)playerID { return GKPlayerIDNoLongerAvailable; }
- (NSString *)displayName { return @"Unknown"; }
- (id)copyWithZone:(NSZone *)zone { return self; }
@end

@implementation GKCloudPlayer
+ (void)getCurrentSignedInPlayerForContainer:(NSString *)containerName completionHandler:(void (^)(GKCloudPlayer *, NSError *))handler {
    if (handler) GKLater(^{ handler(nil, GKSessionUnauthenticated()); });
}
@end

@implementation GKPlayer
@dynamic displayName;

+ (instancetype)anonymousGuestPlayerWithIdentifier:(NSString *)guestIdentifier {
    GKPlayer *player = [self new];
    player.guestIdentifier = guestIdentifier;
    return player;
}

- (void)loadPhotoForSize:(GKPhotoSize)size withCompletionHandler:(void (^)(GKPicture *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
+ (void)loadPlayersForIdentifiers:(NSArray<NSString *> *)identifiers withCompletionHandler:(void (^)(NSArray<GKPlayer *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}

/// What the identifiers are made from.
- (NSString *)name { return self.guestIdentifier ? [@"guest/" stringByAppendingString:self.guestIdentifier] : @"unknown"; }
- (NSString *)playerID { return GKPlayerIDNoLongerAvailable; }
- (NSString *)gamePlayerID { return GKScopedIdentifier(self.name, NO); }
- (NSString *)teamPlayerID { return GKScopedIdentifier(self.name, YES); }
- (BOOL)scopedIDsArePersistent { return NO; }
- (NSString *)alias { return self.guestIdentifier ? [@"Guest of " stringByAppendingString:GKLocalPlayer.local.alias] : @"Unknown"; }
- (NSString *)displayName { return self.alias; }
- (BOOL)isInvitable { return NO; }
- (BOOL)isFriend { return NO; }

- (BOOL)isEqual:(id)object {
    if (self == object) return YES;
    return self.guestIdentifier && [object isKindOfClass:GKPlayer.class] && [self.guestIdentifier isEqual:[object guestIdentifier]];
}
- (NSUInteger)hash { return self.guestIdentifier ? self.guestIdentifier.hash : super.hash; }
@end

@implementation GKLocalPlayer {
    void (^_authenticateHandler)(GKController *, NSError *);
}

+ (GKLocalPlayer *)local {
    static GKLocalPlayer *player;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ player = [GKLocalPlayer new]; });
    return player;
}
+ (GKLocalPlayer *)localPlayer { return self.local; }

- (NSString *)name { return @"local"; }
- (BOOL)isAuthenticated { return NO; }
- (BOOL)isUnderage { return NO; }
- (BOOL)isMultiplayerGamingRestricted { return YES; }
- (BOOL)isPersonalizedCommunicationRestricted { return YES; }
- (NSArray<NSString *> *)friends { return nil; }

// Signing in has no window to show, so that it ends as if the player had closed it.
- (void (^)(GKController *, NSError *))authenticateHandler {
    @synchronized (self) { return _authenticateHandler; }
}
- (void)setAuthenticateHandler:(void (^)(GKController *, NSError *))handler {
    @synchronized (self) { _authenticateHandler = [handler copy]; }
    if (handler) GKLater(^{ handler(nil, GKFailure(GKErrorCancelled)); });
}
- (void)authenticateWithCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKFailure(GKErrorCancelled)); });
}

// Listeners hear of invitations, challenges and saved games, and none ever come.
- (void)registerListener:(id<GKLocalPlayerListener>)listener {}
- (void)unregisterListener:(id<GKLocalPlayerListener>)listener {}
- (void)unregisterAllListeners {}

- (BOOL)isPresentingFriendRequestViewController { return NO; }
#if TARGET_OS_OSX
- (BOOL)presentFriendRequestCreatorFromWindow:(NSWindow *)window error:(NSError **)error {
#else
- (BOOL)presentFriendRequestCreatorFromViewController:(UIViewController *)viewController error:(NSError **)error {
#endif
    if (error) *error = GKUnauthenticated();
    return NO;
}

- (void)loadRecentPlayersWithCompletionHandler:(void (^)(NSArray<GKPlayer *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)loadChallengableFriendsWithCompletionHandler:(void (^)(NSArray<GKPlayer *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)fetchItemsForIdentityVerificationSignature:(void (^)(NSURL *, NSData *, NSData *, uint64_t, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, nil, nil, 0, GKUnauthenticated()); });
}
- (void)setDefaultLeaderboardCategoryID:(NSString *)categoryID completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)loadDefaultLeaderboardCategoryIDWithCompletionHandler:(void (^)(NSString *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)loadFriendPlayersWithCompletionHandler:(void (^)(NSArray<GKPlayer *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)generateIdentityVerificationSignatureWithCompletionHandler:(void (^)(NSURL *, NSData *, NSData *, uint64_t, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, nil, nil, 0, GKUnauthenticated()); });
}
- (void)loadDefaultLeaderboardIdentifierWithCompletionHandler:(void (^)(NSString *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)setDefaultLeaderboardIdentifier:(NSString *)leaderboardIdentifier completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)loadFriendsWithCompletionHandler:(void (^)(NSArray<NSString *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)loadFriendsAuthorizationStatus:(void (^)(GKFriendsAuthorizationStatus, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKFriendsAuthorizationStatusNotDetermined, GKUnauthenticated()); });
}
- (void)loadFriends:(void (^)(NSArray<GKPlayer *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)loadFriendsWithIdentifiers:(NSArray<NSString *> *)identifiers completionHandler:(void (^)(NSArray<GKPlayer *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)fetchSavedGamesWithCompletionHandler:(void (^)(NSArray<GKSavedGame *> *, NSError *))handler {
    if (handler) GKLater(^{ handler(nil, GKUnauthenticated()); });
}
- (void)saveGameData:(NSData *)data withName:(NSString *)name completionHandler:(void (^)(GKSavedGame *, NSError *))handler {
    if (handler) GKLater(^{ handler(nil, GKUnauthenticated()); });
}
- (void)deleteSavedGamesWithName:(NSString *)name completionHandler:(void (^)(NSError *))handler {
    if (handler) GKLater(^{ handler(GKUnauthenticated()); });
}
- (void)resolveConflictingSavedGames:(NSArray<GKSavedGame *> *)conflictingSavedGames withData:(NSData *)data completionHandler:(void (^)(NSArray<GKSavedGame *> *, NSError *))handler {
    if (handler) GKLater(^{ handler(nil, GKUnauthenticated()); });
}
@end

@implementation GKSavedGame
- (id)copyWithZone:(NSZone *)zone { return self; }
- (void)loadDataWithCompletionHandler:(void (^)(NSData *, NSError *))handler {
    if (handler) GKLater(^{ handler(nil, GKUnauthenticated()); });
}
@end
