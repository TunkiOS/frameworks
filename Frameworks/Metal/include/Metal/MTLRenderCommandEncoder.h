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

/// What vertices make.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLPrimitiveType : NSUInteger {
    /// Point.
    MTLPrimitiveTypePoint = 0,
    /// Line.
    MTLPrimitiveTypeLine = 1,
    /// Line strip.
    MTLPrimitiveTypeLineStrip = 2,
    /// Triangle.
    MTLPrimitiveTypeTriangle = 3,
    /// Triangle strip.
    MTLPrimitiveTypeTriangleStrip = 4
};
enum __attribute__((enum_extensibility(open))) MTLVisibilityResultMode : NSUInteger;
typedef enum MTLVisibilityResultMode MTLVisibilityResultMode;

/// What to find out about what is visible.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLVisibilityResultMode : NSUInteger {
    /// Off.
    MTLVisibilityResultModeDisabled = 0,
    /// Tells whether anything was visible.
    MTLVisibilityResultModeBoolean = 1,
    /// Tells how many samples were visible.
    MTLVisibilityResultModeCounting API_AVAILABLE(macos(10.11), ios(9.0)) = 2
};

/// The part of an image that can be drawn into.
typedef struct {
    /// The x part.
    NSUInteger x;
    /// The y part.
    NSUInteger y;
    /// The width.
    NSUInteger width;
    /// The height.
    NSUInteger height;
} MTLScissorRect;

/// Where in an image things are drawn.
typedef struct {
    /// The origin x.
    double originX;
    /// The origin y.
    double originY;
    /// The width.
    double width;
    /// The height.
    double height;
    /// The znear.
    double znear;
    /// The zfar.
    double zfar;
} MTLViewport;
enum __attribute__((enum_extensibility(open))) MTLCullMode : NSUInteger;
typedef enum MTLCullMode MTLCullMode;

/// Which sides aren't drawn.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLCullMode : NSUInteger {
    /// Nothing.
    MTLCullModeNone = 0,
    /// Front.
    MTLCullModeFront = 1,
    /// Back.
    MTLCullModeBack = 2
};
enum __attribute__((enum_extensibility(open))) MTLWinding : NSUInteger;
typedef enum MTLWinding MTLWinding;

/// Which way around the corners of a front go.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLWinding : NSUInteger {
    /// Clockwise.
    MTLWindingClockwise = 0,
    /// Counter clockwise.
    MTLWindingCounterClockwise = 1
};
enum __attribute__((enum_extensibility(open))) MTLDepthClipMode : NSUInteger;
typedef enum MTLDepthClipMode MTLDepthClipMode;

/// What to do with what is too near or too far.
enum API_AVAILABLE(macos(10.11), ios(9.0)) MTLDepthClipMode : NSUInteger {
    /// What is outside is left out.
    MTLDepthClipModeClip = 0,
    /// Clamp.
    MTLDepthClipModeClamp = 1
};
enum __attribute__((enum_extensibility(open))) MTLTriangleFillMode : NSUInteger;
typedef enum MTLTriangleFillMode MTLTriangleFillMode;

/// Whether triangles are filled.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLTriangleFillMode : NSUInteger {
    /// Areas.
    MTLTriangleFillModeFill = 0,
    /// Only edges.
    MTLTriangleFillModeLines = 1
};

/// What to draw, from a buffer.
typedef struct {
    /// How many there are: vertex.
    uint32_t vertexCount;
    /// How many there are: instance.
    uint32_t instanceCount;
    /// The vertex start.
    uint32_t vertexStart;
    /// The base instance.
    uint32_t baseInstance;
} MTLDrawPrimitivesIndirectArguments;

/// What to draw by index, from a buffer.
typedef struct {
    /// How many there are: index.
    uint32_t indexCount;
    /// How many there are: instance.
    uint32_t instanceCount;
    /// The index start.
    uint32_t indexStart;
    /// The base vertex.
    int32_t baseVertex;
    /// The base instance.
    uint32_t baseInstance;
} MTLDrawIndexedPrimitivesIndirectArguments;

