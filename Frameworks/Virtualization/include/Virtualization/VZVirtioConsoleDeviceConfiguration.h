#pragma once
#include <os/availability.h>
#import <Virtualization/VZConsoleDeviceConfiguration.h>
#import <Virtualization/VZVirtioConsolePortConfigurationArray.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZVirtioConsoleDeviceConfiguration : VZConsoleDeviceConfiguration
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (readonly, strong) VZVirtioConsolePortConfigurationArray * _Nonnull ports;
@end

#ifdef __cplusplus
}
#endif
