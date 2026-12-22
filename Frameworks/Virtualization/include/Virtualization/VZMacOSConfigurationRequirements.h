#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#import <Virtualization/VZDefines.h>

@class VZMacHardwareModel;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZMacOSConfigurationRequirements : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy) VZMacHardwareModel * _Nonnull hardwareModel;
@property (readonly) NSUInteger minimumSupportedCPUCount;
@property (readonly) uint64_t minimumSupportedMemorySize;
@end

#endif

#ifdef __cplusplus
}
#endif
