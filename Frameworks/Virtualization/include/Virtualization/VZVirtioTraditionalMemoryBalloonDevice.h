#pragma once
#include <os/availability.h>
#import <Virtualization/VZMemoryBalloonDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZVirtioTraditionalMemoryBalloonDevice : VZMemoryBalloonDevice
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readwrite) uint64_t targetVirtualMachineMemorySize;
@end

#ifdef __cplusplus
}
#endif
