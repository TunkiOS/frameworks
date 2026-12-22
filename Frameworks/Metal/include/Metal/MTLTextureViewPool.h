#pragma once
#include <os/availability.h>
#import <Metal/MTLResourceViewPool.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTLTextureViewPool <MTLResourceViewPool>
- (MTLResourceID)setTextureView:(nonnull id<MTLTexture>)texture atIndex:(NSUInteger)index;
- (MTLResourceID)setTextureView:(nonnull id<MTLTexture>)texture descriptor:(nonnull MTLTextureViewDescriptor *)descriptor atIndex:(NSUInteger)index;
- (MTLResourceID)setTextureViewFromBuffer:(nonnull id<MTLBuffer>)buffer descriptor:(nonnull MTLTextureDescriptor *)descriptor offset:(NSUInteger)offset bytesPerRow:(NSUInteger)bytesPerRow atIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif
