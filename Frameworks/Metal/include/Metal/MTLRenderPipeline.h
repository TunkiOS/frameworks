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

/// What a color is multiplied by.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLBlendFactor : NSUInteger {
    /// Zero.
    MTLBlendFactorZero = 0,
    /// One.
    MTLBlendFactorOne = 1,
    /// Source color.
    MTLBlendFactorSourceColor = 2,
    /// One minus source color.
    MTLBlendFactorOneMinusSourceColor = 3,
    /// Source alpha.
    MTLBlendFactorSourceAlpha = 4,
    /// One minus source alpha.
    MTLBlendFactorOneMinusSourceAlpha = 5,
    /// Destination color.
    MTLBlendFactorDestinationColor = 6,
    /// One minus destination color.
    MTLBlendFactorOneMinusDestinationColor = 7,
    /// Destination alpha.
    MTLBlendFactorDestinationAlpha = 8,
    /// One minus destination alpha.
    MTLBlendFactorOneMinusDestinationAlpha = 9,
    /// Source alpha saturated.
    MTLBlendFactorSourceAlphaSaturated = 10,
    /// Blend color.
    MTLBlendFactorBlendColor = 11,
    /// One minus blend color.
    MTLBlendFactorOneMinusBlendColor = 12,
    /// Blend alpha.
    MTLBlendFactorBlendAlpha = 13,
    /// One minus blend alpha.
    MTLBlendFactorOneMinusBlendAlpha = 14,
    /// Source1 color.
    MTLBlendFactorSource1Color API_AVAILABLE(macos(10.12), ios(11.0)) = 15,
    /// One minus source1 color.
    MTLBlendFactorOneMinusSource1Color API_AVAILABLE(macos(10.12), ios(11.0)) = 16,
    /// Source1 alpha.
    MTLBlendFactorSource1Alpha API_AVAILABLE(macos(10.12), ios(11.0)) = 17,
    /// One minus source1 alpha.
    MTLBlendFactorOneMinusSource1Alpha API_AVAILABLE(macos(10.12), ios(11.0)) = 18,
    /// It is said later.
    MTLBlendFactorUnspecialized API_AVAILABLE(macos(26.0), ios(26.0)) = 19
};
enum __attribute__((enum_extensibility(open))) MTLBlendOperation : NSUInteger;
typedef enum MTLBlendOperation MTLBlendOperation;

/// How two colors become one.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLBlendOperation : NSUInteger {
    /// Add.
    MTLBlendOperationAdd = 0,
    /// Subtract.
    MTLBlendOperationSubtract = 1,
    /// Reverse subtract.
    MTLBlendOperationReverseSubtract = 2,
    /// Min.
    MTLBlendOperationMin = 3,
    /// Max.
    MTLBlendOperationMax = 4,
    /// It is said later.
    MTLBlendOperationUnspecialized API_AVAILABLE(macos(26.0), ios(26.0)) = 5
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLColorWriteMask : NSUInteger;
typedef enum MTLColorWriteMask MTLColorWriteMask;

/// Which parts of a color are written.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLColorWriteMask : NSUInteger {
    /// Nothing.
    MTLColorWriteMaskNone = 0,
    /// Red.
    MTLColorWriteMaskRed = 1 << 3,
    /// Green.
    MTLColorWriteMaskGreen = 1 << 2,
    /// Blue.
    MTLColorWriteMaskBlue = 1 << 1,
    /// Alpha.
    MTLColorWriteMaskAlpha = 1 << 0,
    /// All.
    MTLColorWriteMaskAll = 15,
    /// It is said later.
    MTLColorWriteMaskUnspecialized API_AVAILABLE(macos(26.0), ios(26.0)) = 16
};
enum __attribute__((enum_extensibility(open))) MTLPrimitiveTopologyClass : NSUInteger;
typedef enum MTLPrimitiveTopologyClass MTLPrimitiveTopologyClass;

/// What vertices make, roughly.
enum API_AVAILABLE(macos(10.11), ios(12.0)) MTLPrimitiveTopologyClass : NSUInteger {
    /// Nothing was said.
    MTLPrimitiveTopologyClassUnspecified = 0,
    /// Point.
    MTLPrimitiveTopologyClassPoint = 1,
    /// Line.
    MTLPrimitiveTopologyClassLine = 2,
    /// Triangle.
    MTLPrimitiveTopologyClassTriangle = 3
};
enum __attribute__((enum_extensibility(open))) MTLTessellationPartitionMode : NSUInteger;
typedef enum MTLTessellationPartitionMode MTLTessellationPartitionMode;

/// How a patch is divided.
enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLTessellationPartitionMode : NSUInteger {
    /// Pow2.
    MTLTessellationPartitionModePow2 = 0,
    /// Integer.
    MTLTessellationPartitionModeInteger = 1,
    /// Fractional odd.
    MTLTessellationPartitionModeFractionalOdd = 2,
    /// Fractional even.
    MTLTessellationPartitionModeFractionalEven = 3
};
enum __attribute__((enum_extensibility(open))) MTLTessellationFactorStepFunction : NSUInteger;
typedef enum MTLTessellationFactorStepFunction MTLTessellationFactorStepFunction;

/// When the next factors are read.
enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLTessellationFactorStepFunction : NSUInteger {
    /// Constant.
    MTLTessellationFactorStepFunctionConstant = 0,
    /// Per patch.
    MTLTessellationFactorStepFunctionPerPatch = 1,
    /// Per instance.
    MTLTessellationFactorStepFunctionPerInstance = 2,
    /// Per patch and per instance.
    MTLTessellationFactorStepFunctionPerPatchAndPerInstance = 3
};
enum __attribute__((enum_extensibility(open))) MTLTessellationFactorFormat : NSUInteger;
typedef enum MTLTessellationFactorFormat MTLTessellationFactorFormat;

/// What the factors are made of.
enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLTessellationFactorFormat : NSUInteger {
    /// Half.
    MTLTessellationFactorFormatHalf = 0
};
enum __attribute__((enum_extensibility(open))) MTLTessellationControlPointIndexType : NSUInteger;
typedef enum MTLTessellationControlPointIndexType MTLTessellationControlPointIndexType;

/// How large the numbers of points are.
enum API_AVAILABLE(macos(10.12), ios(10.0)) MTLTessellationControlPointIndexType : NSUInteger {
    /// Nothing.
    MTLTessellationControlPointIndexTypeNone = 0,
    /// 16 bits without a sign.
    MTLTessellationControlPointIndexTypeUInt16 = 1,
    /// 32 bits without a sign.
    MTLTessellationControlPointIndexTypeUInt32 = 2
};
@class MTLRenderPipelineColorAttachmentDescriptorArray;

/// Describes how colors come into an image.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPipelineColorAttachmentDescriptor : NSObject <NSCopying>
/// The pixel format.
@property (nonatomic) MTLPixelFormat pixelFormat;
/// Whether this is on: blending.
@property (getter=isBlendingEnabled, nonatomic) BOOL blendingEnabled;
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
@end

/// Which image a shader's color goes into.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLLogicalToPhysicalColorAttachmentMap : NSObject <NSCopying>
/// Says which image a color goes into.
- (void)setPhysicalIndex:(NSUInteger)physicalIndex forLogicalIndex:(NSUInteger)logicalIndex;
/// Which image a color goes into.
- (NSUInteger)getPhysicalIndexForLogicalIndex:(NSUInteger)logicalIndex;
/// Makes everything as it was at first.
- (void)reset;
@end

/// The arguments of functions that draw.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPipelineReflection : NSObject
/// The vertex bindings.
@property (readonly, nonnull) NSArray<id<MTLBinding>> *vertexBindings API_AVAILABLE(ios(16.0), macos(13.0));
/// The fragment bindings.
@property (readonly, nonnull) NSArray<id<MTLBinding>> *fragmentBindings API_AVAILABLE(ios(16.0), macos(13.0));
/// The tile bindings.
@property (readonly, nonnull) NSArray<id<MTLBinding>> *tileBindings API_AVAILABLE(ios(16.0), macos(13.0));
/// The object bindings.
@property (readonly, nonnull) NSArray<id<MTLBinding>> *objectBindings API_AVAILABLE(ios(16.0), macos(13.0));
/// The mesh bindings.
@property (readonly, nonnull) NSArray<id<MTLBinding>> *meshBindings API_AVAILABLE(ios(16.0), macos(13.0));
/// The vertex arguments.
@property (readonly, nullable) NSArray<MTLArgument *> *vertexArguments API_DEPRECATED("No longer supported.", ios(8.0, 16.0), macos(10.11, 13.0));
/// The fragment arguments.
@property (readonly, nullable) NSArray<MTLArgument *> *fragmentArguments API_DEPRECATED("No longer supported.", ios(8.0, 16.0), macos(10.11, 13.0));
/// The tile arguments.
@property (readonly, nullable) NSArray<MTLArgument *> *tileArguments API_DEPRECATED("No longer supported.", ios(11.0, 16.0), macCatalyst(14.0, 16.0), macos(11.0, 13.0), tvos(14.5, 16.0));
@end

