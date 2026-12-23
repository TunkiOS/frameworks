#import "Values.h"

@implementation GKGameSession
- (NSArray<GKCloudPlayer *> *)playersWithConnectionState:(GKConnectionState)state { return @[]; }
// No session exists that could tell a listener something.
+ (void)addEventListener:(NSObject<GKGameSessionEventListener> *)listener {}
+ (void)removeEventListener:(NSObject<GKGameSessionEventListener> *)listener {}
+ (void)createSessionInContainer:(NSString *)containerName withTitle:(NSString *)title maxConnectedPlayers:(NSInteger)maxPlayers completionHandler:(void (^)(GKGameSession *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKSessionUnauthenticated()); });
}
+ (void)loadSessionsInContainer:(NSString *)containerName completionHandler:(void (^)(NSArray<GKGameSession *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKSessionUnauthenticated()); });
}
+ (void)loadSessionWithIdentifier:(NSString *)identifier completionHandler:(void (^)(GKGameSession *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKSessionUnauthenticated()); });
}
+ (void)removeSessionWithIdentifier:(NSString *)identifier completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKSessionUnauthenticated()); });
}
- (void)getShareURLWithCompletionHandler:(void (^)(NSURL *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKSessionUnauthenticated()); });
}
- (void)loadDataWithCompletionHandler:(void (^)(NSData *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKSessionUnauthenticated()); });
}
- (void)saveData:(NSData *)data completionHandler:(void (^)(NSData *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKSessionUnauthenticated()); });
}
- (void)setConnectionState:(GKConnectionState)state completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKSessionUnauthenticated()); });
}
- (void)sendData:(NSData *)data withTransportType:(GKTransportType)transport completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKSessionUnauthenticated()); });
}
- (void)sendMessageWithLocalizedFormatKey:(NSString *)key arguments:(NSArray<NSString *> *)arguments data:(NSData *)data toPlayers:(NSArray<GKCloudPlayer *> *)players badgePlayers:(BOOL)badgePlayers completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKSessionUnauthenticated()); });
}
- (void)clearBadgeForPlayers:(NSArray<GKCloudPlayer *> *)players completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKSessionUnauthenticated()); });
}
@end

#if TARGET_OS_OSX
/// A session between devices nearby. There is nothing to find them with, so that it stays alone.
@implementation GKSession
- (id)initWithSessionID:(NSString *)sessionID displayName:(NSString *)name sessionMode:(GKSessionMode)mode {
    if ((self = [super init])) {
        _sessionID = [sessionID ?: NSBundle.mainBundle.bundleIdentifier copy];
        _displayName = [name ?: NSProcessInfo.processInfo.hostName copy];
        _sessionMode = mode;
        _peerID = [NSString stringWithFormat:@"%u", arc4random()];
        _disconnectTimeout = 20;
    }
    return self;
}
- (NSString *)displayNameForPeer:(NSString *)peerID { return [peerID isEqual:self.peerID] ? self.displayName : nil; }
- (NSArray *)peersWithConnectionState:(GKPeerConnectionState)state { return @[]; }

/// The values of GKSessionError, which its header doesn't have for macOS.
enum { PeerNotFound = 30501, NotConnected = 30508 };
static BOOL Fail(NSInteger code, NSString *reason, NSError **error) {
    if (error) *error = [NSError errorWithDomain:GKSessionErrorDomain code:code userInfo:@{NSLocalizedDescriptionKey: reason}];
    return NO;
}
- (BOOL)sendData:(NSData *)data toPeers:(NSArray *)peers withDataMode:(GKSendDataMode)mode error:(NSError **)error {
    return Fail(NotConnected, @"The session isn't connected to the peers.", error);
}
- (BOOL)sendDataToAllPeers:(NSData *)data withDataMode:(GKSendDataMode)mode error:(NSError **)error {
    return Fail(NotConnected, @"The session isn't connected to a peer.", error);
}
- (BOOL)acceptConnectionFromPeer:(NSString *)peerID error:(NSError **)error {
    return Fail(PeerNotFound, @"The peer isn't known.", error);
}
- (void)connectToPeer:(NSString *)peerID withTimeout:(NSTimeInterval)timeout {
    NSError *error;
    Fail(PeerNotFound, @"The peer isn't known.", &error);
    GKLater(^{
        id<GKSessionDelegate> delegate = self.delegate;
        if ([delegate respondsToSelector:@selector(session:connectionWithPeerFailed:withError:)])
            [delegate session:self connectionWithPeerFailed:peerID withError:error];
    });
}
- (void)setDataReceiveHandler:(id)handler withContext:(void *)context {}
- (void)cancelConnectToPeer:(NSString *)peerID {}
- (void)denyConnectionFromPeer:(NSString *)peerID {}
- (void)disconnectPeerFromAllPeers:(NSString *)peerID {}
- (void)disconnectFromAllPeers {}
@end
#endif
