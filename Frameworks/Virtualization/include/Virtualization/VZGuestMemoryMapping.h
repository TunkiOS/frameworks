#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZGuestMemoryMapping : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly) void * _Nonnull mutableBytes;
@property (readonly) uint64_t physicalAddress;
@property (readonly) NSUInteger length;
@end

#ifdef __cplusplus
}
#endif
