#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTL4RenderPipeline.h>
#import <Metal/MTLFunctionHandle.h>
#import <Metal/MTLRenderPipeline.h>
#import <Metal/MTLTypes.h>

@class MTL4FunctionDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4MeshRenderPipelineDescriptor : MTL4PipelineDescriptor
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *objectFunctionDescriptor;
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *meshFunctionDescriptor;
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *fragmentFunctionDescriptor;
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerObjectThreadgroup;
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerMeshThreadgroup;
@property (readwrite, nonatomic) MTLSize requiredThreadsPerObjectThreadgroup;
@property (readwrite, nonatomic) MTLSize requiredThreadsPerMeshThreadgroup;
@property (readwrite, nonatomic) BOOL objectThreadgroupSizeIsMultipleOfThreadExecutionWidth;
@property (readwrite, nonatomic) BOOL meshThreadgroupSizeIsMultipleOfThreadExecutionWidth;
@property (readwrite, nonatomic) NSUInteger payloadMemoryLength;
@property (readwrite, nonatomic) NSUInteger maxTotalThreadgroupsPerMeshGrid;
@property (readwrite, nonatomic) NSUInteger rasterSampleCount;
@property (readwrite, nonatomic) MTL4AlphaToCoverageState alphaToCoverageState;
@property (readwrite, nonatomic) MTL4AlphaToOneState alphaToOneState;
@property (getter=isRasterizationEnabled, readwrite, nonatomic) BOOL rasterizationEnabled;
@property (readwrite, nonatomic) NSUInteger maxVertexAmplificationCount;
@property (readonly) MTL4RenderPipelineColorAttachmentDescriptorArray * _Nonnull colorAttachments;
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *objectStaticLinkingDescriptor;
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *meshStaticLinkingDescriptor;
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *fragmentStaticLinkingDescriptor;
@property (readwrite, nonatomic) BOOL supportObjectBinaryLinking;
@property (readwrite, nonatomic) BOOL supportMeshBinaryLinking;
@property (readwrite, nonatomic) BOOL supportFragmentBinaryLinking;
@property (readwrite, nonatomic) MTL4LogicalToPhysicalColorAttachmentMappingState colorAttachmentMappingState;
@property (readwrite, nonatomic) MTL4IndirectCommandBufferSupportState supportIndirectCommandBuffers;
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
