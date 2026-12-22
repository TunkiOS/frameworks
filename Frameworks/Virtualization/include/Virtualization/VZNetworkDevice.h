#pragma once
#include <os/availability.h>
#import <Virtualization/VZNetworkDeviceAttachment.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZNetworkDevice : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (strong, nullable) VZNetworkDeviceAttachment *attachment;
@end

#ifdef __cplusplus
}
#endif
