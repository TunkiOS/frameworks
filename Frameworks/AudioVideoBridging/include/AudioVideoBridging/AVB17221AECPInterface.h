#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVB17221AECPMessage;
@class AVB17221AECPInterface;
@class AVB17221AECPVendorMessage;

@protocol AVB17221AECPClient
- (BOOL)AECPDidReceiveCommand:(nonnull AVB17221AECPMessage *)message onInterface:(nonnull AVB17221AECPInterface *)anInterface;
- (BOOL)AECPDidReceiveResponse:(nonnull AVB17221AECPMessage *)message onInterface:(nonnull AVB17221AECPInterface *)anInterface;
@end

typedef void (^AVB17221AECPInterfaceCompletion)(NSError * _Nullable __strong, AVB17221AECPMessage * _Nullable);
@class AVBInterface;
@class AVBMACAddress;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB17221AECPInterface : AVB1722ControlInterface
+ (nullable AVB17221AECPInterface *)AECPInterfaceWithInterface:(nonnull AVBInterface *)anInterface;
+ (nullable AVB17221AECPInterface *)AECPInterfaceWithInterfaceNamed:(nonnull NSString *)anInterfaceName;
- (BOOL)setCommandHandler:(nonnull id<AVB17221AECPClient>)handler forEntityID:(uint64_t)targetEntityID API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos);
- (void)removeCommandHandlerForEntityID:(uint64_t)targetEntityID API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos);
- (BOOL)setResponseHandler:(nonnull id<AVB17221AECPClient>)handler forControllerEntityID:(uint64_t)controllerEntityID API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos);
- (void)removeResponseHandlerForControllerEntityID:(uint64_t)controllerEntityID API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos);
- (BOOL)sendCommand:(nonnull AVB17221AECPMessage *)message toMACAddress:(nonnull AVBMACAddress *)destMAC completionHandler:(nonnull AVB17221AECPInterfaceCompletion)completionHandler;
- (BOOL)sendResponse:(nonnull AVB17221AECPMessage *)message toMACAddress:(nonnull AVBMACAddress *)destMAC error:(NSError * _Nullable * _Nullable)error;
- (BOOL)sendVendorUniqueCommand:(nonnull AVB17221AECPVendorMessage *)message toMACAddress:(nonnull AVBMACAddress *)destMAC expectResponseWithinTimeout:(int64_t)timeout completionHandler:(nonnull AVB17221AECPInterfaceCompletion)completionHandler API_AVAILABLE(macos(14)) API_UNAVAILABLE(ios, tvos);
@end

#ifdef __cplusplus
}
#endif
