#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLIndirectCommandEncoder.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLIndirectCommandType : NSUInteger;
typedef enum MTLIndirectCommandType MTLIndirectCommandType;

/// Which commands such a buffer can have.
enum API_AVAILABLE(macos(10.14), ios(12.0)) MTLIndirectCommandType : NSUInteger {
    /// Draw.
    MTLIndirectCommandTypeDraw = (1 << 0),
    /// Draw indexed.
    MTLIndirectCommandTypeDrawIndexed = (1 << 1),
    /// Draw patches.
    MTLIndirectCommandTypeDrawPatches API_AVAILABLE(tvos(14.5)) = (1 << 2),
    /// Draw indexed patches.
    MTLIndirectCommandTypeDrawIndexedPatches API_AVAILABLE(tvos(14.5)) = (1 << 3),
    /// Concurrent dispatch.
    MTLIndirectCommandTypeConcurrentDispatch API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0)) = (1 << 5),
    /// Concurrent dispatch threads.
    MTLIndirectCommandTypeConcurrentDispatchThreads API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0)) = (1 << 6),
    /// Draw mesh threadgroups.
    MTLIndirectCommandTypeDrawMeshThreadgroups API_AVAILABLE(macos(14.0), ios(17.0), tvos(18.1), visionos(2.1)) = (1 << 7),
    /// Draw mesh threads.
    MTLIndirectCommandTypeDrawMeshThreads API_AVAILABLE(macos(14.0), ios(17.0), tvos(18.1), visionos(2.1)) = (1 << 8)
};

/// Which commands to do, from a buffer.
typedef struct {
    /// The location.
    uint32_t location;
    /// The length.
    uint32_t length;
} MTLIndirectCommandBufferExecutionRange API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(13.0));
/// Says which commands to do.
NS_INLINE API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(13.0)) MTLIndirectCommandBufferExecutionRange MTLIndirectCommandBufferExecutionRangeMake(uint32_t location, uint32_t length) {
    return (MTLIndirectCommandBufferExecutionRange){.location = location, .length = length};
}

/// Describes commands that can be done again.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14), ios(12.0))
@interface MTLIndirectCommandBufferDescriptor : NSObject <NSCopying>
/// The command types.
@property (readwrite, nonatomic) MTLIndirectCommandType commandTypes;
/// Whether the pipeline state is that of the pass.
@property (readwrite, nonatomic) BOOL inheritPipelineState API_AVAILABLE(ios(13.0), macos(10.14));
/// Whether the buffers is that of the pass.
@property (readwrite, nonatomic) BOOL inheritBuffers;
/// Whether the depth stencil state is that of the pass.
@property (readwrite, nonatomic) BOOL inheritDepthStencilState API_AVAILABLE(ios(26.0), macos(26.0));
/// Whether the depth bias is that of the pass.
@property (readwrite, nonatomic) BOOL inheritDepthBias API_AVAILABLE(ios(26.0), macos(26.0));
/// Whether the depth clip mode is that of the pass.
@property (readwrite, nonatomic) BOOL inheritDepthClipMode API_AVAILABLE(ios(26.0), macos(26.0));
/// Whether the cull mode is that of the pass.
@property (readwrite, nonatomic) BOOL inheritCullMode API_AVAILABLE(ios(26.0), macos(26.0));
/// Whether the front facing winding is that of the pass.
@property (readwrite, nonatomic) BOOL inheritFrontFacingWinding API_AVAILABLE(ios(26.0), macos(26.0));
/// Whether the triangle fill mode is that of the pass.
@property (readwrite, nonatomic) BOOL inheritTriangleFillMode API_AVAILABLE(ios(26.0), macos(26.0));
/// The most there can be: vertex buffer bind count.
@property (readwrite, nonatomic) NSUInteger maxVertexBufferBindCount;
/// The most there can be: fragment buffer bind count.
@property (readwrite, nonatomic) NSUInteger maxFragmentBufferBindCount;
/// The most there can be: kernel buffer bind count.
@property (readwrite, nonatomic) NSUInteger maxKernelBufferBindCount API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0));
/// The most there can be: kernel threadgroup memory bind count.
@property (readwrite, nonatomic) NSUInteger maxKernelThreadgroupMemoryBindCount API_AVAILABLE(ios(17.0), macos(14.0));
/// The most there can be: object buffer bind count.
@property (readwrite, nonatomic) NSUInteger maxObjectBufferBindCount API_AVAILABLE(ios(17.0), macos(14.0), tvos(18.1), visionos(2.1));
/// The most there can be: mesh buffer bind count.
@property (readwrite, nonatomic) NSUInteger maxMeshBufferBindCount API_AVAILABLE(ios(17.0), macos(14.0), tvos(18.1), visionos(2.1));
/// The most there can be: object threadgroup memory bind count.
@property (readwrite, nonatomic) NSUInteger maxObjectThreadgroupMemoryBindCount API_AVAILABLE(ios(17.0), macos(14.0), tvos(18.1), visionos(2.1));
/// Whether it can do this: ray tracing.
@property (readwrite, nonatomic) BOOL supportRayTracing API_AVAILABLE(ios(16.0), macos(13.0));
/// Whether it can do this: dynamic attribute stride.
@property (readwrite, nonatomic) BOOL supportDynamicAttributeStride API_AVAILABLE(ios(17.0), macos(14.0));
/// Whether it can do this: color attachment mapping.
@property (nonatomic) BOOL supportColorAttachmentMapping API_AVAILABLE(ios(26.0), macos(26.0));
@end

/// Commands that can be done again.
API_AVAILABLE(ios(12.0), macos(10.14))
@protocol MTLIndirectCommandBuffer <MTLResource>
/// The size.
@property (readonly) NSUInteger size;
/// Its number for shaders.
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
/// Empties commands.
- (void)resetWithRange:(NSRange)range;
/// The command at an index.
- (nonnull id<MTLIndirectRenderCommand>)indirectRenderCommandAtIndex:(NSUInteger)commandIndex;
/// The command at an index.
- (nonnull id<MTLIndirectComputeCommand>)indirectComputeCommandAtIndex:(NSUInteger)commandIndex API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0));
@end

#ifdef __cplusplus
}
#endif
