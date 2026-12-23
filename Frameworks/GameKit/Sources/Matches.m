#import "Values.h"

@implementation GKMatchRequest
- (instancetype)init {
    if ((self = [super init])) {
        // QUIRK: a new request is for two players of group 1 with every attribute. Observed by making one, on macOS 27.0.
        // Pinned by testMatches() in Tests/main.swift.
        _minPlayers = _maxPlayers = 2;
        _playerGroup = 1;
        _playerAttributes = UINT32_MAX;
    }
    return self;
}
+ (NSUInteger)maxPlayersAllowedForMatchOfType:(GKMatchType)matchType { return (NSUInteger)GKMostPlayers((NSInteger)matchType); }
@end

@implementation GKInvite
@end

@implementation GKMatchedPlayers
- (NSArray<GKPlayer *> *)players { return @[]; }
@end

@implementation GKMatch
- (NSArray<GKPlayer *> *)players { return @[]; }
- (NSArray<NSString *> *)playerIDs { return @[]; }

- (BOOL)sendDataToAllPlayers:(NSData *)data withDataMode:(GKMatchSendDataMode)mode error:(NSError **)error {
    if (error) *error = GKFailure(GKErrorMatchNotConnected);
    return NO;
}
- (BOOL)sendData:(NSData *)data toPlayers:(NSArray<GKPlayer *> *)players dataMode:(GKMatchSendDataMode)mode error:(NSError **)error {
    return [self sendDataToAllPlayers:data withDataMode:mode error:error];
}
- (BOOL)sendData:(NSData *)data toPlayers:(NSArray<NSString *> *)playerIDs withDataMode:(GKMatchSendDataMode)mode error:(NSError **)error {
    return [self sendDataToAllPlayers:data withDataMode:mode error:error];
}
- (void)disconnect {}
- (GKVoiceChat *)voiceChatWithName:(NSString *)name { return nil; }
- (void)chooseBestHostingPlayerWithCompletionHandler:(void (^)(GKPlayer *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil); });
}
- (void)rematchWithCompletionHandler:(void (^)(GKMatch *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)chooseBestHostPlayerWithCompletionHandler:(void (^)(NSString *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil); });
}
@end

@implementation GKMatchmaker {
    void (^_inviteHandler)(GKInvite *, NSArray *);
}

+ (GKMatchmaker *)sharedMatchmaker {
    static GKMatchmaker *matchmaker;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ matchmaker = [GKMatchmaker new]; });
    return matchmaker;
}

- (void (^)(GKInvite *, NSArray *))inviteHandler {
    @synchronized (self) { return _inviteHandler; }
}
- (void)setInviteHandler:(void (^)(GKInvite *, NSArray *))handler {
    @synchronized (self) { _inviteHandler = [handler copy]; }
}

// A search has failed by the time that it could be cancelled, and nobody is nearby.
- (void)cancel {}
- (void)cancelPendingInviteToPlayer:(GKPlayer *)player {}
- (void)cancelInviteToPlayer:(NSString *)playerID {}
- (void)finishMatchmakingForMatch:(GKMatch *)match {}
- (void)startBrowsingForNearbyPlayersWithHandler:(void (^)(GKPlayer *, BOOL))reachableHandler {}
- (void)startBrowsingForNearbyPlayersWithReachableHandler:(void (^)(NSString *, BOOL))reachableHandler {}
- (void)stopBrowsingForNearbyPlayers {}
- (void)startGroupActivityWithPlayerHandler:(void (^)(GKPlayer *))handler {}
- (void)stopGroupActivity {}

- (void)matchForInvite:(GKInvite *)invite completionHandler:(void (^)(GKMatch *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)findMatchForRequest:(GKMatchRequest *)request withCompletionHandler:(void (^)(GKMatch *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)findPlayersForHostedRequest:(GKMatchRequest *)request withCompletionHandler:(void (^)(NSArray<GKPlayer *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)findMatchedPlayers:(GKMatchRequest *)request withCompletionHandler:(void (^)(GKMatchedPlayers *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)addPlayersToMatch:(GKMatch *)match matchRequest:(GKMatchRequest *)matchRequest completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)queryPlayerGroupActivity:(NSUInteger)playerGroup withCompletionHandler:(void (^)(NSInteger, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(0, GKUnauthenticated()); });
}
- (void)queryActivityWithCompletionHandler:(void (^)(NSInteger, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(0, GKUnauthenticated()); });
}
- (void)queryQueueActivity:(NSString *)queueName withCompletionHandler:(void (^)(NSInteger, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(0, GKUnauthenticated()); });
}
- (void)findPlayersForHostedMatchRequest:(GKMatchRequest *)request withCompletionHandler:(void (^)(NSArray<NSString *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
@end

@implementation GKVoiceChat {
    void (^_playerStateUpdateHandler)(NSString *, GKVoiceChatPlayerState);
}
+ (BOOL)isVoIPAllowed { return YES; }
- (void)start {}
- (void)stop {}
- (void)setPlayer:(GKPlayer *)player muted:(BOOL)isMuted {}
- (void)setMute:(BOOL)isMuted forPlayer:(NSString *)playerID {}
- (NSArray<GKPlayer *> *)players { return @[]; }
- (NSArray<NSString *> *)playerIDs { return @[]; }
- (void (^)(NSString *, GKVoiceChatPlayerState))playerStateUpdateHandler {
    @synchronized (self) { return _playerStateUpdateHandler; }
}
- (void)setPlayerStateUpdateHandler:(void (^)(NSString *, GKVoiceChatPlayerState))handler {
    @synchronized (self) { _playerStateUpdateHandler = [handler copy]; }
}
@end
