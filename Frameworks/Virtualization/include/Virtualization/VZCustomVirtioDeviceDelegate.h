#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZCustomVirtioDevice;
@class VZVirtioQueue;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@protocol VZCustomVirtioDeviceDelegate <NSObject>
@optional
- (void)customVirtioDevice:(nonnull VZCustomVirtioDevice *)device didReceiveNotificationForQueue:(nonnull VZVirtioQueue *)queue;
- (void)customVirtioDeviceDidAcceptDriverOk:(nonnull VZCustomVirtioDevice *)device;
- (void)customVirtioDeviceWillStop:(nonnull VZCustomVirtioDevice *)device;
- (void)customVirtioDeviceWillPause:(nonnull VZCustomVirtioDevice *)device;
- (void)customVirtioDeviceWillResume:(nonnull VZCustomVirtioDevice *)device;
- (void)customVirtioDeviceWillReset:(nonnull VZCustomVirtioDevice *)device;
- (nullable NSData *)customVirtioDeviceSaveStateForRestore:(nonnull VZCustomVirtioDevice *)device;
- (BOOL)customVirtioDeviceShouldRestore:(nonnull VZCustomVirtioDevice *)device saveState:(nonnull NSData *)saveState;
@end

#ifdef __cplusplus
}
#endif
