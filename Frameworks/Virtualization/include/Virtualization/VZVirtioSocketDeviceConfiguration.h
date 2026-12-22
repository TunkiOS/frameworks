#pragma once
#include <os/availability.h>
#import <Virtualization/VZSocketDeviceConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZVirtioSocketDeviceConfiguration : VZSocketDeviceConfiguration
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
