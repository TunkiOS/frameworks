#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZNetworkDevice;
@class VZVirtualMachine;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@protocol VZVirtualMachineDelegate <NSObject>
@optional
- (void)guestDidStopVirtualMachine:(nonnull VZVirtualMachine *)virtualMachine;
- (void)virtualMachine:(nonnull VZVirtualMachine *)virtualMachine didStopWithError:(nonnull NSError *)error;
- (void)virtualMachine:(nonnull VZVirtualMachine *)virtualMachine networkDevice:(nonnull VZNetworkDevice *)networkDevice attachmentWasDisconnectedWithError:(nonnull NSError *)error API_AVAILABLE(macos(12.0));
@end

#ifdef __cplusplus
}
#endif
