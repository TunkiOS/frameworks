#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Foundation/Foundation.h>
#import <Metal/MTL4PipelineState.h>
#import <Metal/MTLFunctionHandle.h>
#import <Metal/MTLRenderPipeline.h>
#import <Metal/MTLTypes.h>

@class MTL4FunctionDescriptor;
@protocol MTL4BinaryFunction;
@class MTL4StaticLinkingDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTL4LogicalToPhysicalColorAttachmentMappingState : NSInteger;
typedef enum MTL4LogicalToPhysicalColorAttachmentMappingState MTL4LogicalToPhysicalColorAttachmentMappingState API_AVAILABLE(macos(26.0), ios(26.0));

/// For the newer commands: logical to physical color attachment mapping state.
enum MTL4LogicalToPhysicalColorAttachmentMappingState : NSInteger {
    /// Identity.
    MTL4LogicalToPhysicalColorAttachmentMappingStateIdentity = 0,
    /// Inherited.
    MTL4LogicalToPhysicalColorAttachmentMappingStateInherited = 1
};

/// For the newer commands: describes a render pipeline color attachment.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4RenderPipelineColorAttachmentDescriptor : NSObject <NSCopying>
/// The pixel format.
@property (nonatomic) MTLPixelFormat pixelFormat;
/// The blending state.
@property (nonatomic) MTL4BlendState blendingState;
/// The source RGB blend factor.
@property (nonatomic) MTLBlendFactor sourceRGBBlendFactor;
/// The destination RGB blend factor.
@property (nonatomic) MTLBlendFactor destinationRGBBlendFactor;
/// The rgb blend operation.
@property (nonatomic) MTLBlendOperation rgbBlendOperation;
/// The source alpha blend factor.
@property (nonatomic) MTLBlendFactor sourceAlphaBlendFactor;
/// The destination alpha blend factor.
@property (nonatomic) MTLBlendFactor destinationAlphaBlendFactor;
/// The alpha blend operation.
@property (nonatomic) MTLBlendOperation alphaBlendOperation;
/// The write mask.
@property (nonatomic) MTLColorWriteMask writeMask;
/// Makes everything as it was at first.
- (void)reset;
@end

/// For the newer commands: descriptions of render pipeline color attachment, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4RenderPipelineColorAttachmentDescriptorArray : NSObject <NSCopying>
/// The one at an index.
- (nonnull MTL4RenderPipelineColorAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
/// Sets the one at an index.
- (void)setObject:(nullable MTL4RenderPipelineColorAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
/// Makes everything as it was at first.
- (void)reset;
@end

@class MTLVertexDescriptor;

/// For the newer commands: describes a render pipeline binary functions.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4RenderPipelineBinaryFunctionsDescriptor : NSObject <NSCopying>
/// The vertex additional binary functions.
@property (copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *vertexAdditionalBinaryFunctions;
/// The fragment additional binary functions.
@property (copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *fragmentAdditionalBinaryFunctions;
/// The tile additional binary functions.
@property (copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *tileAdditionalBinaryFunctions;
/// The object additional binary functions.
@property (copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *objectAdditionalBinaryFunctions;
/// The mesh additional binary functions.
@property (copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *meshAdditionalBinaryFunctions;
/// Makes everything as it was at first.
- (void)reset;
@end

/// For the newer commands: describes a render pipeline.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4RenderPipelineDescriptor : MTL4PipelineDescriptor
/// The vertex function descriptor.
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *vertexFunctionDescriptor;
/// The fragment function descriptor.
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *fragmentFunctionDescriptor;
/// The vertex descriptor.
@property (copy, nonatomic, nullable) MTLVertexDescriptor *vertexDescriptor;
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
/// The input primitive topology.
@property (readwrite, nonatomic) MTLPrimitiveTopologyClass inputPrimitiveTopology;
/// The vertex static linking descriptor.
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *vertexStaticLinkingDescriptor;
/// The fragment static linking descriptor.
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *fragmentStaticLinkingDescriptor;
/// Whether it can do this: vertex binary linking.
@property (readwrite, nonatomic) BOOL supportVertexBinaryLinking;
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
