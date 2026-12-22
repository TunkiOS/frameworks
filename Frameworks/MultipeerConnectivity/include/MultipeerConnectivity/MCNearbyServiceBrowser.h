#pragma once
#include <os/availability.h>
#import <MultipeerConnectivity/MCPeerID.h>
#import <MultipeerConnectivity/MCSession.h>

@protocol MCNearbyServiceBrowserDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0))
@interface MCNearbyServiceBrowser : NSObject
- (nonnull instancetype)initWithPeer:(nonnull MCPeerID *)myPeerID serviceType:(nonnull NSString *)serviceType __attribute__((objc_designated_initializer));
- (void)startBrowsingForPeers;
- (void)stopBrowsingForPeers;
- (void)invitePeer:(nonnull MCPeerID *)peerID toSession:(nonnull MCSession *)session withContext:(nullable NSData *)context timeout:(NSTimeInterval)timeout;
@property (atomic, weak, nullable) id<MCNearbyServiceBrowserDelegate> delegate;
@property (readonly, atomic) MCPeerID * _Nonnull myPeerID;
@property (readonly, atomic) NSString * _Nonnull serviceType;
@end

API_DEPRECATED("No longer supported.", ios(7.0, 27.0), macos(10.10, 27.0), tvos(10.0, 27.0))
@protocol MCNearbyServiceBrowserDelegate <NSObject>
- (void)browser:(nonnull MCNearbyServiceBrowser *)browser foundPeer:(nonnull MCPeerID *)peerID withDiscoveryInfo:(nullable NSDictionary<NSString *,NSString *> *)info;
- (void)browser:(nonnull MCNearbyServiceBrowser *)browser lostPeer:(nonnull MCPeerID *)peerID;
@optional
- (void)browser:(nonnull MCNearbyServiceBrowser *)browser didNotStartBrowsingForPeers:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif
