#pragma once
#include <os/availability.h>
#import <MultipeerConnectivity/MCPeerID.h>
#import <MultipeerConnectivity/MCSession.h>

@protocol MCNearbyServiceAdvertiserDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0))
@interface MCNearbyServiceAdvertiser : NSObject
- (nonnull instancetype)initWithPeer:(nonnull MCPeerID *)myPeerID discoveryInfo:(nullable NSDictionary<NSString *,NSString *> *)info serviceType:(nonnull NSString *)serviceType __attribute__((objc_designated_initializer));
- (void)startAdvertisingPeer;
- (void)stopAdvertisingPeer;
@property (atomic, weak, nullable) id<MCNearbyServiceAdvertiserDelegate> delegate;
@property (readonly, atomic) MCPeerID * _Nonnull myPeerID;
@property (readonly, atomic, nullable) NSDictionary<NSString *,NSString *> *discoveryInfo;
@property (readonly, atomic) NSString * _Nonnull serviceType;
@end

API_DEPRECATED("No longer supported.", ios(7.0, 27.0), macos(10.10, 27.0), tvos(10.0, 27.0))
@protocol MCNearbyServiceAdvertiserDelegate <NSObject>
- (void)advertiser:(nonnull MCNearbyServiceAdvertiser *)advertiser didReceiveInvitationFromPeer:(nonnull MCPeerID *)peerID withContext:(nullable NSData *)context invitationHandler:(nonnull void (^)(BOOL, MCSession * _Nullable))invitationHandler;
@optional
- (void)advertiser:(nonnull MCNearbyServiceAdvertiser *)advertiser didNotStartAdvertisingPeer:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif
