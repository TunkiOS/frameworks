#pragma once
#include <os/availability.h>
#import <Virtualization/VZStorageDeviceConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@interface VZNVMExpressControllerDeviceConfiguration : VZStorageDeviceConfiguration
- (nonnull instancetype)initWithAttachment:(nonnull VZStorageDeviceAttachment *)attachment __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
