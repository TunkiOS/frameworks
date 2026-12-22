// Placeholder bodies for what MultipeerConnectivity declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MultipeerConnectivity/MultipeerConnectivity.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MultipeerConnectivity: %s is not implemented\n", name);
    abort();
}


@implementation MCAdvertiserAssistant
- (nonnull instancetype)initWithServiceType:(nonnull NSString *)serviceType discoveryInfo:(nullable NSDictionary<NSString *,NSString *> *)info session:(nonnull MCSession *)session { Stop(__func__); }
- (void)start { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (id<MCAdvertiserAssistantDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<MCAdvertiserAssistantDelegate>)value { Stop(__func__); }
- (MCSession *)session { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)discoveryInfo { Stop(__func__); }
- (NSString *)serviceType { Stop(__func__); }
@end

@implementation MCBrowserViewController
- (nonnull instancetype)initWithServiceType:(nonnull NSString *)serviceType session:(nonnull MCSession *)session { Stop(__func__); }
- (nonnull instancetype)initWithBrowser:(nonnull MCNearbyServiceBrowser *)browser session:(nonnull MCSession *)session { Stop(__func__); }
- (id<MCBrowserViewControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<MCBrowserViewControllerDelegate>)value { Stop(__func__); }
- (MCNearbyServiceBrowser *)browser { Stop(__func__); }
- (MCSession *)session { Stop(__func__); }
- (NSUInteger)minimumNumberOfPeers { Stop(__func__); }
- (void)setMinimumNumberOfPeers:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)maximumNumberOfPeers { Stop(__func__); }
- (void)setMaximumNumberOfPeers:(NSUInteger)value { Stop(__func__); }
- (void)browser:(nonnull MCNearbyServiceBrowser *)browser foundPeer:(nonnull MCPeerID *)peerID withDiscoveryInfo:(nullable NSDictionary<NSString *,NSString *> *)info { Stop(__func__); }
- (void)browser:(nonnull MCNearbyServiceBrowser *)browser lostPeer:(nonnull MCPeerID *)peerID { Stop(__func__); }
@end

@implementation MCNearbyServiceAdvertiser
- (nonnull instancetype)initWithPeer:(nonnull MCPeerID *)myPeerID discoveryInfo:(nullable NSDictionary<NSString *,NSString *> *)info serviceType:(nonnull NSString *)serviceType { Stop(__func__); }
- (void)startAdvertisingPeer { Stop(__func__); }
- (void)stopAdvertisingPeer { Stop(__func__); }
- (id<MCNearbyServiceAdvertiserDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<MCNearbyServiceAdvertiserDelegate>)value { Stop(__func__); }
- (MCPeerID *)myPeerID { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)discoveryInfo { Stop(__func__); }
- (NSString *)serviceType { Stop(__func__); }
@end

@implementation MCNearbyServiceBrowser
- (nonnull instancetype)initWithPeer:(nonnull MCPeerID *)myPeerID serviceType:(nonnull NSString *)serviceType { Stop(__func__); }
- (void)startBrowsingForPeers { Stop(__func__); }
- (void)stopBrowsingForPeers { Stop(__func__); }
- (void)invitePeer:(nonnull MCPeerID *)peerID toSession:(nonnull MCSession *)session withContext:(nullable NSData *)context timeout:(NSTimeInterval)timeout { Stop(__func__); }
- (id<MCNearbyServiceBrowserDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<MCNearbyServiceBrowserDelegate>)value { Stop(__func__); }
- (MCPeerID *)myPeerID { Stop(__func__); }
- (NSString *)serviceType { Stop(__func__); }
@end

@implementation MCPeerID
- (nonnull instancetype)initWithDisplayName:(nonnull NSString *)myDisplayName { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MCSession
- (nonnull instancetype)initWithPeer:(nonnull MCPeerID *)myPeerID { Stop(__func__); }
- (nonnull instancetype)initWithPeer:(nonnull MCPeerID *)myPeerID securityIdentity:(nullable NSArray *)identity encryptionPreference:(MCEncryptionPreference)encryptionPreference { Stop(__func__); }
- (BOOL)sendData:(nonnull NSData *)data toPeers:(nonnull NSArray<MCPeerID *> *)peerIDs withMode:(MCSessionSendDataMode)mode error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)disconnect { Stop(__func__); }
- (nullable NSProgress *)sendResourceAtURL:(nonnull NSURL *)resourceURL withName:(nonnull NSString *)resourceName toPeer:(nonnull MCPeerID *)peerID withCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nullable NSOutputStream *)startStreamWithName:(nonnull NSString *)streamName toPeer:(nonnull MCPeerID *)peerID error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (id<MCSessionDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<MCSessionDelegate>)value { Stop(__func__); }
- (MCPeerID *)myPeerID { Stop(__func__); }
- (NSArray *)securityIdentity { Stop(__func__); }
- (MCEncryptionPreference)encryptionPreference { Stop(__func__); }
- (NSArray<MCPeerID *> *)connectedPeers { Stop(__func__); }
- (void)nearbyConnectionDataForPeer:(nonnull MCPeerID *)peerID withCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)connectPeer:(nonnull MCPeerID *)peerID withNearbyConnectionData:(nonnull NSData *)data { Stop(__func__); }
- (void)cancelConnectPeer:(nonnull MCPeerID *)peerID { Stop(__func__); }
@end
