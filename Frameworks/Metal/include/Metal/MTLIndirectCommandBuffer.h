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

enum API_AVAILABLE(macos(10.14), ios(12.0)) MTLIndirectCommandType : NSUInteger {
    MTLIndirectCommandTypeDraw = (1 << 0),
    MTLIndirectCommandTypeDrawIndexed = (1 << 1),
    MTLIndirectCommandTypeDrawPatches API_AVAILABLE(tvos(14.5)) = (1 << 2),
    MTLIndirectCommandTypeDrawIndexedPatches API_AVAILABLE(tvos(14.5)) = (1 << 3),
    MTLIndirectCommandTypeConcurrentDispatch API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0)) = (1 << 5),
    MTLIndirectCommandTypeConcurrentDispatchThreads API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0)) = (1 << 6),
    MTLIndirectCommandTypeDrawMeshThreadgroups API_AVAILABLE(macos(14.0), ios(17.0), tvos(18.1), visionos(2.1)) = (1 << 7),
    MTLIndirectCommandTypeDrawMeshThreads API_AVAILABLE(macos(14.0), ios(17.0), tvos(18.1), visionos(2.1)) = (1 << 8)
};

typedef struct {
    uint32_t location;
    uint32_t length;
} MTLIndirectCommandBufferExecutionRange API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(13.0));
NS_INLINE API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(13.0)) MTLIndirectCommandBufferExecutionRange MTLIndirectCommandBufferExecutionRangeMake(uint32_t location, uint32_t length) {
    return (MTLIndirectCommandBufferExecutionRange){.location = location, .length = length};
}

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14), ios(12.0))
@interface MTLIndirectCommandBufferDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) MTLIndirectCommandType commandTypes;
@property (readwrite, nonatomic) BOOL inheritPipelineState API_AVAILABLE(ios(13.0), macos(10.14));
@property (readwrite, nonatomic) BOOL inheritBuffers;
@property (readwrite, nonatomic) BOOL inheritDepthStencilState API_AVAILABLE(ios(26.0), macos(26.0));
@property (readwrite, nonatomic) BOOL inheritDepthBias API_AVAILABLE(ios(26.0), macos(26.0));
@property (readwrite, nonatomic) BOOL inheritDepthClipMode API_AVAILABLE(ios(26.0), macos(26.0));
@property (readwrite, nonatomic) BOOL inheritCullMode API_AVAILABLE(ios(26.0), macos(26.0));
@property (readwrite, nonatomic) BOOL inheritFrontFacingWinding API_AVAILABLE(ios(26.0), macos(26.0));
@property (readwrite, nonatomic) BOOL inheritTriangleFillMode API_AVAILABLE(ios(26.0), macos(26.0));
@property (readwrite, nonatomic) NSUInteger maxVertexBufferBindCount;
@property (readwrite, nonatomic) NSUInteger maxFragmentBufferBindCount;
@property (readwrite, nonatomic) NSUInteger maxKernelBufferBindCount API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0));
@property (readwrite, nonatomic) NSUInteger maxKernelThreadgroupMemoryBindCount API_AVAILABLE(ios(17.0), macos(14.0));
@property (readwrite, nonatomic) NSUInteger maxObjectBufferBindCount API_AVAILABLE(ios(17.0), macos(14.0), tvos(18.1), visionos(2.1));
@property (readwrite, nonatomic) NSUInteger maxMeshBufferBindCount API_AVAILABLE(ios(17.0), macos(14.0), tvos(18.1), visionos(2.1));
@property (readwrite, nonatomic) NSUInteger maxObjectThreadgroupMemoryBindCount API_AVAILABLE(ios(17.0), macos(14.0), tvos(18.1), visionos(2.1));
@property (readwrite, nonatomic) BOOL supportRayTracing API_AVAILABLE(ios(16.0), macos(13.0));
@property (readwrite, nonatomic) BOOL supportDynamicAttributeStride API_AVAILABLE(ios(17.0), macos(14.0));
@property (nonatomic) BOOL supportColorAttachmentMapping API_AVAILABLE(ios(26.0), macos(26.0));
@end

API_AVAILABLE(ios(12.0), macos(10.14))
@protocol MTLIndirectCommandBuffer <MTLResource>
@property (readonly) NSUInteger size;
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
- (void)resetWithRange:(NSRange)range;
- (nonnull id<MTLIndirectRenderCommand>)indirectRenderCommandAtIndex:(NSUInteger)commandIndex;
- (nonnull id<MTLIndirectComputeCommand>)indirectComputeCommandAtIndex:(NSUInteger)commandIndex API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0));
@end

#ifdef __cplusplus
}
#endif