/// Describes a pipeline that draws.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPipelineDescriptor : NSObject <NSCopying>
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
/// The vertex function.
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> vertexFunction;
/// The fragment function.
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> fragmentFunction;
/// The vertex descriptor.
@property (copy, nonatomic, nullable) MTLVertexDescriptor *vertexDescriptor;
/// How many there are: sample.
@property (readwrite, nonatomic) NSUInteger sampleCount API_DEPRECATED("No longer supported.", ios(8.0, 16.0), macos(10.11, 13.0));
/// How many there are: raster sample.
@property (readwrite, nonatomic) NSUInteger rasterSampleCount;
/// Whether this is on: alpha to coverage.
@property (getter=isAlphaToCoverageEnabled, readwrite, nonatomic) BOOL alphaToCoverageEnabled;
/// Whether this is on: alpha to one.
@property (getter=isAlphaToOneEnabled, readwrite, nonatomic) BOOL alphaToOneEnabled;
/// Whether this is on: rasterization.
@property (getter=isRasterizationEnabled, readwrite, nonatomic) BOOL rasterizationEnabled;
/// The most there can be: vertex amplification count.
@property (readwrite, nonatomic) NSUInteger maxVertexAmplificationCount API_AVAILABLE(ios(13.0), macCatalyst(13.4), macos(10.15.4), tvos(16.0));
/// The color attachments.
@property (readonly) MTLRenderPipelineColorAttachmentDescriptorArray * _Nonnull colorAttachments;
/// The depth attachment pixel format.
@property (nonatomic) MTLPixelFormat depthAttachmentPixelFormat;
/// The stencil attachment pixel format.
@property (nonatomic) MTLPixelFormat stencilAttachmentPixelFormat;
/// The input primitive topology.
@property (readwrite, nonatomic) MTLPrimitiveTopologyClass inputPrimitiveTopology API_AVAILABLE(ios(12.0), macos(10.11), tvos(14.5));
/// The tessellation partition mode.
@property (readwrite, nonatomic) MTLTessellationPartitionMode tessellationPartitionMode API_AVAILABLE(ios(10.0), macos(10.12));
/// The most there can be: tessellation factor.
@property (readwrite, nonatomic) NSUInteger maxTessellationFactor API_AVAILABLE(ios(10.0), macos(10.12));
/// Whether this is on: tessellation factor scale.
@property (getter=isTessellationFactorScaleEnabled, readwrite, nonatomic) BOOL tessellationFactorScaleEnabled API_AVAILABLE(ios(10.0), macos(10.12));
/// The tessellation factor format.
@property (readwrite, nonatomic) MTLTessellationFactorFormat tessellationFactorFormat API_AVAILABLE(ios(10.0), macos(10.12));
/// The tessellation control point index type.
@property (readwrite, nonatomic) MTLTessellationControlPointIndexType tessellationControlPointIndexType API_AVAILABLE(ios(10.0), macos(10.12));
/// The tessellation factor step function.
@property (readwrite, nonatomic) MTLTessellationFactorStepFunction tessellationFactorStepFunction API_AVAILABLE(ios(10.0), macos(10.12));
/// The tessellation output winding order.
@property (readwrite, nonatomic) MTLWinding tessellationOutputWindingOrder API_AVAILABLE(ios(10.0), macos(10.12));
/// The vertex buffers.
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull vertexBuffers API_AVAILABLE(ios(11.0), macos(10.13));
/// The fragment buffers.
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull fragmentBuffers API_AVAILABLE(ios(11.0), macos(10.13));
/// Whether it can do this: indirect command buffers.
@property (readwrite, nonatomic) BOOL supportIndirectCommandBuffers API_AVAILABLE(ios(12.0), macos(10.14));
/// The binary archives.
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(14.0), macos(11.0));
/// The vertex preloaded libraries.
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLDynamicLibrary>> *vertexPreloadedLibraries API_AVAILABLE(ios(15.0), macos(12.0));
/// The fragment preloaded libraries.
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLDynamicLibrary>> *fragmentPreloadedLibraries API_AVAILABLE(ios(15.0), macos(12.0));
/// The vertex linked functions.
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *vertexLinkedFunctions API_AVAILABLE(ios(15.0), macos(12.0));
/// The fragment linked functions.
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *fragmentLinkedFunctions API_AVAILABLE(ios(15.0), macos(12.0));
/// Whether it can do this: adding vertex binary functions.
@property (readwrite, nonatomic) BOOL supportAddingVertexBinaryFunctions API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// Whether it can do this: adding fragment binary functions.
@property (readwrite, nonatomic) BOOL supportAddingFragmentBinaryFunctions API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// The most there can be: vertex call stack depth.
@property (readwrite, nonatomic) NSUInteger maxVertexCallStackDepth API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// The most there can be: fragment call stack depth.
@property (readwrite, nonatomic) NSUInteger maxFragmentCallStackDepth API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// Makes everything as it was at first.
- (void)reset;
/// The shader validation.
@property (readwrite, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
@end

/// More functions for a pipeline that draws.
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0))
@interface MTLRenderPipelineFunctionsDescriptor : NSObject <NSCopying>
/// The vertex additional binary functions.
@property (copy, nonatomic, nullable) NSArray<id<MTLFunction>> *vertexAdditionalBinaryFunctions;
/// The fragment additional binary functions.
@property (copy, nonatomic, nullable) NSArray<id<MTLFunction>> *fragmentAdditionalBinaryFunctions;
/// The tile additional binary functions.
@property (copy, nonatomic, nullable) NSArray<id<MTLFunction>> *tileAdditionalBinaryFunctions;
@end

