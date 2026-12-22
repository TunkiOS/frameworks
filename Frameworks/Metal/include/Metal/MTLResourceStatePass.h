#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLCounters.h>

@protocol MTLDevice;

#ifdef __cplusplus
extern "C" {
#endif

/// Where a pass writes counters down.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLResourceStatePassSampleBufferAttachmentDescriptor : NSObject <NSCopying>
/// The sample buffer.
@property (retain, nonatomic, nullable) id<MTLCounterSampleBuffer> sampleBuffer;
/// The start of encoder sample index.
@property (nonatomic) NSUInteger startOfEncoderSampleIndex;
/// The end of encoder sample index.
@property (nonatomic) NSUInteger endOfEncoderSampleIndex;
@end

/// Where a pass writes counters down, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLResourceStatePassSampleBufferAttachmentDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLResourceStatePassSampleBufferAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
/// Sets the one at an index.
- (void)setObject:(nullable MTLResourceStatePassSampleBufferAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

/// Describes a pass that gives textures memory.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLResourceStatePassDescriptor : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLResourceStatePassDescriptor *)resourceStatePassDescriptor;
/// The sample buffer attachments.
@property (readonly) MTLResourceStatePassSampleBufferAttachmentDescriptorArray * _Nonnull sampleBufferAttachments API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@end

#ifdef __cplusplus
}
#endif
