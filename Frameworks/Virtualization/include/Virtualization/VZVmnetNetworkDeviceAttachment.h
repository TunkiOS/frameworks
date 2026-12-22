#pragma once
#include <os/availability.h>
#import <Virtualization/VZNetworkDeviceAttachment.h>
#import <vmnet/vmnet.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0))
@interface VZVmnetNetworkDeviceAttachment : VZNetworkDeviceAttachment
- (nonnull instancetype)initWithNetwork:(nonnull vmnet_network_ref)network __attribute__((objc_designated_initializer));
@property (readonly) vmnet_network_ref _Nonnull network;
@end

#ifdef __cplusplus
}
#endif
