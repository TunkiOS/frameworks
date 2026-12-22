#pragma once
#include <os/availability.h>
#import <Virtualization/VZStorageDeviceConfiguration.h>
#import <Virtualization/VZUSBDeviceConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZUSBMassStorageDeviceConfiguration : VZStorageDeviceConfiguration <VZUSBDeviceConfiguration>
- (nonnull instancetype)initWithAttachment:(nonnull VZStorageDeviceAttachment *)attachment __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
