#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTRDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2))
@protocol MTRXPCClientProtocol_MTRDevice <NSObject>
- (oneway void)device:(nonnull NSNumber *)nodeID stateChanged:(MTRDeviceState)state;
- (oneway void)device:(nonnull NSNumber *)nodeID receivedAttributeReport:(nonnull NSArray<NSDictionary<NSString *,id> *> *)attributeReport;
- (oneway void)device:(nonnull NSNumber *)nodeID receivedEventReport:(nonnull NSArray<NSDictionary<NSString *,id> *> *)eventReport;
- (oneway void)deviceBecameActive:(nonnull NSNumber *)nodeID;
- (oneway void)deviceCachePrimed:(nonnull NSNumber *)nodeID;
- (oneway void)deviceConfigurationChanged:(nonnull NSNumber *)nodeID;
- (oneway void)device:(nonnull NSNumber *)nodeID internalStateUpdated:(nonnull NSDictionary *)dictionary;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2))
@protocol MTRXPCClientProtocol_MTRDeviceController <NSObject>
@optional
- (oneway void)controller:(nonnull NSUUID *)controller controllerConfigurationUpdated:(nonnull NSDictionary *)configuration __attribute__((visibility("default"))) API_AVAILABLE(ios(18.3), macos(15.3), watchos(11.3), tvos(18.3));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2))
@protocol MTRXPCClientProtocol <NSObject, MTRXPCClientProtocol_MTRDevice, MTRXPCClientProtocol_MTRDeviceController>
@end

#ifdef __cplusplus
}
#endif
