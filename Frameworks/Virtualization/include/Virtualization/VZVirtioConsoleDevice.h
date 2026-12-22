#pragma once
#include <os/availability.h>
#import <Virtualization/VZConsoleDevice.h>
#import <Virtualization/VZDefines.h>
#import <Virtualization/VZVirtioConsolePort.h>
#import <Virtualization/VZVirtioConsolePortArray.h>

@class VZVirtioConsoleDevice;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@protocol VZVirtioConsoleDeviceDelegate <NSObject>
@optional
- (void)consoleDevice:(nonnull VZVirtioConsoleDevice *)consoleDevice didOpenPort:(nonnull VZVirtioConsolePort *)consolePort;
- (void)consoleDevice:(nonnull VZVirtioConsoleDevice *)consoleDevice didClosePort:(nonnull VZVirtioConsolePort *)consolePort;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZVirtioConsoleDevice : VZConsoleDevice
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (weak, nullable) id<VZVirtioConsoleDeviceDelegate> delegate;
@property (readonly, strong) VZVirtioConsolePortArray * _Nonnull ports;
@end

#ifdef __cplusplus
}
#endif
