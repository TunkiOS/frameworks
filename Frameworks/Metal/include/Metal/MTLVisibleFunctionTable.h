#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLResource.h>
#import <Metal/MTLFunctionHandle.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Describes a table of functions.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLVisibleFunctionTableDescriptor : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLVisibleFunctionTableDescriptor *)visibleFunctionTableDescriptor;
/// How many there are: function.
@property (nonatomic) NSUInteger functionCount;
@end

/// Functions that a shader can call, by number.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0))
@protocol MTLVisibleFunctionTable <MTLResource>
/// Its number for shaders.
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
/// Sets the function at an index.
- (void)setFunction:(nullable id<MTLFunctionHandle>)function atIndex:(NSUInteger)index;
/// Sets several functions of the function.
- (void)setFunctions:(id<MTLFunctionHandle> _Nullable const __unsafe_unretained * _Nonnull)functions withRange:(NSRange)range;
@end

#ifdef __cplusplus
}
#endif
