#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <MultipeerConnectivity/MCNearbyServiceBrowser.h>

@protocol MCBrowserViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0))
@interface MCBrowserViewController : NSViewController <MCNearbyServiceBrowserDelegate>
- (nonnull instancetype)initWithServiceType:(nonnull NSString *)serviceType session:(nonnull MCSession *)session;
- (nonnull instancetype)initWithBrowser:(nonnull MCNearbyServiceBrowser *)browser session:(nonnull MCSession *)session __attribute__((objc_designated_initializer));
@property (atomic, weak, nullable) id<MCBrowserViewControllerDelegate> delegate;
@property (readonly, atomic) MCNearbyServiceBrowser * _Nonnull browser;
@property (readonly, atomic) MCSession * _Nonnull session;
@property (assign, atomic) NSUInteger minimumNumberOfPeers;
@property (assign, atomic) NSUInteger maximumNumberOfPeers;
@end

API_DEPRECATED("No longer supported.", ios(7.0, 27.0), macos(10.10, 27.0), tvos(10.0, 27.0))
@protocol MCBrowserViewControllerDelegate <NSObject>
- (void)browserViewControllerDidFinish:(nonnull MCBrowserViewController *)browserViewController;
- (void)browserViewControllerWasCancelled:(nonnull MCBrowserViewController *)browserViewController;
@optional
- (BOOL)browserViewController:(nonnull MCBrowserViewController *)browserViewController shouldPresentNearbyPeer:(nonnull MCPeerID *)peerID withDiscoveryInfo:(nullable NSDictionary<NSString *,NSString *> *)info;
@end

#ifdef __cplusplus
}
#endif
