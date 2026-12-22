#pragma once
#include <os/availability.h>
#import <Virtualization/VZStorageDevice.h>
#import <Virtualization/VZUSBDevice.h>

@class VZUSBMassStorageDeviceConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0))
@interface VZUSBMassStorageDevice : VZStorageDevice <VZUSBDevice>
- (nonnull instancetype)initWithConfiguration:(nonnull VZUSBMassStorageDeviceConfiguration *)configuration __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
