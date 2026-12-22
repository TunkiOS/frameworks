#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLResource.h>
#import <Metal/MTLFunctionHandle.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLVisibleFunctionTableDescriptor : NSObject <NSCopying>
+ (nonnull MTLVisibleFunctionTableDescriptor *)visibleFunctionTableDescriptor;
@property (nonatomic) NSUInteger functionCount;
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0))
@protocol MTLVisibleFunctionTable <MTLResource>
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
- (void)setFunction:(nullable id<MTLFunctionHandle>)function atIndex:(NSUInteger)index;
- (void)setFunctions:(id<MTLFunctionHandle> _Nullable const __unsafe_unretained * _Nonnull)functions withRange:(NSRange)range;
@end

#ifdef __cplusplus
}
#endif
