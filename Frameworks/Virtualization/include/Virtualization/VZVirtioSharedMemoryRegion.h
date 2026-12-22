#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZVirtioSharedMemoryRegion : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly) uint8_t regionID;
@property (readonly) uint64_t size;
- (void)mapMemory:(nonnull void *)memory atOffset:(uint64_t)offset size:(uint64_t)size completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)unmapMemoryAtOffset:(uint64_t)offset size:(uint64_t)size completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
