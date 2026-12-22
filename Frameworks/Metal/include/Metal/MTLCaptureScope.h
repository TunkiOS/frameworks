#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

@protocol MTLDevice;
@protocol MTLCommandQueue;
@protocol MTL4CommandQueue;

#ifdef __cplusplus
extern "C" {
#endif

/// From where to where to record.
API_AVAILABLE(ios(11.0), macos(10.13))
@protocol MTLCaptureScope <NSObject>
/// Starts what can be recorded.
- (void)beginScope;
/// Ends what can be recorded.
- (void)endScope;
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// The device it belongs to.
@property (readonly, nonatomic, nonnull) id<MTLDevice> device;
/// The command queue.
@property (readonly, nonatomic, nullable) id<MTLCommandQueue> commandQueue;
/// The mtl4 command queue.
@property (readonly, nonatomic, nullable) id<MTL4CommandQueue> mtl4CommandQueue;
@end

#ifdef __cplusplus
}
#endif
