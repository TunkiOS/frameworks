#pragma once
#include <os/availability.h>
#import <Virtualization/VZUSBDeviceConfiguration.h>

@class AAUSBAccessory;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZUSBPassthroughDeviceConfiguration : NSObject <NSCopying, VZUSBDeviceConfiguration>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull AAUSBAccessory *)device __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
