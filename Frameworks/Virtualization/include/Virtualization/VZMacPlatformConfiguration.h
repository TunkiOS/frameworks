#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#import <Virtualization/VZPlatformConfiguration.h>

@class VZMacAuxiliaryStorage;
@class VZMacHardwareModel;
@class VZMacMachineIdentifier;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZMacPlatformConfiguration : VZPlatformConfiguration
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (copy) VZMacHardwareModel * _Nonnull hardwareModel;
@property (copy) VZMacMachineIdentifier * _Nonnull machineIdentifier;
@property (strong, nullable) VZMacAuxiliaryStorage *auxiliaryStorage;
@end

#endif

#ifdef __cplusplus
}
#endif
