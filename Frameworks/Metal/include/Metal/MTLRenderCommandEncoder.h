#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLCommandEncoder.h>
#import <Metal/MTLCommandBuffer.h>
#import <Metal/MTLRenderPass.h>
#import <Metal/MTLFence.h>
#import <Metal/MTLStageInputOutputDescriptor.h>

@protocol MTLDevice;
@protocol MTLFunction;
@protocol MTLBuffer;
@protocol MTLSamplerState;
@protocol MTLDepthStencilState;
@protocol MTLTexture;
@protocol MTLRenderPipelineState;
@class MTLLogicalToPhysicalColorAttachmentMap;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLPrimitiveType : NSUInteger;
typedef enum MTLPrimitiveType MTLPrimitiveType;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLPrimitiveType : NSUInteger {
    MTLPrimitiveTypePoint = 0,
    MTLPrimitiveTypeLine = 1,
    MTLPrimitiveTypeLineStrip = 2,
    MTLPrimitiveTypeTriangle = 3,
    MTLPrimitiveTypeTriangleStrip = 4
};
enum __attribute__((enum_extensibility(open))) MTLVisibilityResultMode : NSUInteger;
typedef enum MTLVisibilityResultMode MTLVisibilityResultMode;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLVisibilityResultMode : NSUInteger {
    MTLVisibilityResultModeDisabled = 0,
    MTLVisibilityResultModeBoolean = 1,
    MTLVisibilityResultModeCounting API_AVAILABLE(macos(10.11), ios(9.0)) = 2
};

typedef struct {
    NSUInteger x;
    NSUInteger y;
    NSUInteger width;
    NSUInteger height;
} MTLScissorRect;

typedef struct {
    double originX;
    double originY;
    double width;
    double height;
    double znear;
    double zfar;
} MTLViewport;
enum __attribute__((enum_extensibility(open))) MTLCullMode : NSUInteger;
typedef enum MTLCullMode MTLCullMode;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLCullMode : NSUInteger {
    MTLCullModeNone = 0,
    MTLCullModeFront = 1,
    MTLCullModeBack = 2
};
enum __attribute__((enum_extensibility(open))) MTLWinding : NSUInteger;
typedef enum MTLWinding MTLWinding;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLWinding : NSUInteger {
    MTLWindingClockwise = 0,
    MTLWindingCounterClockwise = 1
};
enum __attribute__((enum_extensibility(open))) MTLDepthClipMode : NSUInteger;
typedef enum MTLDepthClipMode MTLDepthClipMode;

enum API_AVAILABLE(macos(10.11), ios(9.0)) MTLDepthClipMode : NSUInteger {
    MTLDepthClipModeClip = 0,
    MTLDepthClipModeClamp = 1
};
enum __attribute__((enum_extensibility(open))) MTLTriangleFillMode : NSUInteger;
typedef enum MTLTriangleFillMode MTLTriangleFillMode;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLTriangleFillMode : NSUInteger {
    MTLTriangleFillModeFill = 0,
    MTLTriangleFillModeLines = 1
};

typedef struct {
    uint32_t vertexCount;
    uint32_t instanceCount;
    uint32_t vertexStart;
    uint32_t baseInstance;
} MTLDrawPrimitivesIndirectArguments;

typedef struct {
    uint32_t indexCount;
    uint32_t instanceCount;
    uint32_t indexStart;
    int32_t baseVertex;
    uint32_t baseInstance;
} MTLDrawIndexedPrimitivesIndirectArguments;

typedef struct {
    uint32_t viewportArrayIndexOffset;
    uint32_t renderTargetArrayIndexOffset;
} MTLVertexAmplificationViewMapping API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0));

typedef struct {
    uint32_t patchCount;
    uint32_t instanceCount;
    uint32_t patchStart;
    uint32_t baseInstance;
} MTLDrawPatchIndirectArguments;

typedef struct {
    uint16_t edgeTessellationFactor[4];
    uint16_t insideTessellationFactor[2];
} MTLQuadTessellationFactorsHalf;

