#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>
#import <GameKit/GKPublicProtocols.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Finds devices nearby and sends them data, the older way.
API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos)
@interface GKSession : NSObject
/// Makes one. Only those with the same identifier find each other.
- (id)initWithSessionID:(NSString *)sessionID displayName:(NSString *)name sessionMode:(GKSessionMode)mode API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
/// Follows it.
@property (weak) id<GKSessionDelegate> delegate API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
/// The identifier.
@property (readonly) NSString *sessionID;
/// This device's name for others.
@property (readonly) NSString *displayName;
/// What part this device has.
@property (readonly) GKSessionMode sessionMode API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
/// What tells this device from others.
@property (readonly) NSString *peerID;
/// Whether others can find it.
@property (getter=isAvailable) BOOL available;
/// After how many seconds without data a device is gone.
@property (assign) NSTimeInterval disconnectTimeout;
/// The name of a device.
- (NSString *)displayNameForPeer:(NSString *)peerID;
/// Sends data to some devices, and returns whether it is on its way.
- (BOOL)sendData:(NSData *)data toPeers:(NSArray *)peers withDataMode:(GKSendDataMode)mode error:(NSError * *)error API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
/// Sends data to all devices, and returns whether it is on its way.
- (BOOL)sendDataToAllPeers:(NSData *)data withDataMode:(GKSendDataMode)mode error:(NSError * *)error API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
/// Says which object gets data.
- (void)setDataReceiveHandler:(id)handler withContext:(void *)context;
/// Connects to a device.
- (void)connectToPeer:(NSString *)peerID withTimeout:(NSTimeInterval)timeout;
/// Doesn't connect to a device after all.
- (void)cancelConnectToPeer:(NSString *)peerID;
/// Says yes to a device.
- (BOOL)acceptConnectionFromPeer:(NSString *)peerID error:(NSError * *)error;
/// Says no to a device.
- (void)denyConnectionFromPeer:(NSString *)peerID;
/// Takes a device out of the session.
- (void)disconnectPeerFromAllPeers:(NSString *)peerID;
/// Leaves the session.
- (void)disconnectFromAllPeers;
/// The devices that are in a state.
- (NSArray *)peersWithConnectionState:(GKPeerConnectionState)state API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
