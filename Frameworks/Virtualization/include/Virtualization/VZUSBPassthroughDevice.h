#pragma once
#include <os/availability.h>
#import <Virtualization/VZUSBDevice.h>

@class VZUSBPassthroughDeviceConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZUSBPassthroughDevice : NSObject <VZUSBDevice>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithConfiguration:(nonnull VZUSBPassthroughDeviceConfiguration *)configuration error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