/// Where a copy of the vertices goes.
typedef struct {
    /// Where it starts, in bytes: viewport array index.
    uint32_t viewportArrayIndexOffset;
    /// Where it starts, in bytes: render target array index.
    uint32_t renderTargetArrayIndexOffset;
} MTLVertexAmplificationViewMapping API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0));

/// Which patches to draw, from a buffer.
typedef struct {
    /// How many there are: patch.
    uint32_t patchCount;
    /// How many there are: instance.
    uint32_t instanceCount;
    /// The patch start.
    uint32_t patchStart;
    /// The base instance.
    uint32_t baseInstance;
} MTLDrawPatchIndirectArguments;

/// How finely to divide a patch with four corners.
typedef struct {
    /// The edge tessellation factor.
    uint16_t edgeTessellationFactor[4];
    /// The inside tessellation factor.
    uint16_t insideTessellationFactor[2];
} MTLQuadTessellationFactorsHalf;

/// How finely to divide a patch with three corners.
typedef struct {
    /// The edge tessellation factor.
    uint16_t edgeTessellationFactor[3];
    /// The inside tessellation factor.
    uint16_t insideTessellationFactor;
} MTLTriangleTessellationFactorsHalf;
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLRenderStages : NSUInteger;
typedef enum MTLRenderStages MTLRenderStages;

/// The stages of drawing, as a set.
enum API_AVAILABLE(macos(10.13), ios(10.0)) MTLRenderStages : NSUInteger {
    /// Vertex.
    MTLRenderStageVertex = (1UL << 0),
    /// Fragment.
    MTLRenderStageFragment = (1UL << 1),
    /// Tile.
    MTLRenderStageTile API_AVAILABLE(macos(12.0), ios(15.0)) = (1UL << 2),
    /// Object.
    MTLRenderStageObject API_AVAILABLE(macos(13.0), ios(16.0)) = (1UL << 3),
    /// Mesh.
    MTLRenderStageMesh API_AVAILABLE(macos(13.0), ios(16.0)) = (1UL << 4)
};

