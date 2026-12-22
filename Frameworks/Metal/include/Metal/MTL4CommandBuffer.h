#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLCommandBuffer.h>
#import <Metal/MTL4RenderCommandEncoder.h>
#import <Metal/MTL4BufferRange.h>

@protocol MTLDevice;
@protocol MTLLogState;
@protocol MTLResidencySet;
@protocol MTL4CommandAllocator;
@protocol MTL4ComputeCommandEncoder;
@protocol MTL4CounterHeap;
@protocol MTL4MachineLearningCommandEncoder;
@class MTL4RenderPassDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CommandBufferOptions : NSObject <NSCopying>
@property (readwrite, retain, nonatomic, nullable) id<MTLLogState> logState;
@end

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CommandBuffer <NSObject>
@property (readonly) id<MTLDevice> _Nonnull device;
@property (copy, atomic, nullable) NSString *label;
- (void)beginCommandBufferWithAllocator:(nonnull id<MTL4CommandAllocator>)allocator;
- (void)beginCommandBufferWithAllocator:(nonnull id<MTL4CommandAllocator>)allocator options:(nonnull MTL4CommandBufferOptions *)options;
- (void)endCommandBuffer;
- (nullable id<MTL4RenderCommandEncoder>)renderCommandEncoderWithDescriptor:(nonnull MTL4RenderPassDescriptor *)descriptor;
- (nullable id<MTL4RenderCommandEncoder>)renderCommandEncoderWithDescriptor:(nonnull MTL4RenderPassDescriptor *)descriptor options:(MTL4RenderEncoderOptions)options;
- (nullable id<MTL4ComputeCommandEncoder>)computeCommandEncoder;
- (nullable id<MTL4MachineLearningCommandEncoder>)machineLearningCommandEncoder;
- (void)useResidencySet:(nonnull id<MTLResidencySet>)residencySet;
- (void)useResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count;
- (void)pushDebugGroup:(nonnull NSString *)string;
- (void)popDebugGroup;
- (void)writeTimestampIntoHeap:(nonnull id<MTL4CounterHeap>)counterHeap atIndex:(NSUInteger)index API_AVAILABLE(macos(26.0), ios(26.0));
- (void)resolveCounterHeap:(nonnull id<MTL4CounterHeap>)counterHeap withRange:(NSRange)range intoBuffer:(MTL4BufferRange)bufferRange waitFence:(nullable id<MTLFence>)fenceToWait updateFence:(nullable id<MTLFence>)fenceToUpdate API_AVAILABLE(macos(26.0), ios(26.0));
@end

#ifdef __cplusplus
}
#endif
