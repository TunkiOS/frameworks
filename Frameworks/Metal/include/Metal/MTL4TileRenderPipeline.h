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

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4TileRenderPipelineDescriptor : MTL4PipelineDescriptor
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *tileFunctionDescriptor;
@property (readwrite, nonatomic) NSUInteger rasterSampleCount;
@property (readonly) MTLTileRenderPipelineColorAttachmentDescriptorArray * _Nonnull colorAttachments;
@property (readwrite, nonatomic) BOOL threadgroupSizeMatchesTileSize;
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerThreadgroup;
@property (readwrite, nonatomic) MTLSize requiredThreadsPerThreadgroup;
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *staticLinkingDescriptor;
@property (readwrite, nonatomic) BOOL supportBinaryLinking;
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