@class MTL4RenderPipelineBinaryFunctionsDescriptor;
@class MTL4PipelineDescriptor;

/// Functions that draw, ready to run.
API_AVAILABLE(ios(8.0), macos(10.11))
NS_SWIFT_SENDABLE
@protocol MTLRenderPipelineState <MTLAllocation, NSObject>
/// A name for looking at later.
@property (readonly, nullable) NSString *label;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// The reflection.
@property (readonly, nullable) MTLRenderPipelineReflection *reflection API_AVAILABLE(ios(26.0), macos(26.0));
/// A function that others can call.
- (nullable id<MTLFunctionHandle>)functionHandleWithName:(nonnull NSString *)name stage:(MTLRenderStages)stage API_AVAILABLE(macos(26.0), ios(26.0));
/// A function that others can call.
- (nullable id<MTLFunctionHandle>)functionHandleWithBinaryFunction:(nonnull id<MTL4BinaryFunction>)function stage:(MTLRenderStages)stage API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a render pipeline state.
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithBinaryFunctions:(nonnull MTL4RenderPipelineBinaryFunctionsDescriptor *)binaryFunctionsDescriptor error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes a render pipeline descriptor for specialization.
- (nonnull MTL4PipelineDescriptor *)newRenderPipelineDescriptorForSpecialization API_AVAILABLE(macos(26.0), ios(26.0));
/// The most there can be: total threads per threadgroup.
@property (readonly) NSUInteger maxTotalThreadsPerThreadgroup API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
/// Whether this is so: threadgroup size matches tile size.
@property (readonly) BOOL threadgroupSizeMatchesTileSize API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
/// The imageblock sample length.
@property (readonly) NSUInteger imageblockSampleLength API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
/// How much memory or space that needs.
- (NSUInteger)imageblockMemoryLengthForDimensions:(MTLSize)imageblockDimensions API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Whether it can do this: indirect command buffers.
@property (readonly) BOOL supportIndirectCommandBuffers API_AVAILABLE(ios(12.0), macos(10.14));
/// The most there can be: total threads per object threadgroup.
@property (readonly) NSUInteger maxTotalThreadsPerObjectThreadgroup API_AVAILABLE(ios(16.0), macos(13.0));
/// The most there can be: total threads per mesh threadgroup.
@property (readonly) NSUInteger maxTotalThreadsPerMeshThreadgroup API_AVAILABLE(ios(16.0), macos(13.0));
/// The object thread execution width.
@property (readonly) NSUInteger objectThreadExecutionWidth API_AVAILABLE(ios(16.0), macos(13.0));
/// The mesh thread execution width.
@property (readonly) NSUInteger meshThreadExecutionWidth API_AVAILABLE(ios(16.0), macos(13.0));
/// The most there can be: total threadgroups per mesh grid.
@property (readonly) NSUInteger maxTotalThreadgroupsPerMeshGrid API_AVAILABLE(ios(16.0), macos(13.0));
/// Its number for shaders.
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
/// A function that others can call.
- (nullable id<MTLFunctionHandle>)functionHandleWithFunction:(nonnull id<MTLFunction>)function stage:(MTLRenderStages)stage API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Makes a visible function table.
- (nullable id<MTLVisibleFunctionTable>)newVisibleFunctionTableWithDescriptor:(MTLVisibleFunctionTableDescriptor * _Nonnull)descriptor stage:(MTLRenderStages)stage API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Makes an intersection function table.
- (nullable id<MTLIntersectionFunctionTable>)newIntersectionFunctionTableWithDescriptor:(MTLIntersectionFunctionTableDescriptor * _Nonnull)descriptor stage:(MTLRenderStages)stage API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Makes a render pipeline state.
- (nullable id<MTLRenderPipelineState>)newRenderPipelineStateWithAdditionalBinaryFunctions:(nonnull MTLRenderPipelineFunctionsDescriptor *)additionalBinaryFunctions error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// The shader validation.
@property (readonly, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
/// How many it has to be: threads per tile threadgroup.
@property (readonly) MTLSize requiredThreadsPerTileThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
/// How many it has to be: threads per object threadgroup.
@property (readonly) MTLSize requiredThreadsPerObjectThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
/// How many it has to be: threads per mesh threadgroup.
@property (readonly) MTLSize requiredThreadsPerMeshThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
@end

/// How colors come into images, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLRenderPipelineColorAttachmentDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLRenderPipelineColorAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
/// Sets the one at an index.
- (void)setObject:(nullable MTLRenderPipelineColorAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

/// Describes an image for a tile.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5))
@interface MTLTileRenderPipelineColorAttachmentDescriptor : NSObject <NSCopying>
/// The pixel format.
@property (nonatomic) MTLPixelFormat pixelFormat;
@end

/// Images for a tile, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5))
@interface MTLTileRenderPipelineColorAttachmentDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLTileRenderPipelineColorAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
/// Sets the one at an index.
- (void)setObject:(nonnull MTLTileRenderPipelineColorAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

/// Describes a pipeline that works on tiles.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5))
@interface MTLTileRenderPipelineDescriptor : NSObject <NSCopying>
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
/// The tile function.
@property (readwrite, nonatomic, strong) id<MTLFunction> _Nonnull tileFunction;
/// How many there are: raster sample.
@property (readwrite, nonatomic) NSUInteger rasterSampleCount;
/// The color attachments.
@property (readonly) MTLTileRenderPipelineColorAttachmentDescriptorArray * _Nonnull colorAttachments;
/// Whether this is so: threadgroup size matches tile size.
@property (readwrite, nonatomic) BOOL threadgroupSizeMatchesTileSize;
/// The tile buffers.
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull tileBuffers API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0));
/// The most there can be: total threads per threadgroup.
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerThreadgroup API_AVAILABLE(ios(12.0), macos(10.15));
/// The binary archives.
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(14.0), macos(11.0));
/// The preloaded libraries.
@property (readwrite, copy, nonatomic, nonnull) NSArray<id<MTLDynamicLibrary>> *preloadedLibraries API_AVAILABLE(ios(15.0), macos(12.0));
/// The linked functions.
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *linkedFunctions API_AVAILABLE(ios(15.0), macos(12.0));
/// Whether it can do this: adding binary functions.
@property (readwrite, nonatomic) BOOL supportAddingBinaryFunctions API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// The most there can be: call stack depth.
@property (readwrite, nonatomic) NSUInteger maxCallStackDepth API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0));
/// Makes everything as it was at first.
- (void)reset;
/// The shader validation.
@property (readwrite, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
/// How many it has to be: threads per threadgroup.
@property (readwrite, nonatomic) MTLSize requiredThreadsPerThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
@end

/// Describes a pipeline that makes meshes and draws them.
__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0))
@interface MTLMeshRenderPipelineDescriptor : NSObject <NSCopying>
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
/// The object function.
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> objectFunction;
/// The mesh function.
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> meshFunction;
/// The fragment function.
@property (readwrite, nonatomic, strong, nullable) id<MTLFunction> fragmentFunction;
/// The most there can be: total threads per object threadgroup.
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerObjectThreadgroup;
/// The most there can be: total threads per mesh threadgroup.
@property (readwrite, nonatomic) NSUInteger maxTotalThreadsPerMeshThreadgroup;
/// Whether this is so: object threadgroup size is multiple of thread execution width.
@property (readwrite, nonatomic) BOOL objectThreadgroupSizeIsMultipleOfThreadExecutionWidth;
/// Whether this is so: mesh threadgroup size is multiple of thread execution width.
@property (readwrite, nonatomic) BOOL meshThreadgroupSizeIsMultipleOfThreadExecutionWidth;
/// The payload memory length.
@property (readwrite, nonatomic) NSUInteger payloadMemoryLength;
/// The most there can be: total threadgroups per mesh grid.
@property (readwrite, nonatomic) NSUInteger maxTotalThreadgroupsPerMeshGrid;
/// The object buffers.
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull objectBuffers;
/// The mesh buffers.
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull meshBuffers;
/// The fragment buffers.
@property (readonly) MTLPipelineBufferDescriptorArray * _Nonnull fragmentBuffers;
/// How many there are: raster sample.
@property (readwrite, nonatomic) NSUInteger rasterSampleCount;
/// Whether this is on: alpha to coverage.
@property (getter=isAlphaToCoverageEnabled, readwrite, nonatomic) BOOL alphaToCoverageEnabled;
/// Whether this is on: alpha to one.
@property (getter=isAlphaToOneEnabled, readwrite, nonatomic) BOOL alphaToOneEnabled;
/// Whether this is on: rasterization.
@property (getter=isRasterizationEnabled, readwrite, nonatomic) BOOL rasterizationEnabled;
/// The most there can be: vertex amplification count.
@property (readwrite, nonatomic) NSUInteger maxVertexAmplificationCount;
/// The color attachments.
@property (readonly) MTLRenderPipelineColorAttachmentDescriptorArray * _Nonnull colorAttachments;
/// The depth attachment pixel format.
@property (nonatomic) MTLPixelFormat depthAttachmentPixelFormat;
/// The stencil attachment pixel format.
@property (nonatomic) MTLPixelFormat stencilAttachmentPixelFormat;
/// Whether it can do this: indirect command buffers.
@property (readwrite, nonatomic) BOOL supportIndirectCommandBuffers API_AVAILABLE(ios(17.0), macos(14.0), tvos(18.1), visionos(2.1));
/// The binary archives.
@property (readwrite, copy, nonatomic, nullable) NSArray<id<MTLBinaryArchive>> *binaryArchives API_AVAILABLE(ios(18.0), macos(15.0));
/// The object linked functions.
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *objectLinkedFunctions API_AVAILABLE(ios(17.0), macos(14.0));
/// The mesh linked functions.
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *meshLinkedFunctions API_AVAILABLE(ios(17.0), macos(14.0));
/// The fragment linked functions.
@property (copy, nonatomic, null_resettable) MTLLinkedFunctions *fragmentLinkedFunctions API_AVAILABLE(ios(17.0), macos(14.0));
/// Makes everything as it was at first.
- (void)reset;
/// The shader validation.
@property (readwrite, nonatomic) MTLShaderValidation shaderValidation API_AVAILABLE(ios(18.0), macos(15.0));
/// How many it has to be: threads per object threadgroup.
@property (readwrite, nonatomic) MTLSize requiredThreadsPerObjectThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
/// How many it has to be: threads per mesh threadgroup.
@property (readwrite, nonatomic) MTLSize requiredThreadsPerMeshThreadgroup API_AVAILABLE(ios(26.0), macos(26.0));
@end

#ifdef __cplusplus
}
#endif
