#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVB17221ACMPMessage;
@class AVB17221ACMPInterface;
typedef void (^AVB17221ACMPInterfaceCompletion)(NSError * _Nullable __strong, AVB17221ACMPMessage * _Nullable);
@class AVBInterface;
@class AVBMACAddress;

@protocol AVB17221ACMPClient
- (BOOL)ACMPDidReceiveCommand:(nonnull AVB17221ACMPMessage *)message onInterface:(nonnull AVB17221ACMPInterface *)anInterface;
- (BOOL)ACMPDidReceiveResponse:(nonnull AVB17221ACMPMessage *)message onInterface:(nonnull AVB17221ACMPInterface *)anInterface;
@end

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB17221ACMPInterface : AVB1722ControlInterface
@property (readonly, copy) AVBMACAddress * _Nonnull multicastDestinationAddress;
+ (nonnull AVB17221ACMPInterface *)ACMPInterfaceWithInterface:(nonnull AVBInterface *)anInterface;
+ (nonnull AVB17221ACMPInterface *)ACMPInterfaceWithInterfaceNamed:(nonnull NSString *)anInterfaceName;
- (BOOL)setHandler:(nonnull id<AVB17221ACMPClient>)handler forEntityID:(uint64_t)targetEntityID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
- (void)removeHandlerForEntityID:(uint64_t)targetEntityID API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
- (BOOL)sendACMPResponseMessage:(nonnull AVB17221ACMPMessage *)message error:(NSError * _Nullable * _Nullable)error;
- (BOOL)sendACMPCommandMessage:(nonnull AVB17221ACMPMessage *)message completionHandler:(nonnull AVB17221ACMPInterfaceCompletion)completionHandler;
@end

#ifdef __cplusplus
}
#endif
