#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>
#import <Metal/MTLRenderCommandEncoder.h>
#import <Metal/MTLRenderPass.h>
#import <Metal/MTLPixelFormat.h>
#import <Metal/MTLArgument.h>
#import <Metal/MTLFunctionConstantValues.h>
#import <Metal/MTLPipeline.h>
#import <Metal/MTLAllocation.h>
#import <Metal/MTLLinkedFunctions.h>
#import <Metal/MTLFunctionHandle.h>

@class MTLVertexDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLBlendFactor : NSUInteger;
typedef enum MTLBlendFactor MTLBlendFactor;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLBlendFactor : NSUInteger {
    MTLBlendFactorZero = 0,
    MTLBlendFactorOne = 1,
    MTLBlendFactorSourceColor = 2,
    MTLBlendFactorOneMinusSourceColor = 3,
    MTLBlendFactorSourceAlpha = 4,
    MTLBlendFactorOneMinusSourceAlpha = 5,
    MTLBlendFactorDestinationColor = 6,
    MTLBlendFactorOneMinusDestinationColor = 7,
    MTLBlendFactorDestinationAlpha = 8,
    MTLBlendFactorOneMinusDestinationAlpha = 9,
    MTLBlendFactorSourceAlphaSaturated = 10,
    MTLBlendFactorBlendColor = 11,
    MTLBlendFactorOneMinusBlendColor = 12,
    MTLBlendFactorBlendAlpha = 13,
    MTLBlendFactorOneMinusBlendAlpha = 14,
    MTLBlendFactorSource1Color API_AVAILABLE(macos(10.12), ios(11.0)) = 15,
    MTLBlendFactorOneMinusSource1Color API_AVAILABLE(macos(10.12), ios(11.0)) = 16,
    MTLBlendFactorSource1Alpha API_AVAILABLE(macos(10.12), ios(11.0)) = 17,
    MTLBlendFactorOneMinusSource1Alpha API_AVAILABLE(macos(10.12), ios(11.0)) = 18,
    MTLBlendFactorUnspecialized API_AVAILABLE(macos(26.0), ios(26.0)) = 19
};
enum __attribute__((enum_extensibility(open))) MTLBlendOperation : NSUInteger;
typedef enum MTLBlendOperation MTLBlendOperation;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLBlendOperation : NSUInteger {
    MTLBlendOperationAdd = 0,
    MTLBlendOperationSubtract = 1,
    MTLBlendOperationReverseSubtract = 2,
    MTLBlendOperationMin = 3,
    MTLBlendOperationMax = 4,
    MTLBlendOperationUnspecialized API_AVAILABLE(macos(26.0), ios(26.0)) = 5
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLColorWriteMask : NSUInteger;
typedef enum MTLColorWriteMask MTLColorWriteMask;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLColorWriteMask : NSUInteger {
    MTLColorWriteMaskNone = 0,
    MTLColorWriteMaskRed = 1 << 3,
    MTLColorWriteMaskGreen = 1 << 2,
    MTLColorWriteMaskBlue = 1 << 1,
    MTLColorWriteMaskAlpha = 1 << 0,
    MTLColorWriteMaskAll = 15,
    MTLColorWriteMaskUnspecialized API_AVAILABLE(macos(26.0), ios(26.0)) = 16
};
enum __attribute__((enum_extensibility(open))) MTLPrimitiveTopologyClass : NSUInteger;
typedef enum MTLPrimitiveTopologyClass MTLPrimitiveTopologyClass;

enum API_AVAILABLE(macos(10.11), ios(12.0)) MTLPrimitiveTopologyClass : NSUInteger {
    MTLPrimitiveTopologyClassUnspecified = 0,
    MTLPrimitiveTopologyClassPoint = 1,
    MTLPrimitiveTopologyClassLine = 2,
    MTLPrimitiveTopologyClassTriangle = 3
};
enum __attribute__((enum_extensibility(open))) MTLTessellationPartitionMode : NSUInteger;
typedef enum MTLTessellationPartitionMode MTLTessellationPartitionMode;

enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLTessellationPartitionMode : NSUInteger {
    MTLTessellationPartitionModePow2 = 0,
    MTLTessellationPartitionModeInteger = 1,
    MTLTessellationPartitionModeFractionalOdd = 2,
    MTLTessellationPartitionModeFractionalEven = 3
};
enum __attribute__((enum_extensibility(open))) MTLTessellationFactorStepFunction : NSUInteger;
typedef enum MTLTessellationFactorStepFunction MTLTessellationFactorStepFunction;

enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLTessellationFactorStepFunction : NSUInteger {
    MTLTessellationFactorStepFunctionConstant = 0,
    MTLTessellationFactorStepFunctionPerPatch = 1,
    MTLTessellationFactorStepFunctionPerInstance = 2,
    MTLTessellationFactorStepFunctionPerPatchAndPerInstance = 3
};
enum __attribute__((enum_extensibility(open))) MTLTessellationFactorFormat : NSUInteger;
typedef enum MTLTessellationFactorFormat MTLTessellationFactorFormat;

enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLTessellationFactorFormat : NSUInteger {
    MTLTessellationFactorFormatHalf = 0
};
enum __attribute__((enum_extensibility(open))) MTLTessellationControlPointIndexType : NSUInteger;
typedef enum MTLTessellationControlPointIndexType MTLTessellationControlPointIndexType;

enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLTessellationControlPointIndexType : NSUInteger {
    MTLTessellationControlPointIndexTypeNone = 0,
    MTLTessellationControlPointIndexTypeUInt16 = 1,
    MTLTessellationControlPointIndexTypeUInt32 = 2
};
@class MTLRenderPipelineColorAttachmentDescriptorArray;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPipelineColorAttachmentDescriptor : NSObject <NSCopying>
@property (nonatomic) MTLPixelFormat pixelFormat;
@property (getter=isBlendingEnabled, nonatomic) BOOL blendingEnabled;
@property (nonatomic) MTLBlendFactor sourceRGBBlendFactor;
@property (nonatomic) MTLBlendFactor destinationRGBBlendFactor;
@property (nonatomic) MTLBlendOperation rgbBlendOperation;
@property (nonatomic) MTLBlendFactor sourceAlphaBlendFactor;
@property (nonatomic) MTLBlendFactor destinationAlphaBlendFactor;
@property (nonatomic) MTLBlendOperation alphaBlendOperation;
@property (nonatomic) MTLColorWriteMask writeMask;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLLogicalToPhysicalColorAttachmentMap : NSObject <NSCopying>
- (void)setPhysicalIndex:(NSUInteger)physicalIndex forLogicalIndex:(NSUInteger)logicalIndex;
- (NSUInteger)getPhysicalIndexForLogicalIndex:(NSUInteger)logicalIndex;
- (void)reset;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPipelineReflection : NSObject
@property (readonly, nonnull) NSArray<id<MTLBinding>> *vertexBindings API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly, nonnull) NSArray<id<MTLBinding>> *fragmentBindings API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly, nonnull) NSArray<id<MTLBinding>> *tileBindings API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly, nonnull) NSArray<id<MTLBinding>> *objectBindings API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly, nonnull) NSArray<id<MTLBinding>> *meshBindings API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly, nullable) NSArray<MTLArgument *> *vertexArguments API_DEPRECATED("No longer supported.", ios(8.0, 16.0), macos(10.11, 13.0));
@property (readonly, nullable) NSArray<MTLArgument *> *fragmentArguments API_DEPRECATED("No longer supported.", ios(8.0, 16.0), macos(10.11, 13.0));
@property (readonly, nullable) NSArray<MTLArgument *> *tileArguments API_DEPRECATED("No longer supported.", ios(11.0, 16.0), macCatalyst(14.0, 16.0), macos(11.0, 13.0), tvos(14.5, 16.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPipelineDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *label;
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> vertexFunction;
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> fragmentFunction;
@property (copy, nonatomic, nullable) MTLVertexDescriptor *vertexDescriptor;
@property (readwrite, nonatomic) NSUInteger sampleCount API_DEPRECATED("No longer supported.", ios(8.0, 16.0), macos(10.11, 13.0));
@property (readwrite, nonatomic) NSUInteger rasterSampleCount;
@property (getter=isAlphaToCoverageEnabled, readwrite, nonatomic) BOOL alphaToCoverageEnabled;
@property (getter=isAlphaToOneEnabled, readwrite, nonatomic) BOOL alphaToOneEnabled;
@property (getter=isRasterizationEnabled, readwrite, nonatomic) BOOL rasterizationEnabled;
@property (readwrite, nonatomic) NSUInteger maxVertexAmplificationCount API_AVAILABLE(ios(13.0), macCatalyst(13.4), macos(10.15.4), tvos(16.0));
@property (readonly) MTLRenderPipelineColorAttachmentDescriptorArray * _Nonnull colorAttachments;
@property (nonatomic) MTLPixelFormat depthAttachmentPixelFormat;
@property (nonatomic) MTLPixelFormat stencilAttachmentPixelFormat;
@property (readwrite, nonatomic) MTLPrimitiveTopologyClass inputPrimitiveTopology API_AVAILABLE(ios(12.0), macos(10.11), tvos(14.5));
@property (readwrite, nonatomic) MTLTessellationPartitionMode tessellationPartitionMode API_AVAILABLE(ios(10.0), macos(10.12));
@property (readwrite, nonatomic) NSUInteger maxTessellationFactor API_AVAILABLE(ios(10.0), macos(10.12));
@property (getter=isTessellationFactorScaleEnabled, readwrite, nonatomic) BOOL tessellationFactorScaleEnabled API_AVAILABLE(ios(10.0), macos(10.12));
@property (readwrite, nonatomic) MTLTessellationFactorFormat tessellationFactorFormat API_AVAILABLE(ios(10.0), macos(10.12));
@property (readwrite, nonatomic) MTLTessellationControlPointIndexType tessellationControlPointIndexType API_AVAILABLE(ios(10.0), macos(10.12));
@property (readwrite, nonatomic) MTLTessellationFactorStepFunction tessellationFactorStepFunction API_AVAILABLE(ios(10.0), macos(10.12));
@property (readwrite, nonatomic) MTLWinding tessellationOutputWindingOrder API_AVAILABLE(ios(10.0), macos(10.12));
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull vertexBuffers API_AVAILABLE(ios(11.0), macos(10.13));
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull fragmentBuffers API_AVAILABLE(ios(11.0), macos(10.13));
@property (readwrite, nonatomic) BOOL supportIndirectCommandBuffers API_AVAILABLE(ios(12.0), macos(10.14));
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(14.0), macos(11.0));
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLDynamicLibrary>> *vertexPreloadedLibraries API_AVAILABLE(ios(15.0), macos(12.0));
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLDynamicLibrary>> *fragmentPreloadedLibraries API_AVAILABLE(ios(15.0), macos(12.0));
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *vertexLinkedFunctions API_AVAILABLE(ios(15.0), macos(12.0));
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *fragmentLinkedFunctions API_AVAILABLE(ios(15.0), macos(12.0));
@property (readwrite, nonatomic) BOOL supportAddingVertexBinaryFunctions API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (readwrite, nonatomic) BOOL supportAddingFragmentBinaryFunctions API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (readwrite, nonatomic) NSUInteger maxVertexCallStackDepth API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (readwrite, nonatomic) NSUInteger maxFragmentCallStackDepth API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
- (void)reset;
@property (readwrite, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0))
@interface MTLRenderPipelineFunctionsDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSArray<id<MTLFunction>> *vertexAdditionalBinaryFunctions;
@property (copy, nonatomic, nullable) NSArray<id<MTLFunction>> *fragmentAdditionalBinaryFunctions;
@property (copy, nonatomic, nullable) NSArray<id<MTLFunction>> *tileAdditionalBinaryFunctions;
@end

