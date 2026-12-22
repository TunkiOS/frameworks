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

API_AVAILABLE(ios(11.0), macos(10.13))
@protocol MTLCaptureScope <NSObject>
- (void)beginScope;
- (void)endScope;
@property (copy, atomic, nullable) NSString *label;
@property (readonly, nonatomic, nonnull) id<MTLDevice> device;
@property (readonly, nonatomic, nullable) id<MTLCommandQueue> commandQueue;
@property (readonly, nonatomic, nullable) id<MTL4CommandQueue> mtl4CommandQueue;
@end

#ifdef __cplusplus
}
#endif
