#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTL4RenderPipeline.h>
#import <Metal/MTLFunctionHandle.h>
#import <Metal/MTLRenderPipeline.h>
#import <Metal/MTLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: describes a tile render pipeline.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4TileRenderPipelineDescriptor : MTL4PipelineDescriptor
/// The tile function descriptor.
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *tileFunctionDescriptor;
/// How many there are: raster sample.
@property (readwrite, nonatomic) NSUInteger rasterSampleCount;
/// The color attachments.
@property (readonly) MTLTileRenderPipelineColorAttachmentDescriptorArray * _Nonnull colorAttachments;
/// Whether this is so: threadgroup size matches tile size.
@property (readwrite, nonatomic) BOOL threadgroupSizeMatchesTileSize;
/// The most there can be: total threads per threadgroup.
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerThreadgroup;
/// How many it has to be: threads per threadgroup.
@property (readwrite, nonatomic) MTLSize requiredThreadsPerThreadgroup;
/// The static linking descriptor.
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *staticLinkingDescriptor;
/// Whether it can do this: binary linking.
@property (readwrite, nonatomic) BOOL supportBinaryLinking;
/// Makes everything as it was at first.
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
