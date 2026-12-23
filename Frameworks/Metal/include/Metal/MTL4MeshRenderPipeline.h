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

/// For the newer commands: describes a mesh render pipeline.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4MeshRenderPipelineDescriptor : MTL4PipelineDescriptor
/// The object function descriptor.
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *objectFunctionDescriptor;
/// The mesh function descriptor.
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *meshFunctionDescriptor;
/// The fragment function descriptor.
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *fragmentFunctionDescriptor;
/// The most there can be: total threads per object threadgroup.
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerObjectThreadgroup;
/// The most there can be: total threads per mesh threadgroup.
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerMeshThreadgroup;
/// How many it has to be: threads per object threadgroup.
@property (readwrite, nonatomic) MTLSize requiredThreadsPerObjectThreadgroup;
/// How many it has to be: threads per mesh threadgroup.
@property (readwrite, nonatomic) MTLSize requiredThreadsPerMeshThreadgroup;
/// Whether this is so: object threadgroup size is multiple of thread execution width.
@property (readwrite, nonatomic) BOOL objectThreadgroupSizeIsMultipleOfThreadExecutionWidth;
/// Whether this is so: mesh threadgroup size is multiple of thread execution width.
@property (readwrite, nonatomic) BOOL meshThreadgroupSizeIsMultipleOfThreadExecutionWidth;
/// The payload memory length.
@property (readwrite, nonatomic) NSUInteger payloadMemoryLength;
/// The most there can be: total threadgroups per mesh grid.
@property (readwrite, nonatomic) NSUInteger maxTotalThreadgroupsPerMeshGrid;
/// How many there are: raster sample.
@property (readwrite, nonatomic) NSUInteger rasterSampleCount;
/// The alpha to coverage state.
@property (readwrite, nonatomic) MTL4AlphaToCoverageState alphaToCoverageState;
/// The alpha to one state.
@property (readwrite, nonatomic) MTL4AlphaToOneState alphaToOneState;
/// Whether this is on: rasterization.
@property (getter=isRasterizationEnabled, readwrite, nonatomic) BOOL rasterizationEnabled;
/// The most there can be: vertex amplification count.
@property (readwrite, nonatomic) NSUInteger maxVertexAmplificationCount;
/// The color attachments.
@property (readonly) MTL4RenderPipelineColorAttachmentDescriptorArray * _Nonnull colorAttachments;
/// The object static linking descriptor.
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *objectStaticLinkingDescriptor;
/// The mesh static linking descriptor.
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *meshStaticLinkingDescriptor;
/// The fragment static linking descriptor.
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *fragmentStaticLinkingDescriptor;
/// Whether it can do this: object binary linking.
@property (readwrite, nonatomic) BOOL supportObjectBinaryLinking;
/// Whether it can do this: mesh binary linking.
@property (readwrite, nonatomic) BOOL supportMeshBinaryLinking;
/// Whether it can do this: fragment binary linking.
@property (readwrite, nonatomic) BOOL supportFragmentBinaryLinking;
/// The color attachment mapping state.
@property (readwrite, nonatomic) MTL4LogicalToPhysicalColorAttachmentMappingState colorAttachmentMappingState;
/// Whether it can do this: indirect command buffers.
@property (readwrite, nonatomic) MTL4IndirectCommandBufferSupportState supportIndirectCommandBuffers;
/// Makes everything as it was at first.
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
