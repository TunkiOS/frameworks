#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZVirtioSharedMemoryRegionConfiguration : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithRegionID:(uint8_t)regionID size:(uint64_t)size __attribute__((objc_designated_initializer));
@property (readonly) uint8_t regionID;
@property (readonly) uint64_t size;
@end

#ifdef __cplusplus
}
#endif
