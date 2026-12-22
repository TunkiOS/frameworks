#pragma once
#include <os/availability.h>
#import <AccessoryAccess/AADefines.h>

@class AAUSBAccessory;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@protocol AAUSBAccessoryListener <NSObject>
@optional
- (void)usbAccessoryDidConnect:(nonnull AAUSBAccessory *)usbAccessory;
- (void)usbAccessoryDidDisconnect:(nonnull AAUSBAccessory *)usbAccessory;
@end

#ifdef __cplusplus
}
#endif
