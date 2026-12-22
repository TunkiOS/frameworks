#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZMACAddress;
@class VZNetworkDeviceAttachment;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZNetworkDeviceConfiguration : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readwrite, copy) VZMACAddress * _Nonnull MACAddress;
@property (readwrite, strong, nullable) VZNetworkDeviceAttachment *attachment;
@end

#ifdef __cplusplus
}
#endif
