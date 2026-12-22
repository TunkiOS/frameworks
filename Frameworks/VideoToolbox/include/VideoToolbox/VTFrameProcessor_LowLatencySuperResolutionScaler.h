#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTFrameProcessorConfiguration.h>
#include <VideoToolbox/VTFrameProcessorParameters.h>
#include <VideoToolbox/VTFrameProcessorFrame.h>

#if !TARGET_OS_SIMULATOR
#ifdef __OBJC__
NS_HEADER_AUDIT_BEGIN(nullability, sendability)

/// Sets up a scaler that enlarges video with little delay.
API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
NS_SWIFT_SENDABLE
@interface VTLowLatencySuperResolutionScalerConfiguration : NSObject <VTFrameProcessorConfiguration>

/// Describes a scaler. It never refuses, so check `supported` before using it.
- (instancetype)initWithFrameWidth:(NSInteger)frameWidth frameHeight:(NSInteger)frameHeight scaleFactor:(float)scaleFactor;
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
/// How many times longer each side becomes.
@property (nonatomic, readonly) float scaleFactor;
/// The largest frames the processor takes.
@property (class, nonatomic, readonly) CMVideoDimensions maximumDimensions;
/// The smallest frames the processor takes.
@property (class, nonatomic, readonly) CMVideoDimensions minimumDimensions;
/// Whether this machine can run the processor.
@property (class, nonatomic, readonly, getter=isSupported) BOOL supported;
/// The scales the processor can make.
@property (class, nonatomic, readonly) NSArray<NSNumber*> *supportedScaleFactors API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The scales the processor can make for frames of a size.
+ (NSArray<NSNumber*>*)supportedScaleFactorsForFrameWidth:(NSInteger)frameWidth frameHeight:(NSInteger)frameHeight NS_REFINED_FOR_SWIFT;
/// The longest side a source frame can have at a scale, in pixels.
+ (NSInteger)maximumDimensionForSpatialScaleFactor:(float)spatialScaleFactor API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The most pixels a source frame can have at a scale.
+ (NSInteger)maximumPixelCountForSpatialScaleFactor:(float)spatialScaleFactor API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
@end

/// One frame to enlarge.
API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface VTLowLatencySuperResolutionScalerParameters : NSObject <VTFrameProcessorParameters>

/// Describes one frame's scaling.
- (instancetype)initWithSourceFrame:(VTFrameProcessorFrame *)sourceFrame destinationFrame:(VTFrameProcessorFrame *)destinationFrame;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The frame to process.
@property (nonatomic, readonly) VTFrameProcessorFrame *sourceFrame;
/// The frame that receives the result.
@property (nonatomic, readonly) VTFrameProcessorFrame *destinationFrame;
@end
NS_HEADER_AUDIT_END(nullability, sendability)
#endif
#endif
