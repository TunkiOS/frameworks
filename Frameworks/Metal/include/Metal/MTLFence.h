#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(10.13))
@protocol MTLFence <NSObject>
@property (readonly, nonnull) id<MTLDevice> device;
@property (copy, atomic, nullable) NSString *label;
@end

#ifdef __cplusplus
}
#endif
