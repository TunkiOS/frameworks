#pragma once
#include <os/availability.h>
#import <Virtualization/VZUSBControllerConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0))
@interface VZXHCIControllerConfiguration : VZUSBControllerConfiguration
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
