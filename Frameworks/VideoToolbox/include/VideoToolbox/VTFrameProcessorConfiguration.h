#pragma once

#include <CoreMedia/CMBase.h>
#include <Foundation/Foundation.h>
#include <CoreMedia/CMFormatDescription.h>

#ifdef __OBJC__
NS_HEADER_AUDIT_BEGIN(nullability)

/// What every effect's configuration has: the frames it takes and gives.
API_AVAILABLE(macos(15.4), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
NS_SWIFT_SENDABLE
@protocol VTFrameProcessorConfiguration <NSObject>

@required
/// Whether this machine can run the processor.
@property (class, nonatomic, readonly, getter=isSupported) BOOL supported;
/// The pixel formats the processor takes.
@property (nonatomic, readonly) NSArray<NSNumber *> *frameSupportedPixelFormats NS_REFINED_FOR_SWIFT;
/// Attributes for buffers that can hold source frames.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *NS_SWIFT_SENDABLE sourcePixelBufferAttributes;
/// Attributes for buffers that can hold destination frames.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *NS_SWIFT_SENDABLE destinationPixelBufferAttributes;
@optional
/// How many frames after the source the effect uses.
@property (nonatomic, readonly) NSInteger nextFrameCount NS_REFINED_FOR_SWIFT;
/// How many frames before the source the effect uses.
@property (nonatomic, readonly) NSInteger previousFrameCount NS_REFINED_FOR_SWIFT;
/// The largest frames the processor takes.
@property (class, nonatomic, readonly) CMVideoDimensions maximumDimensions NS_REFINED_FOR_SWIFT;
/// The smallest frames the processor takes.
@property (class, nonatomic, readonly) CMVideoDimensions minimumDimensions NS_REFINED_FOR_SWIFT;
@end
NS_HEADER_AUDIT_END(nullability)
#endif
