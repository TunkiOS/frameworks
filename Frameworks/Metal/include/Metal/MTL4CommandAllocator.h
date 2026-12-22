#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: describes a command allocator.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CommandAllocatorDescriptor : NSObject <NSCopying>
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
@end

/// For the newer commands: command allocator.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CommandAllocator <NSObject>
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// A name for looking at later.
@property (readonly, nullable) NSString *label;
/// How many bytes it takes.
- (uint64_t)allocatedSize;
/// Makes everything as it was at first.
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
