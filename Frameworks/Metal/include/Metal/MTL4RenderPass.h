#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLRenderPass.h>

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: describes a render pass.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4RenderPassDescriptor : NSObject <NSCopying>
/// The color attachments.
@property (readonly) MTLRenderPassColorAttachmentDescriptorArray * _Nonnull colorAttachments;
/// The depth attachment.
@property (copy, nonatomic, null_resettable) MTLRenderPassDepthAttachmentDescriptor *depthAttachment;
/// The stencil attachment.
@property (copy, nonatomic, null_resettable) MTLRenderPassStencilAttachmentDescriptor *stencilAttachment;
/// The render target array length.
@property (nonatomic) NSUInteger renderTargetArrayLength;
/// The imageblock sample length.
@property (nonatomic) NSUInteger imageblockSampleLength;
/// The threadgroup memory length.
@property (nonatomic) NSUInteger threadgroupMemoryLength;
/// The tile width.
@property (nonatomic) NSUInteger tileWidth;
/// The tile height.
@property (nonatomic) NSUInteger tileHeight;
/// How many there are: default raster sample.
@property (nonatomic) NSUInteger defaultRasterSampleCount;
/// The render target width.
@property (nonatomic) NSUInteger renderTargetWidth;
/// The render target height.
@property (nonatomic) NSUInteger renderTargetHeight;
/// The rasterization rate map.
@property (nonatomic, strong, nullable) id<MTLRasterizationRateMap> rasterizationRateMap;
/// The visibility result buffer.
@property (nonatomic, strong, nullable) id<MTLBuffer> visibilityResultBuffer;
/// The visibility result type.
@property (nonatomic) MTLVisibilityResultType visibilityResultType;
/// Where in a pixel the samples are.
- (void)setSamplePositions:(const MTLSamplePosition * _Nullable)positions count:(NSUInteger)count;
/// Where in a pixel the samples are.
- (NSUInteger)getSamplePositions:(MTLSamplePosition * _Nullable)positions count:(NSUInteger)count;
/// Whether it can do this: color attachment mapping.
@property (nonatomic) BOOL supportColorAttachmentMapping;
@end

#ifdef __cplusplus
}
#endif
