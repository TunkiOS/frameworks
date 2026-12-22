#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#import <Virtualization/VZVirtualMachineStartOptions.h>

@class VZGuestProvisioningOptions;
@class VZMacGuestProvisioningOptions;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZMacOSVirtualMachineStartOptions : VZVirtualMachineStartOptions
@property BOOL startUpFromMacOSRecovery;
@property (readonly, copy, nullable) VZMacGuestProvisioningOptions *guestProvisioningOptions API_AVAILABLE(macos(27.0));
- (BOOL)setGuestProvisioningOptions:(VZMacGuestProvisioningOptions * _Nullable)guestProvisioningOptions error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(27.0));
@end

#endif

#ifdef __cplusplus
}
#endif
