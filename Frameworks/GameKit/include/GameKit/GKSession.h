#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>
#import <GameKit/GKPublicProtocols.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos)
@interface GKSession : NSObject
- (id)initWithSessionID:(NSString *)sessionID displayName:(NSString *)name sessionMode:(GKSessionMode)mode API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@property (weak) id<GKSessionDelegate> delegate API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@property (readonly) NSString *sessionID;
@property (readonly) NSString *displayName;
@property (readonly) GKSessionMode sessionMode API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@property (readonly) NSString *peerID;
@property (getter=isAvailable) BOOL available;
@property (assign) NSTimeInterval disconnectTimeout;
- (NSString *)displayNameForPeer:(NSString *)peerID;
- (BOOL)sendData:(NSData *)data toPeers:(NSArray *)peers withDataMode:(GKSendDataMode)mode error:(NSError * *)error API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
- (BOOL)sendDataToAllPeers:(NSData *)data withDataMode:(GKSendDataMode)mode error:(NSError * *)error API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
- (void)setDataReceiveHandler:(id)handler withContext:(void *)context;
- (void)connectToPeer:(NSString *)peerID withTimeout:(NSTimeInterval)timeout;
- (void)cancelConnectToPeer:(NSString *)peerID;
- (BOOL)acceptConnectionFromPeer:(NSString *)peerID error:(NSError * *)error;
- (void)denyConnectionFromPeer:(NSString *)peerID;
- (void)disconnectPeerFromAllPeers:(NSString *)peerID;
- (void)disconnectFromAllPeers;
- (NSArray *)peersWithConnectionState:(GKPeerConnectionState)state API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
