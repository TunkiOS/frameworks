#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLCommandBuffer.h>
#import <Metal/MTLCounters.h>

@protocol MTLDevice;

#ifdef __cplusplus
extern "C" {
#endif

/// Where a pass writes counters down.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLComputePassSampleBufferAttachmentDescriptor : NSObject <NSCopying>
/// The sample buffer.
@property (retain, nonatomic, nullable) id<MTLCounterSampleBuffer> sampleBuffer;
/// The start of encoder sample index.
@property (nonatomic) NSUInteger startOfEncoderSampleIndex;
/// The end of encoder sample index.
@property (nonatomic) NSUInteger endOfEncoderSampleIndex;
@end

/// Where a pass writes counters down, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLComputePassSampleBufferAttachmentDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLComputePassSampleBufferAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
/// Sets the one at an index.
- (void)setObject:(nullable MTLComputePassSampleBufferAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

/// Describes a pass that computes.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLComputePassDescriptor : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLComputePassDescriptor *)computePassDescriptor;
/// The dispatch type.
@property (nonatomic) MTLDispatchType dispatchType;
/// The sample buffer attachments.
@property (readonly) MTLComputePassSampleBufferAttachmentDescriptorArray * _Nonnull sampleBufferAttachments;
@end

#ifdef __cplusplus
}
#endif
