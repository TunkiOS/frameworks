#pragma once
#include <os/availability.h>
#import <Virtualization/VZPlatformConfiguration.h>

@class VZGenericMachineIdentifier;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZGenericPlatformConfiguration : VZPlatformConfiguration
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (copy) VZGenericMachineIdentifier *machineIdentifier API_AVAILABLE(macos(13.0));
@property (readonly, getter=isNestedVirtualizationSupported, class) BOOL nestedVirtualizationSupported API_AVAILABLE(macos(15.0));
@property (getter=isNestedVirtualizationEnabled, readwrite) BOOL nestedVirtualizationEnabled API_AVAILABLE(macos(15.0));
@end

#ifdef __cplusplus
}
#endif
