#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@protocol VZUSBDeviceConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0))
@interface VZUSBControllerConfiguration : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readwrite, copy) NSArray<id<VZUSBDeviceConfiguration>> * _Nonnull usbDevices;
@end

#ifdef __cplusplus
}
#endif
