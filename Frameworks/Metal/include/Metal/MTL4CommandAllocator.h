#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CommandAllocatorDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *label;
@end

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CommandAllocator <NSObject>
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly, nullable) NSString *label;
- (uint64_t)allocatedSize;
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
