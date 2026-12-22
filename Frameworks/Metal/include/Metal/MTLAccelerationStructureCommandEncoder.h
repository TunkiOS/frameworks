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

API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0))
@protocol MTLAccelerationStructureCommandEncoder <MTLCommandEncoder>
- (void)buildAccelerationStructure:(nonnull id<MTLAccelerationStructure>)accelerationStructure descriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor scratchBuffer:(nonnull id<MTLBuffer>)scratchBuffer scratchBufferOffset:(NSUInteger)scratchBufferOffset;
- (void)refitAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure descriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor destination:(nullable id<MTLAccelerationStructure>)destinationAccelerationStructure scratchBuffer:(nullable id<MTLBuffer>)scratchBuffer scratchBufferOffset:(NSUInteger)scratchBufferOffset;
- (void)refitAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure descriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor destination:(nullable id<MTLAccelerationStructure>)destinationAccelerationStructure scratchBuffer:(nullable id<MTLBuffer>)scratchBuffer scratchBufferOffset:(NSUInteger)scratchBufferOffset options:(MTLAccelerationStructureRefitOptions)options API_AVAILABLE(macos(13.0), ios(16.0));
- (void)copyAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure toAccelerationStructure:(nonnull id<MTLAccelerationStructure>)destinationAccelerationStructure;
- (void)writeCompactedAccelerationStructureSize:(nonnull id<MTLAccelerationStructure>)accelerationStructure toBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset;
- (void)writeCompactedAccelerationStructureSize:(nonnull id<MTLAccelerationStructure>)accelerationStructure toBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset sizeDataType:(MTLDataType)sizeDataType API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0));
- (void)copyAndCompactAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure toAccelerationStructure:(nonnull id<MTLAccelerationStructure>)destinationAccelerationStructure;
- (void)updateFence:(nonnull id<MTLFence>)fence;
- (void)waitForFence:(nonnull id<MTLFence>)fence;
- (void)useResource:(nonnull id<MTLResource>)resource usage:(MTLResourceUsage)usage;
- (void)useResources:(id<MTLResource> _Nonnull const __unsafe_unretained * _Nonnull)resources count:(NSUInteger)count usage:(MTLResourceUsage)usage;
- (void)useHeap:(nonnull id<MTLHeap>)heap;
- (void)useHeaps:(id<MTLHeap> _Nonnull const __unsafe_unretained * _Nonnull)heaps count:(NSUInteger)count;
- (void)sampleCountersInBuffer:(nonnull id<MTLCounterSampleBuffer>)sampleBuffer atSampleIndex:(NSUInteger)sampleIndex withBarrier:(BOOL)barrier API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0))
@interface MTLAccelerationStructurePassSampleBufferAttachmentDescriptor : NSObject <NSCopying>
@property (retain, nonatomic, nullable) id<MTLCounterSampleBuffer> sampleBuffer;
@property (nonatomic) NSUInteger startOfEncoderSampleIndex;
@property (nonatomic) NSUInteger endOfEncoderSampleIndex;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0))
@interface MTLAccelerationStructurePassSampleBufferAttachmentDescriptorArray : NSObject
- (nonnull MTLAccelerationStructurePassSampleBufferAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
- (void)setObject:(nullable MTLAccelerationStructurePassSampleBufferAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), ios(16.0))
@interface MTLAccelerationStructurePassDescriptor : NSObject <NSCopying>
+ (nonnull MTLAccelerationStructurePassDescriptor *)accelerationStructurePassDescriptor;
@property (readonly) MTLAccelerationStructurePassSampleBufferAttachmentDescriptorArray * _Nonnull sampleBufferAttachments;
@end

#ifdef __cplusplus
}
#endif
