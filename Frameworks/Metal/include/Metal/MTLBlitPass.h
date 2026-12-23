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
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLBlitPassSampleBufferAttachmentDescriptor : NSObject <NSCopying>
/// The sample buffer.
@property (retain, nonatomic, nullable) id<MTLCounterSampleBuffer> sampleBuffer;
/// The start of encoder sample index.
@property (nonatomic) NSUInteger startOfEncoderSampleIndex;
/// The end of encoder sample index.
@property (nonatomic) NSUInteger endOfEncoderSampleIndex;
@end

/// Where a pass writes counters down, by index.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLBlitPassSampleBufferAttachmentDescriptorArray : NSObject
/// The one at an index.
- (nonnull MTLBlitPassSampleBufferAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
/// Sets the one at an index.
- (void)setObject:(nullable MTLBlitPassSampleBufferAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

/// Describes a pass that copies.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0))
@interface MTLBlitPassDescriptor : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLBlitPassDescriptor *)blitPassDescriptor;
/// The sample buffer attachments.
@property (readonly) MTLBlitPassSampleBufferAttachmentDescriptorArray * _Nonnull sampleBufferAttachments;
@end

#ifdef __cplusplus
}
#endif