/// Records commands that draw.
API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLRenderCommandEncoder <MTLCommandEncoder>
/// Sets the functions that draw.
- (void)setRenderPipelineState:(nonnull id<MTLRenderPipelineState>)pipelineState;
/// Gives the vertex function a few bytes without a buffer.
- (void)setVertexBytes:(nonnull const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(10.11), ios(8.3));
/// Sets a buffer of the vertex function.
- (void)setVertexBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index;
/// Moves where a bound buffer of the vertex function starts.
- (void)setVertexBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(10.11), ios(8.3));
/// Sets several buffers of the vertex function.
- (void)setVertexBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range;
/// Sets a buffer of the vertex function.
- (void)setVertexBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index API_AVAILABLE(macos(14.0), ios(17.0));
/// Sets several buffers of the vertex function.
- (void)setVertexBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets attributeStrides:(const NSUInteger * _Nonnull)strides withRange:(NSRange)range API_AVAILABLE(macos(14.0), ios(17.0));
/// Moves where a bound buffer of the vertex function starts.
- (void)setVertexBufferOffset:(NSUInteger)offset attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index API_AVAILABLE(macos(14.0), ios(17.0));
/// Gives the vertex function a few bytes without a buffer.
- (void)setVertexBytes:(nonnull const void *)bytes length:(NSUInteger)length attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index API_AVAILABLE(macos(14.0), ios(17.0));
/// Sets a texture of the vertex function.
- (void)setVertexTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index;
/// Sets several textures of the vertex function.
- (void)setVertexTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range;
/// Sets a sampler state of the vertex function.
- (void)setVertexSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index;
/// Sets several sampler states of the vertex function.
- (void)setVertexSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range;
/// Sets a sampler state of the vertex function.
- (void)setVertexSamplerState:(nullable id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index;
/// Sets several sampler states of the vertex function.
- (void)setVertexSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers lodMinClamps:(const float * _Nonnull)lodMinClamps lodMaxClamps:(const float * _Nonnull)lodMaxClamps withRange:(NSRange)range;
/// Sets a visible function table of the vertex function.
- (void)setVertexVisibleFunctionTable:(nullable id<MTLVisibleFunctionTable>)functionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets several visible function tables of the vertex function.
- (void)setVertexVisibleFunctionTables:(id<MTLVisibleFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)functionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets an intersection function table of the vertex function.
- (void)setVertexIntersectionFunctionTable:(nullable id<MTLIntersectionFunctionTable>)intersectionFunctionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets several intersection function tables of the vertex function.
- (void)setVertexIntersectionFunctionTables:(id<MTLIntersectionFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)intersectionFunctionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets an acceleration structure of the vertex function.
- (void)setVertexAccelerationStructure:(nullable id<MTLAccelerationStructure>)accelerationStructure atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets where in the image things are drawn.
- (void)setViewport:(MTLViewport)viewport;
/// Sets where in the image things are drawn.
- (void)setViewports:(const MTLViewport * _Nonnull)viewports count:(NSUInteger)count API_AVAILABLE(macos(10.13), ios(12.0), tvos(14.5));
/// Sets the front facing winding.
- (void)setFrontFacingWinding:(MTLWinding)frontFacingWinding;
/// Sets an amplification count of the vertex function.
- (void)setVertexAmplificationCount:(NSUInteger)count viewMappings:(nullable const MTLVertexAmplificationViewMapping *)viewMappings API_AVAILABLE(macos(10.15.4), ios(13.0), macCatalyst(13.4), tvos(16.0));
/// Sets the cull mode.
- (void)setCullMode:(MTLCullMode)cullMode;
/// Sets the depth clip mode.
- (void)setDepthClipMode:(MTLDepthClipMode)depthClipMode API_AVAILABLE(macos(10.11), ios(11.0));
/// Moves everything a little nearer or farther.
- (void)setDepthBias:(float)depthBias slopeScale:(float)slopeScale clamp:(float)clamp;
/// Sets the depth test min bound.
- (void)setDepthTestMinBound:(float)minBound maxBound:(float)maxBound API_AVAILABLE(macos(26.0), ios(26.0));
/// Sets which part can be drawn into.
- (void)setScissorRect:(MTLScissorRect)rect;
/// Sets which part can be drawn into.
- (void)setScissorRects:(const MTLScissorRect * _Nonnull)scissorRects count:(NSUInteger)count API_AVAILABLE(macos(10.13), ios(12.0), tvos(14.5));
/// Sets the triangle fill mode.
- (void)setTriangleFillMode:(MTLTriangleFillMode)fillMode;
/// Gives the fragment function a few bytes without a buffer.
- (void)setFragmentBytes:(nonnull const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(10.11), ios(8.3));
/// Sets a buffer of the fragment function.
- (void)setFragmentBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index;
/// Moves where a bound buffer of the fragment function starts.
- (void)setFragmentBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(10.11), ios(8.3));
/// Sets several buffers of the fragment function.
- (void)setFragmentBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range;
/// Sets a texture of the fragment function.
- (void)setFragmentTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index;
/// Sets several textures of the fragment function.
- (void)setFragmentTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range;
/// Sets a sampler state of the fragment function.
- (void)setFragmentSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index;
/// Sets several sampler states of the fragment function.
- (void)setFragmentSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range;
/// Sets a sampler state of the fragment function.
- (void)setFragmentSamplerState:(nullable id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index;
/// Sets several sampler states of the fragment function.
- (void)setFragmentSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers lodMinClamps:(const float * _Nonnull)lodMinClamps lodMaxClamps:(const float * _Nonnull)lodMaxClamps withRange:(NSRange)range;
/// Sets a visible function table of the fragment function.
- (void)setFragmentVisibleFunctionTable:(nullable id<MTLVisibleFunctionTable>)functionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets several visible function tables of the fragment function.
- (void)setFragmentVisibleFunctionTables:(id<MTLVisibleFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)functionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets an intersection function table of the fragment function.
- (void)setFragmentIntersectionFunctionTable:(nullable id<MTLIntersectionFunctionTable>)intersectionFunctionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets several intersection function tables of the fragment function.
- (void)setFragmentIntersectionFunctionTables:(id<MTLIntersectionFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)intersectionFunctionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets an acceleration structure of the fragment function.
- (void)setFragmentAccelerationStructure:(nullable id<MTLAccelerationStructure>)accelerationStructure atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets the color that blending can use.
- (void)setBlendColorRed:(float)red green:(float)green blue:(float)blue alpha:(float)alpha;
/// Sets the depth stencil state.
- (void)setDepthStencilState:(nullable id<MTLDepthStencilState>)depthStencilState;
/// Sets what the stencil is compared with.
- (void)setStencilReferenceValue:(uint32_t)referenceValue;
/// Sets what the stencil is compared with.
- (void)setStencilFrontReferenceValue:(uint32_t)frontReferenceValue backReferenceValue:(uint32_t)backReferenceValue API_AVAILABLE(macos(10.11), ios(9.0));
/// Sets the visibility result mode.
- (void)setVisibilityResultMode:(MTLVisibilityResultMode)mode offset:(NSUInteger)offset;
/// Sets what becomes of the color image.
- (void)setColorStoreAction:(MTLStoreAction)storeAction atIndex:(NSUInteger)colorAttachmentIndex API_AVAILABLE(macos(10.12), ios(10.0));
/// Sets what becomes of the depth image.
- (void)setDepthStoreAction:(MTLStoreAction)storeAction API_AVAILABLE(macos(10.12), ios(10.0));
/// Sets what becomes of the stencil image.
- (void)setStencilStoreAction:(MTLStoreAction)storeAction API_AVAILABLE(macos(10.12), ios(10.0));
/// Sets what becomes of the color image.
- (void)setColorStoreActionOptions:(MTLStoreActionOptions)storeActionOptions atIndex:(NSUInteger)colorAttachmentIndex API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
/// Sets what becomes of the depth image.
- (void)setDepthStoreActionOptions:(MTLStoreActionOptions)storeActionOptions API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
/// Sets what becomes of the stencil image.
- (void)setStencilStoreActionOptions:(MTLStoreActionOptions)storeActionOptions API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
/// Gives the object function a few bytes without a buffer.
- (void)setObjectBytes:(nonnull const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets a buffer of the object function.
- (void)setObjectBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Moves where a bound buffer of the object function starts.
- (void)setObjectBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets several buffers of the object function.
- (void)setObjectBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets a texture of the object function.
- (void)setObjectTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets several textures of the object function.
- (void)setObjectTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets a sampler state of the object function.
- (void)setObjectSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets several sampler states of the object function.
- (void)setObjectSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets a sampler state of the object function.
- (void)setObjectSamplerState:(nullable id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets several sampler states of the object function.
- (void)setObjectSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers lodMinClamps:(const float * _Nonnull)lodMinClamps lodMaxClamps:(const float * _Nonnull)lodMaxClamps withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets a threadgroup memory length of the object function.
- (void)setObjectThreadgroupMemoryLength:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Gives the mesh function a few bytes without a buffer.
- (void)setMeshBytes:(nonnull const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets a buffer of the mesh function.
- (void)setMeshBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Moves where a bound buffer of the mesh function starts.
- (void)setMeshBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets several buffers of the mesh function.
- (void)setMeshBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets a texture of the mesh function.
- (void)setMeshTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets several textures of the mesh function.
- (void)setMeshTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets a sampler state of the mesh function.
- (void)setMeshSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets several sampler states of the mesh function.
- (void)setMeshSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets a sampler state of the mesh function.
- (void)setMeshSamplerState:(nullable id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index API_AVAILABLE(macos(13.0), ios(16.0));
/// Sets several sampler states of the mesh function.
- (void)setMeshSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers lodMinClamps:(const float * _Nonnull)lodMinClamps lodMaxClamps:(const float * _Nonnull)lodMaxClamps withRange:(NSRange)range API_AVAILABLE(macos(13.0), ios(16.0));
/// Draws what mesh functions make.
- (void)drawMeshThreadgroups:(MTLSize)threadgroupsPerGrid threadsPerObjectThreadgroup:(MTLSize)threadsPerObjectThreadgroup threadsPerMeshThreadgroup:(MTLSize)threadsPerMeshThreadgroup API_AVAILABLE(macos(13.0), ios(16.0));
/// Draws what mesh functions make.
- (void)drawMeshThreads:(MTLSize)threadsPerGrid threadsPerObjectThreadgroup:(MTLSize)threadsPerObjectThreadgroup threadsPerMeshThreadgroup:(MTLSize)threadsPerMeshThreadgroup API_AVAILABLE(macos(13.0), ios(16.0));
/// Draws what mesh functions make.
- (void)drawMeshThreadgroupsWithIndirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset threadsPerObjectThreadgroup:(MTLSize)threadsPerObjectThreadgroup threadsPerMeshThreadgroup:(MTLSize)threadsPerMeshThreadgroup API_AVAILABLE(macos(13.0), ios(16.0));
/// Draws what vertices make.
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType vertexStart:(NSUInteger)vertexStart vertexCount:(NSUInteger)vertexCount instanceCount:(NSUInteger)instanceCount;
/// Draws what vertices make.
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType vertexStart:(NSUInteger)vertexStart vertexCount:(NSUInteger)vertexCount;
/// Draws what vertices make, which are chosen by numbers.
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexCount:(NSUInteger)indexCount indexType:(MTLIndexType)indexType indexBuffer:(nonnull id<MTLBuffer>)indexBuffer indexBufferOffset:(NSUInteger)indexBufferOffset instanceCount:(NSUInteger)instanceCount;
/// Draws what vertices make, which are chosen by numbers.
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexCount:(NSUInteger)indexCount indexType:(MTLIndexType)indexType indexBuffer:(nonnull id<MTLBuffer>)indexBuffer indexBufferOffset:(NSUInteger)indexBufferOffset;
/// Draws what vertices make.
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType vertexStart:(NSUInteger)vertexStart vertexCount:(NSUInteger)vertexCount instanceCount:(NSUInteger)instanceCount baseInstance:(NSUInteger)baseInstance API_AVAILABLE(macos(10.11), ios(9.0));
/// Draws what vertices make, which are chosen by numbers.
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexCount:(NSUInteger)indexCount indexType:(MTLIndexType)indexType indexBuffer:(nonnull id<MTLBuffer>)indexBuffer indexBufferOffset:(NSUInteger)indexBufferOffset instanceCount:(NSUInteger)instanceCount baseVertex:(NSInteger)baseVertex baseInstance:(NSUInteger)baseInstance API_AVAILABLE(macos(10.11), ios(9.0));
/// Draws what vertices make.
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType indirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(10.11), ios(9.0));
/// Draws what vertices make, which are chosen by numbers.
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexType:(MTLIndexType)indexType indexBuffer:(nonnull id<MTLBuffer>)indexBuffer indexBufferOffset:(NSUInteger)indexBufferOffset indirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(10.11), ios(9.0));
/// Makes what was drawn visible to what follows.
- (void)textureBarrier API_DEPRECATED("No longer supported.", macos(10.11, 10.14)) API_UNAVAILABLE(ios);
/// Lets go who waits for a fence after some stages.
- (void)updateFence:(nonnull id<MTLFence>)fence afterStages:(MTLRenderStages)stages API_AVAILABLE(macos(10.13), ios(10.0));
/// Waits for a fence before some stages.
- (void)waitForFence:(nonnull id<MTLFence>)fence beforeStages:(MTLRenderStages)stages API_AVAILABLE(macos(10.13), ios(10.0));
/// Sets the tessellation factor buffer.
- (void)setTessellationFactorBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset instanceStride:(NSUInteger)instanceStride API_AVAILABLE(macos(10.12), ios(10.0));
/// Sets the tessellation factor scale.
- (void)setTessellationFactorScale:(float)scale API_AVAILABLE(macos(10.12), ios(10.0));
/// Draws patches.
- (void)drawPatches:(NSUInteger)numberOfPatchControlPoints patchStart:(NSUInteger)patchStart patchCount:(NSUInteger)patchCount patchIndexBuffer:(nullable id<MTLBuffer>)patchIndexBuffer patchIndexBufferOffset:(NSUInteger)patchIndexBufferOffset instanceCount:(NSUInteger)instanceCount baseInstance:(NSUInteger)baseInstance API_AVAILABLE(macos(10.12), ios(10.0));
/// Draws patches.
- (void)drawPatches:(NSUInteger)numberOfPatchControlPoints patchIndexBuffer:(nullable id<MTLBuffer>)patchIndexBuffer patchIndexBufferOffset:(NSUInteger)patchIndexBufferOffset indirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(10.12), ios(12.0), tvos(14.5));
/// Draws patches whose points are chosen by numbers.
- (void)drawIndexedPatches:(NSUInteger)numberOfPatchControlPoints patchStart:(NSUInteger)patchStart patchCount:(NSUInteger)patchCount patchIndexBuffer:(nullable id<MTLBuffer>)patchIndexBuffer patchIndexBufferOffset:(NSUInteger)patchIndexBufferOffset controlPointIndexBuffer:(nonnull id<MTLBuffer>)controlPointIndexBuffer controlPointIndexBufferOffset:(NSUInteger)controlPointIndexBufferOffset instanceCount:(NSUInteger)instanceCount baseInstance:(NSUInteger)baseInstance API_AVAILABLE(macos(10.12), ios(10.0));
/// Draws patches whose points are chosen by numbers.
- (void)drawIndexedPatches:(NSUInteger)numberOfPatchControlPoints patchIndexBuffer:(nullable id<MTLBuffer>)patchIndexBuffer patchIndexBufferOffset:(NSUInteger)patchIndexBufferOffset controlPointIndexBuffer:(nonnull id<MTLBuffer>)controlPointIndexBuffer controlPointIndexBufferOffset:(NSUInteger)controlPointIndexBufferOffset indirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(10.12), ios(12.0), tvos(14.5));
/// The tile width.
@property (readonly) NSUInteger tileWidth API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
/// The tile height.
@property (readonly) NSUInteger tileHeight API_AVAILABLE(ios(11.0), macCatalyst(14.0), macos(11.0), tvos(14.5));
/// Gives the tile function a few bytes without a buffer.
- (void)setTileBytes:(nonnull const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Sets a buffer of the tile function.
- (void)setTileBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Moves where a bound buffer of the tile function starts.
- (void)setTileBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Sets several buffers of the tile function.
- (void)setTileBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Sets a texture of the tile function.
- (void)setTileTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Sets several textures of the tile function.
- (void)setTileTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Sets a sampler state of the tile function.
- (void)setTileSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Sets several sampler states of the tile function.
- (void)setTileSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Sets a sampler state of the tile function.
- (void)setTileSamplerState:(nullable id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Sets several sampler states of the tile function.
- (void)setTileSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers lodMinClamps:(const float * _Nonnull)lodMinClamps lodMaxClamps:(const float * _Nonnull)lodMaxClamps withRange:(NSRange)range API_AVAILABLE(ios(11.0), tvos(14.5), macos(11.0), macCatalyst(14.0));
/// Sets a visible function table of the tile function.
- (void)setTileVisibleFunctionTable:(nullable id<MTLVisibleFunctionTable>)functionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets several visible function tables of the tile function.
- (void)setTileVisibleFunctionTables:(id<MTLVisibleFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)functionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets an intersection function table of the tile function.
- (void)setTileIntersectionFunctionTable:(nullable id<MTLIntersectionFunctionTable>)intersectionFunctionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets several intersection function tables of the tile function.
- (void)setTileIntersectionFunctionTables:(id<MTLIntersectionFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)intersectionFunctionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Sets an acceleration structure of the tile function.
- (void)setTileAccelerationStructure:(nullable id<MTLAccelerationStructure>)accelerationStructure atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Runs the function in many threads.
- (void)dispatchThreadsPerTile:(MTLSize)threadsPerTile API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Sets the threadgroup memory length.
- (void)setThreadgroupMemoryLength:(NSUInteger)length offset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5));
/// Says that shaders use resources that aren't bound.
- (void)useResource:(nonnull id<MTLResource>)resource usage:(MTLResourceUsage)usage API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0));
/// Says that shaders use resources that aren't bound.
- (void)useResources:(id<MTLResource> _Nonnull const __unsafe_unretained * _Nonnull)resources count:(NSUInteger)count usage:(MTLResourceUsage)usage API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0));
/// Says that shaders use resources that aren't bound.
- (void)useResource:(nonnull id<MTLResource>)resource usage:(MTLResourceUsage)usage stages:(MTLRenderStages)stages API_AVAILABLE(macos(10.15), ios(13.0));
/// Says that shaders use resources that aren't bound.
- (void)useResources:(id<MTLResource> _Nonnull const __unsafe_unretained * _Nonnull)resources count:(NSUInteger)count usage:(MTLResourceUsage)usage stages:(MTLRenderStages)stages API_AVAILABLE(macos(10.15), ios(13.0));
/// Says that shaders use what is in heaps.
- (void)useHeap:(nonnull id<MTLHeap>)heap API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0));
/// Says that shaders use what is in heaps.
- (void)useHeaps:(id<MTLHeap> _Nonnull const __unsafe_unretained * _Nonnull)heaps count:(NSUInteger)count API_DEPRECATED("No longer supported.", macos(10.13, 13.0), ios(11.0, 16.0));
/// Says that shaders use what is in heaps.
- (void)useHeap:(nonnull id<MTLHeap>)heap stages:(MTLRenderStages)stages API_AVAILABLE(macos(10.15), ios(13.0));
/// Says that shaders use what is in heaps.
- (void)useHeaps:(id<MTLHeap> _Nonnull const __unsafe_unretained * _Nonnull)heaps count:(NSUInteger)count stages:(MTLRenderStages)stages API_AVAILABLE(macos(10.15), ios(13.0));
/// Does commands of a buffer.
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandBuffer withRange:(NSRange)executionRange API_AVAILABLE(macos(10.14), ios(12.0));
/// Does commands of a buffer.
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandbuffer indirectBuffer:(nonnull id<MTLBuffer>)indirectRangeBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(13.0));
/// Makes what was written visible to what follows.
- (void)memoryBarrierWithScope:(MTLBarrierScope)scope afterStages:(MTLRenderStages)after beforeStages:(MTLRenderStages)before API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(16.0));
/// Makes what was written visible to what follows.
- (void)memoryBarrierWithResources:(id<MTLResource> _Nonnull const __unsafe_unretained * _Nonnull)resources count:(NSUInteger)count afterStages:(MTLRenderStages)after beforeStages:(MTLRenderStages)before API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(16.0));
/// Writes counters down.
- (void)sampleCountersInBuffer:(nonnull id<MTLCounterSampleBuffer>)sampleBuffer atSampleIndex:(NSUInteger)sampleIndex withBarrier:(BOOL)barrier API_AVAILABLE(macos(10.15), ios(14.0));
/// Sets the color attachment map.
- (void)setColorAttachmentMap:(nullable MTLLogicalToPhysicalColorAttachmentMap *)mapping API_AVAILABLE(macos(26.0), ios(26.0));
@end

#ifdef __cplusplus
}
#endif