@class MTL4RenderPipelineBinaryFunctionsDescriptor;
@class MTL4PipelineDescriptor;

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLRenderPipelineState <MTLAllocation, NSObject>
@property (readonly, nullable) NSString *label;
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly, nullable) MTLRenderPipelineReflection *reflection API_AVAILABLE(ios(26.0), macos(26.0));
- (nullable id<MTLFunctionHandle>)functionHandleWithName:(nonnull NSString *)name stage:(MTLRenderStages)stage API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTLFunctionHandle>)functionHandleWithBinaryFunction:(nonnull id<MTL4BinaryFunction>)function stage:(MTLRenderStages)stage API_AVAILABLE(macos(26.0), ios(26.0));
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithBinaryFunctions:(nonnull MTL4RenderPipelineBinaryFunctionsDescriptor *)binaryFunctionsDescriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
- (nonnull MTL4PipelineDescriptor *)newRenderPipelineDescriptorForSpecialization API_AVAILABLE(macos(26.0), ios(26.0));
@property (readonly) NSUInteger maxTotalThreadsPerThreadgroup API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
@property (readonly) BOOL threadgroupSizeMatchesTileSize API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
@property (readonly) NSUInteger imageblockSampleLength API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
- (NSUInteger)imageblockMemoryLengthForDimensions:(MTLSize)imageblockDimensions API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
@property (readonly) BOOL supportIndirectCommandBuffers API_AVAILABLE(ios(12.0), macos(10.14));
@property (readonly) NSUInteger maxTotalThreadsPerObjectThreadgroup API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly) NSUInteger maxTotalThreadsPerMeshThreadgroup API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly) NSUInteger objectThreadExecutionWidth API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly) NSUInteger meshThreadExecutionWidth API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly) NSUInteger maxTotalThreadgroupsPerMeshGrid API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
- (nullable id<MTLFunctionHandle>)functionHandleWithFunction:(nonnull id<MTLFunction>)function stage:(MTLRenderStages)stage API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (nullable id<MTLVisibleFunctionTable>)newVisibleFunctionTableWithDescriptor:(MTLVisibleFunctionTableDescriptor * _Nonnull)descriptor stage:(MTLRenderStages)stage API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (nullable id<MTLIntersectionFunctionTable>)newIntersectionFunctionTableWithDescriptor:(MTLIntersectionFunctionTableDescriptor * _Nonnull)descriptor stage:(MTLRenderStages)stage API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithAdditionalBinaryFunctions:(nonnull MTLRenderPipelineFunctionsDescriptor *)additionalBinaryFunctions error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
@property (readonly, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
@property (readonly) MTLSize requiredThreadsPerTileThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
@property (readonly) MTLSize requiredThreadsPerObjectThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
@property (readonly) MTLSize requiredThreadsPerMeshThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPipelineColorAttachmentDescriptorArray : NSObject
- (nonnull MTLRenderPipelineColorAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
- (void)setObject:(nullable MTLRenderPipelineColorAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5))
@interface MTLTileRenderPipelineColorAttachmentDescriptor : NSObject <NSCopying>
@property (nonatomic) MTLPixelFormat pixelFormat;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5))
@interface MTLTileRenderPipelineColorAttachmentDescriptorArray : NSObject
- (nonnull MTLTileRenderPipelineColorAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
- (void)setObject:(nonnull MTLTileRenderPipelineColorAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5))
@interface MTLTileRenderPipelineDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *label;
@property (readwrite, nonatomic, strong) id<MTLFunction> _Nonnull tileFunction;
@property (readwrite, nonatomic) NSUInteger rasterSampleCount;
@property (readonly) MTLTileRenderPipelineColorAttachmentDescriptorArray * _Nonnull colorAttachments;
@property (readwrite, nonatomic) BOOL threadgroupSizeMatchesTileSize;
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull tileBuffers API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0));
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerThreadgroup API_AVAILABLE(ios(12.0), macos(10.15));
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(14.0), macos(11.0));
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLDynamicLibrary>> *preloadedLibraries API_AVAILABLE(ios(15.0), macos(12.0));
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *linkedFunctions API_AVAILABLE(ios(15.0), macos(12.0));
@property (readwrite, nonatomic) BOOL supportAddingBinaryFunctions API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
@property (readwrite, nonatomic) NSUInteger maxCallStackDepth API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
- (void)reset;
@property (readwrite, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
@property (readwrite, nonatomic) MTLSize requiredThreadsPerThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0))
@interface MTLMeshRenderPipelineDescriptor : NSObject <NSCopying>
@property (copy, nonatomic, nullable) NSString *label;
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> objectFunction;
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> meshFunction;
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> fragmentFunction;
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerObjectThreadgroup;
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerMeshThreadgroup;
@property (readwrite, nonatomic) BOOL objectThreadgroupSizeIsMultipleOfThreadExecutionWidth;
@property (readwrite, nonatomic) BOOL meshThreadgroupSizeIsMultipleOfThreadExecutionWidth;
@property (readwrite, nonatomic) NSUInteger payloadMemoryLength;
@property (readwrite, nonatomic) NSUInteger maxTotalThreadgroupsPerMeshGrid;
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull objectBuffers;
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull meshBuffers;
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull fragmentBuffers;
@property (readwrite, nonatomic) NSUInteger rasterSampleCount;
@property (getter=isAlphaToCoverageEnabled, readwrite, nonatomic) BOOL alphaToCoverageEnabled;
@property (getter=isAlphaToOneEnabled, readwrite, nonatomic) BOOL alphaToOneEnabled;
@property (getter=isRasterizationEnabled, readwrite, nonatomic) BOOL rasterizationEnabled;
@property (readwrite, nonatomic) NSUInteger maxVertexAmplificationCount;
@property (readonly) MTLRenderPipelineColorAttachmentDescriptorArray * _Nonnull colorAttachments;
@property (nonatomic) MTLPixelFormat depthAttachmentPixelFormat;
@property (nonatomic) MTLPixelFormat stencilAttachmentPixelFormat;
@property (readwrite, nonatomic) BOOL supportIndirectCommandBuffers API_AVAILABLE(ios(17.0), macos(14.0), tvos(18.1), visionos(2.1));
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(18.0), macos(15.0));
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *objectLinkedFunctions API_AVAILABLE(ios(17.0), macos(14.0));
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *meshLinkedFunctions API_AVAILABLE(ios(17.0), macos(14.0));
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *fragmentLinkedFunctions API_AVAILABLE(ios(17.0), macos(14.0));
- (void)reset;
@property (readwrite, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
@property (readwrite, nonatomic) MTLSize requiredThreadsPerObjectThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
@property (readwrite, nonatomic) MTLSize requiredThreadsPerMeshThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
@end

#ifdef __cplusplus
}
#endif
