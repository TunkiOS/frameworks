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

/// For the newer commands: how to make a command buffer.
API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTL4CommandBufferOptions : NSObject <NSCopying>
/// The log state.
@property (readwrite, retain, nonatomic, nullable) id<MTLLogState> logState;
@end

/// For the newer commands: command buffer.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4CommandBuffer <NSObject>
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// Starts to record.
- (void)beginCommandBufferWithAllocator:(nonnull id<MTL4CommandAllocator>)allocator;
/// Starts to record.
- (void)beginCommandBufferWithAllocator:(nonnull id<MTL4CommandAllocator>)allocator options:(nonnull MTL4CommandBufferOptions *)options;
/// Ends recording.
- (void)endCommandBuffer;
/// Starts a pass for render commands.
- (nullable id<MTL4RenderCommandEncoder>)renderCommandEncoderWithDescriptor:(nonnull MTL4RenderPassDescriptor *)descriptor;
/// Starts a pass for render commands.
- (nullable id<MTL4RenderCommandEncoder>)renderCommandEncoderWithDescriptor:(nonnull MTL4RenderPassDescriptor *)descriptor options:(MTL4RenderEncoderOptions)options;
/// Starts a pass for compute commands.
- (nullable id<MTL4ComputeCommandEncoder>)computeCommandEncoder;
/// Starts a pass for machine learning commands.
- (nullable id<MTL4MachineLearningCommandEncoder>)machineLearningCommandEncoder;
/// Has sets in memory for this work.
- (void)useResidencySet:(nonnull id<MTLResidencySet>)residencySet;
/// Has sets in memory for this work.
- (void)useResidencySets:(id<MTLResidencySet> _Nonnull const __unsafe_unretained * _Nonnull)residencySets count:(NSUInteger)count;
/// Starts a named part.
- (void)pushDebugGroup:(nonnull NSString *)string;
/// Ends the named part.
- (void)popDebugGroup;
/// Writes the time down.
- (void)writeTimestampIntoHeap:(nonnull id<MTL4CounterHeap>)counterHeap atIndex:(NSUInteger)index API_AVAILABLE(macos(26.0), ios(26.0));
/// Makes values of counters readable.
- (void)resolveCounterHeap:(nonnull id<MTL4CounterHeap>)counterHeap withRange:(NSRange)range intoBuffer:(MTL4BufferRange)bufferRange waitFence:(nullable id<MTLFence>)fenceToWait updateFence:(nullable id<MTLFence>)fenceToUpdate API_AVAILABLE(macos(26.0), ios(26.0));
@end

#ifdef __cplusplus
}
#endif