typedef struct {
    uint16_t edgeTessellationFactor[3];
    uint16_t insideTessellationFactor;
} MTLTriangleTessellationFactorsHalf;
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLRenderStages : NSUInteger;
typedef enum MTLRenderStages MTLRenderStages;

enum API_AVAILABLE(macos(10.13), ios(10.0)) MTLRenderStages : NSUInteger {
    MTLRenderStageVertex = (1UL << 0),
    MTLRenderStageFragment = (1UL << 1),
    MTLRenderStageTile API_AVAILABLE(macos(12.0), ios(15.0)) = (1UL << 2),
    MTLRenderStageObject API_AVAILABLE(macos(13.0), ios(16.0)) = (1UL << 3),
    MTLRenderStageMesh API_AVAILABLE(macos(13.0), ios(16.0)) = (1UL << 4)
};

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLRenderCommandEncoder <MTLCommandEncoder>
- (void)setRenderPipelineState:(nonnull id<MTLRenderPipelineState>)pipelineState;
- (void)setVertexBytes:(nonnull const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(10.11), ios(8.3));
- (void)setVertexBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index;
- (void)setVertexBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(10.11), ios(8.3));
- (void)setVertexBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range;
- (void)setVertexBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index API_AVAILABLE(macos(14.0), ios(17.0));
- (void)setVertexBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets attributeStrides:(const NSUInteger * _Nonnull)strides withRange:(NSRange)range API_AVAILABLE(macos(14.0), ios(17.0));
- (void)setVertexBufferOffset:(NSUInteger)offset attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index API_AVAILABLE(macos(14.0), ios(17.0));
- (void)setVertexBytes:(nonnull const void *)bytes length:(NSUInteger)length attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index API_AVAILABLE(macos(14.0), ios(17.0));
- (void)setVertexTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index;
- (void)setVertexTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range;
- (void)setVertexSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index;
- (void)setVertexSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range;
- (void)setVertexSamplerState:(nullable id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index;
- (void)setVertexSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers lodMinClamps:(const float * _Nonnull)lodMinClamps lodMaxClamps:(const float * _Nonnull)lodMaxClamps withRange:(NSRange)range;
- (void)setVertexVisibleFunctionTable:(nullable id<MTLVisibleFunctionTable>)functionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setVertexVisibleFunctionTables:(id<MTLVisibleFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)functionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setVertexIntersectionFunctionTable:(nullable id<MTLIntersectionFunctionTable>)intersectionFunctionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setVertexIntersectionFunctionTables:(id<MTLIntersectionFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)intersectionFunctionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setVertexAccelerationStructure:(nullable id<MTLAccelerationStructure>)accelerationStructure atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setViewport:(MTLViewport)viewport;
- (void)setViewports:(const MTLViewport * _Nonnull)viewports count:(NSUInteger)count API_AVAILABLE(macos(10.13), ios(12.0), tvos(14.5));
- (void)setFrontFacingWinding:(MTLWinding)frontFacingWinding;
- (void)setVertexAmplificationCount:(NSUInteger)count viewMappings:(nullable const MTLVertexAmplificationViewMapping *)viewMappings API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0));
- (void)setCullMode:(MTLCullMode)cullMode;
- (void)setDepthClipMode:(MTLDepthClipMode)depthClipMode API_AVAILABLE(macos(10.11), ios(11.0));
- (void)setDepthBias:(float)depthBias slopeScale:(float)slopeScale clamp:(float)clamp;
- (void)setDepthTestMinBound:(float)minBound maxBound:(float)maxBound API_AVAILABLE(macos(26.0), ios(26.0));
- (void)setScissorRect:(MTLScissorRect)rect;
- (void)setScissorRects:(const MTLScissorRect * _Nonnull)scissorRects count:(NSUInteger)count API_AVAILABLE(macos(10.13), ios(12.0), tvos(14.5));
- (void)setTriangleFillMode:(MTLTriangleFillMode)fillMode;
- (void)setFragmentBytes:(nonnull const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(10.11), ios(8.3));
- (void)setFragmentBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index;
- (void)setFragmentBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(10.11), ios(8.3));
- (void)setFragmentBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range;
- (void)setFragmentTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index;
- (void)setFragmentTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range;
- (void)setFragmentSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index;
- (void)setFragmentSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range;
- (void)setFragmentSamplerState:(nullable id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index;
- (void)setFragmentSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers lodMinClamps:(const float * _Nonnull)lodMinClamps lodMaxClamps:(const float * _Nonnull)lodMaxClamps withRange:(NSRange)range;
- (void)setFragmentVisibleFunctionTable:(nullable id<MTLVisibleFunctionTable>)functionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setFragmentVisibleFunctionTables:(id<MTLVisibleFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)functionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setFragmentIntersectionFunctionTable:(nullable id<MTLIntersectionFunctionTable>)intersectionFunctionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setFragmentIntersectionFunctionTables:(id<MTLIntersectionFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)intersectionFunctionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setFragmentAccelerationStructure:(nullable id<MTLAccelerationStructure>)accelerationStructure atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setBlendColorRed:(float)red green:(float)green blue:(float)blue alpha:(float)alpha;
- (void)setDepthStencilState:(nullable id<MTLDepthStencilState>)depthStencilState;
- (void)setStencilReferenceValue:(uint32_t)referenceValue;
- (void)setStencilFrontReferenceValue:(uint32_t)frontReferenceValue backReferenceValue:(uint32_t)backReferenceValue API_AVAILABLE(macos(10.11), ios(9.0));
- (void)setVisibilityResultMode:(MTLVisibilityResultMode)mode offset:(NSUInteger)offset;
- (void)setColorStoreAction:(MTLStoreAction)storeAction atIndex:(NSUInteger)colorAttachmentIndex API_AVAILABLE(macos(10.12), ios(10.0));
- (void)setDepthStoreAction:(MTLStoreAction)storeAction API_AVAILABLE(macos(10.12), ios(10.0));
- (void)setStencilStoreAction:(MTLStoreAction)storeAction API_AVAILABLE(macos(10.12), ios(10.0));
- (void)setColorStoreActionOptions:(MTLStoreActionOptions)storeActionOptions atIndex:(NSUInteger)colorAttachmentIndex API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
- (void)setDepthStoreActionOptions:(MTLStoreActionOptions)storeActionOptions API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
- (void)setStencilStoreActionOptions:(MTLStoreActionOptions)storeActionOptions API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
- (void)setObjectBytes:(nonnull const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setObjectBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setObjectBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setObjectBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setObjectTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setObjectTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setObjectSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setObjectSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setObjectSamplerState:(nullable id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setObjectSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers lodMinClamps:(const float * _Nonnull)lodMinClamps lodMaxClamps:(const float * _Nonnull)lodMaxClamps withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setObjectThreadgroupMemoryLength:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setMeshBytes:(nonnull const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setMeshBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setMeshBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setMeshBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setMeshTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setMeshTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setMeshSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setMeshSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setMeshSamplerState:(nullable id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
- (void)setMeshSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers lodMinClamps:(const float * _Nonnull)lodMinClamps lodMaxClamps:(const float * _Nonnull)lodMaxClamps withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
- (void)drawMeshThreadgroups:(MTLSize)threadgroupsPerGrid threadsPerObjectThreadgroup:(MTLSize)threadsPerObjectThreadgroup threadsPerMeshThreadgroup:(MTLSize)threadsPerMeshThreadgroup API_AVAILABLE(macos(13.0), ios(16.0));
- (void)drawMeshThreads:(MTLSize)threadsPerGrid threadsPerObjectThreadgroup:(MTLSize)threadsPerObjectThreadgroup threadsPerMeshThreadgroup:(MTLSize)threadsPerMeshThreadgroup API_AVAILABLE(macos(13.0), ios(16.0));
- (void)drawMeshThreadgroupsWithIndirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset threadsPerObjectThreadgroup:(MTLSize)threadsPerObjectThreadgroup threadsPerMeshThreadgroup:(MTLSize)threadsPerMeshThreadgroup API_AVAILABLE(macos(13.0), ios(16.0));
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType vertexStart:(NSUInteger)vertexStart vertexCount:(NSUInteger)vertexCount instanceCount:(NSUInteger)instanceCount;
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType vertexStart:(NSUInteger)vertexStart vertexCount:(NSUInteger)vertexCount;
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexCount:(NSUInteger)indexCount indexType:(MTLIndexType)indexType indexBuffer:(nonnull id<MTLBuffer>)indexBuffer indexBufferOffset:(NSUInteger)indexBufferOffset instanceCount:(NSUInteger)instanceCount;
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexCount:(NSUInteger)indexCount indexType:(MTLIndexType)indexType indexBuffer:(nonnull id<MTLBuffer>)indexBuffer indexBufferOffset:(NSUInteger)indexBufferOffset;
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType vertexStart:(NSUInteger)vertexStart vertexCount:(NSUInteger)vertexCount instanceCount:(NSUInteger)instanceCount baseInstance:(NSUInteger)baseInstance API_AVAILABLE(macos(10.11), ios(9.0));
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexCount:(NSUInteger)indexCount indexType:(MTLIndexType)indexType indexBuffer:(nonnull id<MTLBuffer>)indexBuffer indexBufferOffset:(NSUInteger)indexBufferOffset instanceCount:(NSUInteger)instanceCount baseVertex:(NSInteger)baseVertex baseInstance:(NSUInteger)baseInstance API_AVAILABLE(macos(10.11), ios(9.0));
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType indirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(10.11), ios(9.0));
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexType:(MTLIndexType)indexType indexBuffer:(nonnull id<MTLBuffer>)indexBuffer indexBufferOffset:(NSUInteger)indexBufferOffset indirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(10.11), ios(9.0));
- (void)textureBarrier API_DEPRECATED("No longer supported.", macos(10.11, 10.14)) API_UNAVAILABLE(ios);
- (void)updateFence:(nonnull id<MTLFence>)fence afterStages:(MTLRenderStages)stages API_AVAILABLE(macos(10.13), ios(10.0));
- (void)waitForFence:(nonnull id<MTLFence>)fence beforeStages:(MTLRenderStages)stages API_AVAILABLE(macos(10.13), ios(10.0));
- (void)setTessellationFactorBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset instanceStride:(NSUInteger)instanceStride API_AVAILABLE(macos(10.12), ios(10.0));
- (void)setTessellationFactorScale:(float)scale API_AVAILABLE(macos(10.12), ios(10.0));
- (void)drawPatches:(NSUInteger)numberOfPatchControlPoints patchStart:(NSUInteger)patchStart patchCount:(NSUInteger)patchCount patchIndexBuffer:(nullable id<MTLBuffer>)patchIndexBuffer patchIndexBufferOffset:(NSUInteger)patchIndexBufferOffset instanceCount:(NSUInteger)instanceCount baseInstance:(NSUInteger)baseInstance API_AVAILABLE(macos(10.12), ios(10.0));
- (void)drawPatches:(NSUInteger)numberOfPatchControlPoints patchIndexBuffer:(nullable id<MTLBuffer>)patchIndexBuffer patchIndexBufferOffset:(NSUInteger)patchIndexBufferOffset indirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(10.12), ios(12.0), tvos(14.5));
- (void)drawIndexedPatches:(NSUInteger)numberOfPatchControlPoints patchStart:(NSUInteger)patchStart patchCount:(NSUInteger)patchCount patchIndexBuffer:(nullable id<MTLBuffer>)patchIndexBuffer patchIndexBufferOffset:(NSUInteger)patchIndexBufferOffset controlPointIndexBuffer:(nonnull id<MTLBuffer>)controlPointIndexBuffer controlPointIndexBufferOffset:(NSUInteger)controlPointIndexBufferOffset instanceCount:(NSUInteger)instanceCount baseInstance:(NSUInteger)baseInstance API_AVAILABLE(macos(10.12), ios(10.0));
- (void)drawIndexedPatches:(NSUInteger)numberOfPatchControlPoints patchIndexBuffer:(nullable id<MTLBuffer>)patchIndexBuffer patchIndexBufferOffset:(NSUInteger)patchIndexBufferOffset controlPointIndexBuffer:(nonnull id<MTLBuffer>)controlPointIndexBuffer controlPointIndexBufferOffset:(NSUInteger)controlPointIndexBufferOffset indirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(10.12), ios(12.0), tvos(14.5));
@property (readonly) NSUInteger tileWidth API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
@property (readonly) NSUInteger tileHeight API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
- (void)setTileBytes:(nonnull const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)setTileBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)setTileBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)setTileBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)setTileTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)setTileTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)setTileSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)setTileSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)setTileSamplerState:(nullable id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)setTileSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers lodMinClamps:(const float * _Nonnull)lodMinClamps lodMaxClamps:(const float * _Nonnull)lodMaxClamps withRange:(NSRange)range API_AVAILABLE(ios(11.0), tvos(14.5), macos(11.0), macCatalyst(14.0));
- (void)setTileVisibleFunctionTable:(nullable id<MTLVisibleFunctionTable>)functionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setTileVisibleFunctionTables:(id<MTLVisibleFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)functionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setTileIntersectionFunctionTable:(nullable id<MTLIntersectionFunctionTable>)intersectionFunctionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setTileIntersectionFunctionTables:(id<MTLIntersectionFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)intersectionFunctionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)setTileAccelerationStructure:(nullable id<MTLAccelerationStructure>)accelerationStructure atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)dispatchThreadsPerTile:(MTLSize)threadsPerTile API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)setThreadgroupMemoryLength:(NSUInteger)length offset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
- (void)useResource:(nonnull id<MTLResource>)resource usage:(MTLResourceUsage)usage API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0));
- (void)useResources:(id<MTLResource> _Nonnull const __unsafe_unretained * _Nonnull)resources count:(NSUInteger)count usage:(MTLResourceUsage)usage API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0));
- (void)useResource:(nonnull id<MTLResource>)resource usage:(MTLResourceUsage)usage stages:(MTLRenderStages)stages API_AVAILABLE(macos(10.15), ios(13.0));
- (void)useResources:(id<MTLResource> _Nonnull const __unsafe_unretained * _Nonnull)resources count:(NSUInteger)count usage:(MTLResourceUsage)usage stages:(MTLRenderStages)stages API_AVAILABLE(macos(10.15), ios(13.0));
- (void)useHeap:(nonnull id<MTLHeap>)heap API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0));
- (void)useHeaps:(id<MTLHeap> _Nonnull const __unsafe_unretained * _Nonnull)heaps count:(NSUInteger)count API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0));
- (void)useHeap:(nonnull id<MTLHeap>)heap stages:(MTLRenderStages)stages API_AVAILABLE(macos(10.15), ios(13.0));
- (void)useHeaps:(id<MTLHeap> _Nonnull const __unsafe_unretained * _Nonnull)heaps count:(NSUInteger)count stages:(MTLRenderStages)stages API_AVAILABLE(macos(10.15), ios(13.0));
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandBuffer withRange:(NSRange)executionRange API_AVAILABLE(macos(10.14), ios(12.0));
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandbuffer indirectBuffer:(nonnull id<MTLBuffer>)indirectRangeBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(13.0));
- (void)memoryBarrierWithScope:(MTLBarrierScope)scope afterStages:(MTLRenderStages)after beforeStages:(MTLRenderStages)before API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(16.0));
- (void)memoryBarrierWithResources:(id<MTLResource> _Nonnull const __unsafe_unretained * _Nonnull)resources count:(NSUInteger)count afterStages:(MTLRenderStages)after beforeStages:(MTLRenderStages)before API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(16.0));
- (void)sampleCountersInBuffer:(nonnull id<MTLCounterSampleBuffer>)sampleBuffer atSampleIndex:(NSUInteger)sampleIndex withBarrier:(BOOL)barrier API_AVAILABLE(macos(10.15), ios(14.0));
- (void)setColorAttachmentMap:(nullable MTLLogicalToPhysicalColorAttachmentMap *)mapping API_AVAILABLE(macos(26.0), ios(26.0));
@end

#ifdef __cplusplus
}
#endif
