#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZCustomVirtioDevice;
@class VZCustomVirtioDeviceConfiguration;
@class VZVirtualMachine;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@protocol VZCustomVirtioDeviceConfigurationDelegate <NSObject>
@optional
- (void)customVirtioConfiguration:(nonnull VZCustomVirtioDeviceConfiguration *)deviceConfiguration didCreateDevice:(nonnull VZCustomVirtioDevice *)device;
@end

#ifdef __cplusplus
}
#endif
