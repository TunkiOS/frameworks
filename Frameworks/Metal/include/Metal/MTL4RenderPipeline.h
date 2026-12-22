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

enum MTL4LogicalToPhysicalColorAttachmentMappingState : NSInteger {
    MTL4LogicalToPhysicalColorAttachmentMappingStateIdentity = 0,
    MTL4LogicalToPhysicalColorAttachmentMappingStateInherited = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4RenderPipelineColorAttachmentDescriptor : NSObject <NSCopying>
@property (nonatomic) MTLPixelFormat pixelFormat;
@property (nonatomic) MTL4BlendState blendingState;
@property (nonatomic) MTLBlendFactor sourceRGBBlendFactor;
@property (nonatomic) MTLBlendFactor destinationRGBBlendFactor;
@property (nonatomic) MTLBlendOperation rgbBlendOperation;
@property (nonatomic) MTLBlendFactor sourceAlphaBlendFactor;
@property (nonatomic) MTLBlendFactor destinationAlphaBlendFactor;
@property (nonatomic) MTLBlendOperation alphaBlendOperation;
@property (nonatomic) MTLColorWriteMask writeMask;
- (void)reset;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4RenderPipelineColorAttachmentDescriptorArray : NSObject <NSCopying>
- (nonnull MTL4RenderPipelineColorAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
- (void)setObject:(nullable MTL4RenderPipelineColorAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
- (void)reset;
@end

@class MTLVertexDescriptor;

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4RenderPipelineBinaryFunctionsDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *vertexAdditionalBinaryFunctions;
@property (copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *fragmentAdditionalBinaryFunctions;
@property (copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *tileAdditionalBinaryFunctions;
@property (copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *objectAdditionalBinaryFunctions;
@property (copy, nonatomic, nullable) NSArray<id<MTL4BinaryFunction>> *meshAdditionalBinaryFunctions;
- (void)reset;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4RenderPipelineDescriptor : MTL4PipelineDescriptor
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *vertexFunctionDescriptor;
@property (readwrite, copy, nonatomic, nullable) MTL4FunctionDescriptor *fragmentFunctionDescriptor;
@property (copy, nonatomic, nullable) MTLVertexDescriptor *vertexDescriptor;
@property (readwrite, nonatomic) NSUInteger rasterSampleCount;
@property (readwrite, nonatomic) MTL4AlphaToCoverageState alphaToCoverageState;
@property (readwrite, nonatomic) MTL4AlphaToOneState alphaToOneState;
@property (getter=isRasterizationEnabled, readwrite, nonatomic) BOOL rasterizationEnabled;
@property (readwrite, nonatomic) NSUInteger maxVertexAmplificationCount;
@property (readonly) MTL4RenderPipelineColorAttachmentDescriptorArray * _Nonnull colorAttachments;
@property (readwrite, nonatomic) MTLPrimitiveTopologyClass inputPrimitiveTopology;
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *vertexStaticLinkingDescriptor;
@property (copy, nonatomic, null_resettable) MTL4StaticLinkingDescriptor *fragmentStaticLinkingDescriptor;
@property (readwrite, nonatomic) BOOL supportVertexBinaryLinking;
@property (readwrite, nonatomic) BOOL supportFragmentBinaryLinking;
@property (readwrite, nonatomic) MTL4LogicalToPhysicalColorAttachmentMappingState colorAttachmentMappingState;
@property (readwrite, nonatomic) MTL4IndirectCommandBufferSupportState supportIndirectCommandBuffers;
- (void)reset;
@end

#ifdef __cplusplus
}
#endif
