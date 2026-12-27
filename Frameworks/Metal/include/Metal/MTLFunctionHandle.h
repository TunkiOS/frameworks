#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLLibrary.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A function that others can call.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0))
NS_SWIFT_SENDABLE
@protocol MTLFunctionHandle <NSObject>
/// The function type.
@property (readonly) MTLFunctionType functionType;
/// Its name.
@property (readonly, nonnull) NSString *name;
/// The device it belongs to.
@property (readonly, nonnull) id<MTLDevice> device;
/// Its number for shaders.
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(26.0), macos(26.0));
@end

#ifdef __cplusplus
}
#endif

#import <Metal/MTLVisibleFunctionTable.h>
