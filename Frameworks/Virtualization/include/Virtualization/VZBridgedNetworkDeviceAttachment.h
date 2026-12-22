#pragma once
#include <os/availability.h>
#import <Virtualization/VZNetworkDeviceAttachment.h>

@class VZBridgedNetworkInterface;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZBridgedNetworkDeviceAttachment : VZNetworkDeviceAttachment
- (nonnull instancetype)initWithInterface:(nonnull VZBridgedNetworkInterface *)interface __attribute__((objc_designated_initializer));
@property (readonly, strong) VZBridgedNetworkInterface * _Nonnull interface;
@end

#ifdef __cplusplus
}
#endif
