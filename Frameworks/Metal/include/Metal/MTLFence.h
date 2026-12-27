#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Keeps passes in order.
API_AVAILABLE(ios(10.0), macos(10.13))
NS_SWIFT_SENDABLE
@protocol MTLFence <NSObject>
/// The device it belongs to.
@property (readonly, nonnull) id<MTLDevice> device;
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
@end

#ifdef __cplusplus
}
#endif
