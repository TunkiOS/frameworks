#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLBuffer.h>
#import <Metal/MTLArgument.h>
#import <Metal/MTLCommandEncoder.h>
#import <Metal/MTLFence.h>
#import <Metal/MTLCommandBuffer.h>
#import <Metal/MTLAccelerationStructure.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Records commands for these structures.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0))
@protocol MTLAccelerationStructureCommandEncoder <MTLCommandEncoder>
/// Has a structure made or renewed: build.
- (void)buildAccelerationStructure:(nonnull id<MTLAccelerationStructure>)accelerationStructure descriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor scratchBuffer:(nonnull id<MTLBuffer>)scratchBuffer scratchBufferOffset:(NSUInteger)scratchBufferOffset;
/// Has a structure made or renewed: refit.
- (void)refitAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure descriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor destination:(nullable id<MTLAccelerationStructure>)destinationAccelerationStructure scratchBuffer:(nullable id<MTLBuffer>)scratchBuffer scratchBufferOffset:(NSUInteger)scratchBufferOffset;
/// Has a structure made or renewed: refit.
- (void)refitAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure descriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor destination:(nullable id<MTLAccelerationStructure>)destinationAccelerationStructure scratchBuffer:(nullable id<MTLBuffer>)scratchBuffer scratchBufferOffset:(NSUInteger)scratchBufferOffset options:(MTLAccelerationStructureRefitOptions)options API_AVAILABLE(macos(13.0), ios(16.0));
/// Copies a structure.
- (void)copyAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure toAccelerationStructure:(nonnull id<MTLAccelerationStructure>)destinationAccelerationStructure;
/// Writes down how small a structure could be.
- (void)writeCompactedAccelerationStructureSize:(nonnull id<MTLAccelerationStructure>)accelerationStructure toBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset;
/// Writes down how small a structure could be.
- (void)writeCompactedAccelerationStructureSize:(nonnull id<MTLAccelerationStructure>)accelerationStructure toBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset sizeDataType:(MTLDataType)sizeDataType API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
/// Copies a structure and makes it smaller.
- (void)copyAndCompactAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure toAccelerationStructure:(nonnull id<MTLAccelerationStructure>)destinationAccelerationStructure;
/// Lets go who waits for a fence after this pass.
- (void)updateFence:(nonnull id<MTLFence>)fence;
/// Waits for a fence before this pass.
- (void)waitForFence:(nonnull id<MTLFence>)fence;
/// Says that shaders use resources that aren't bound.
- (void)useResource:(nonnull id<MTLResource>)resource usage:(MTLResourceUsage)usage;
/// Says that shaders use resources that aren't bound.
- (void)useResources:(id<MTLResource> _Nonnull const __unsafe_unretained * _Nonnull)resources count:(NSUInteger)count usage:(MTLResourceUsage)usage;
/// Says that shaders use what is in heaps.
- (void)useHeap:(nonnull id<MTLHeap>)heap;
/// Says that shaders use what is in heaps.
- (void)useHeaps:(id<MTLHeap> _Nonnull const __unsafe_unretained * _Nonnull)heaps count:(NSUInteger)count;
/// Writes counters down.
- (void)sampleCountersInBuffer:(nonnull id<MTLCounterSampleBuffer>)sampleBuffer atSampleIndex:(NSUInteger)sampleIndex withBarrier:(BOOL)barrier API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
@end

/// Where a pass writes counters down.
__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0))
@interface MTLAccelerationStructurePassSampleBufferAttachmentDescriptor : NSObject <NSCopying>
/// The sample buffer.
@property (retain, nonatomic, nullable) id<MTLCounterSampleBuffer> sampleBuffer;
/// The start of encoder sample index.
@property (nonatomic) NSUInteger startOfEncoderSampleIndex;
/// The end of encoder sample index.
@property (nonatomic) NSUInteger endOfEncoderSampleIndex;
@end

/// Where a pass writes counters down, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0))
@interface MTLAccelerationStructurePassSampleBufferAttachmentDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLAccelerationStructurePassSampleBufferAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
/// Sets the one at an index.
- (void)setObject:(nullable MTLAccelerationStructurePassSampleBufferAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

/// Describes a pass for these structures.
__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0))
@interface MTLAccelerationStructurePassDescriptor : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLAccelerationStructurePassDescriptor *)accelerationStructurePassDescriptor;
/// The sample buffer attachments.
@property (readonly) MTLAccelerationStructurePassSampleBufferAttachmentDescriptorArray * _Nonnull sampleBufferAttachments;
@end

#ifdef __cplusplus
}
#endif
