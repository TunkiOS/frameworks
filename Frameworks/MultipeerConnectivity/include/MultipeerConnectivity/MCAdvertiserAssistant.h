#pragma once
#include <os/availability.h>
#import <MultipeerConnectivity/MCPeerID.h>
#import <MultipeerConnectivity/MCSession.h>

@protocol MCAdvertiserAssistantDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.10, 27.0), ios(7.0, 27.0), tvos(10.0, 27.0))
@interface MCAdvertiserAssistant : NSObject
- (nonnull instancetype)initWithServiceType:(nonnull NSString *)serviceType discoveryInfo:(nullable NSDictionary<NSString *,NSString *> *)info session:(nonnull MCSession *)session __attribute__((objc_designated_initializer));
- (void)start;
- (void)stop;
@property (atomic, weak, nullable) id<MCAdvertiserAssistantDelegate> delegate;
@property (readonly, atomic) MCSession * _Nonnull session;
@property (readonly, atomic, nullable) NSDictionary<NSString *,NSString *> *discoveryInfo;
@property (readonly, atomic) NSString * _Nonnull serviceType;
@end

API_DEPRECATED("No longer supported.", ios(7.0, 27.0), macos(10.10, 27.0), tvos(10.0, 27.0))
@protocol MCAdvertiserAssistantDelegate <NSObject>
@optional
- (void)advertiserAssistantWillPresentInvitation:(nonnull MCAdvertiserAssistant *)advertiserAssistant;
- (void)advertiserAssistantDidDismissInvitation:(nonnull MCAdvertiserAssistant *)advertiserAssistant;
@end

#ifdef __cplusplus
}
#endif
