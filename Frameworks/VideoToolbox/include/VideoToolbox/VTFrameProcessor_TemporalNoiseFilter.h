#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTFrameProcessorConfiguration.h>
#include <VideoToolbox/VTFrameProcessorParameters.h>
#include <VideoToolbox/VTFrameProcessorFrame.h>

#if !TARGET_OS_SIMULATOR
#ifdef __OBJC__
NS_HEADER_AUDIT_BEGIN(nullability, sendability)

/// Sets up a filter that removes noise by comparing neighboring frames.
API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(tvos, watchos)
NS_SWIFT_SENDABLE
VT_EXPORT @interface VTTemporalNoiseFilterConfiguration : NSObject <VTFrameProcessorConfiguration>

/// Describes a filter, or gives nil for a size or format the processor cannot take.
- (nullable instancetype)initWithFrameWidth:(NSInteger)frameWidth frameHeight:(NSInteger)frameHeight sourcePixelFormat:(OSType)sourcePixelFormat;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The width of source frames, in pixels.
@property (nonatomic, readonly) NSInteger frameWidth;
/// The height of source frames, in pixels.
@property (nonatomic, readonly) NSInteger frameHeight;
/// The pixel formats the processor takes.
@property (nonatomic, readonly) NSArray<NSNumber *> *frameSupportedPixelFormats NS_REFINED_FOR_SWIFT;
/// Attributes for buffers that can hold source frames.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *NS_SWIFT_SENDABLE sourcePixelBufferAttributes;
/// Attributes for buffers that can hold destination frames.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *NS_SWIFT_SENDABLE destinationPixelBufferAttributes;
/// How many later frames the filter looks at.
@property (nonatomic, readonly) NSInteger nextFrameCount;
/// How many earlier frames the filter looks at.
@property (nonatomic, readonly) NSInteger previousFrameCount;
/// The pixel formats source frames can have.
@property (class, nonatomic, readonly) NSArray<NSNumber *> *supportedSourcePixelFormats NS_REFINED_FOR_SWIFT;
/// The largest frames the processor takes.
@property (class, nonatomic, readonly) CMVideoDimensions maximumDimensions;
/// The smallest frames the processor takes.
@property (class, nonatomic, readonly) CMVideoDimensions minimumDimensions;
/// Whether this machine can run the processor.
@property (class, nonatomic, readonly, getter=isSupported) BOOL supported;
@end

/// One frame to filter, with its neighbors.
API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(tvos, watchos)
VT_EXPORT @interface VTTemporalNoiseFilterParameters : NSObject <VTFrameProcessorParameters>

/// Describes one frame's filtering, or gives nil for a strength outside 0 to 1.
- (nullable instancetype)initWithSourceFrame:(VTFrameProcessorFrame *)sourceFrame nextFrames:(NSArray<VTFrameProcessorFrame *> *)nextFrames previousFrames:(NSArray<VTFrameProcessorFrame *> *)previousFrames destinationFrame:(VTFrameProcessorFrame *)destinationFrame filterStrength:(float)filterStrength hasDiscontinuity:(Boolean)hasDiscontinuity;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The frame to process.
@property (nonatomic, readonly) VTFrameProcessorFrame *sourceFrame;
/// The frames after the source.
@property (nonatomic, readonly) NSArray<VTFrameProcessorFrame *> *nextFrames;
/// The frames before the source.
@property (nonatomic, readonly) NSArray<VTFrameProcessorFrame *> *previousFrames;
/// How strongly to filter, from 0 to 1.
@property (nonatomic) float filterStrength;
/// Whether the source starts a new scene, so earlier frames do not count.
@property (nonatomic) BOOL hasDiscontinuity;
/// The frame that receives the result.
@property (nonatomic, readonly) VTFrameProcessorFrame *destinationFrame;
@end
NS_HEADER_AUDIT_END(nullability, sendability)
#endif
#endif
