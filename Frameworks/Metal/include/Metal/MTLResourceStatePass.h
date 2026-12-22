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

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLResourceStatePassSampleBufferAttachmentDescriptor : NSObject <NSCopying>
@property (retain, nonatomic, nullable) id<MTLCounterSampleBuffer> sampleBuffer;
@property (nonatomic) NSUInteger startOfEncoderSampleIndex;
@property (nonatomic) NSUInteger endOfEncoderSampleIndex;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLResourceStatePassSampleBufferAttachmentDescriptorArray : NSObject
- (nonnull MTLResourceStatePassSampleBufferAttachmentDescriptor *)objectAtIndexedSubscript:(NSUInteger)attachmentIndex;
- (void)setObject:(nullable MTLResourceStatePassSampleBufferAttachmentDescriptor *)attachment atIndexedSubscript:(NSUInteger)attachmentIndex;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLResourceStatePassDescriptor : NSObject <NSCopying>
+ (nonnull MTLResourceStatePassDescriptor *)resourceStatePassDescriptor;
@property (readonly) MTLResourceStatePassSampleBufferAttachmentDescriptorArray * _Nonnull sampleBufferAttachments API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0));
@end

#ifdef __cplusplus
}
#endif
