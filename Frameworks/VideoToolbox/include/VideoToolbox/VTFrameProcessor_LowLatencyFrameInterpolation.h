#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTFrameProcessorConfiguration.h>
#include <VideoToolbox/VTFrameProcessorParameters.h>
#include <VideoToolbox/VTFrameProcessorFrame.h>

#if !TARGET_OS_SIMULATOR
#ifdef __OBJC__
NS_HEADER_AUDIT_BEGIN(nullability, sendability)

/// Sets up frame interpolation with little delay, and scaling along with it if wanted.
API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
NS_SWIFT_SENDABLE
@interface VTLowLatencyFrameInterpolationConfiguration : NSObject <VTFrameProcessorConfiguration>

/// Describes interpolation alone, or gives nil for a size the processor cannot take.
- (nullable instancetype)initWithFrameWidth:(NSInteger)frameWidth frameHeight:(NSInteger)frameHeight numberOfInterpolatedFrames:(NSInteger)numberOfInterpolatedFrames;
/// Describes interpolation with scaling, or gives nil for a size or scale the processor cannot take.
- (nullable instancetype)initWithFrameWidth:(NSInteger)frameWidth frameHeight:(NSInteger)frameHeight spatialScaleFactor:(NSInteger)spatialScaleFactor;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The width of source frames, in pixels.
@property (nonatomic, readonly) NSInteger frameWidth;
/// The height of source frames, in pixels.
@property (nonatomic, readonly) NSInteger frameHeight;
/// How many times longer each side becomes.
@property (nonatomic, readonly) NSInteger spatialScaleFactor;
/// How many frames to make between two.
@property (nonatomic, readonly) NSInteger numberOfInterpolatedFrames;
/// The pixel formats the processor takes.
@property (nonatomic, readonly) NSArray<NSNumber *> *frameSupportedPixelFormats NS_REFINED_FOR_SWIFT;
/// Attributes for buffers that can hold source frames.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *NS_SWIFT_SENDABLE sourcePixelBufferAttributes;
/// Attributes for buffers that can hold destination frames.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *NS_SWIFT_SENDABLE destinationPixelBufferAttributes;
/// Whether this machine can run the processor.
@property (class, nonatomic, readonly, getter=isSupported) BOOL supported;
/// The longest side a source frame can have at a scale, in pixels.
+ (NSInteger)maximumDimensionForSpatialScaleFactor:(NSInteger)spatialScaleFactor API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// The most pixels a source frame can have at a scale.
+ (NSInteger)maximumPixelCountForSpatialScaleFactor:(NSInteger)spatialScaleFactor API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
@end

/// One pair of frames, and the new frames to make between them.
API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface VTLowLatencyFrameInterpolationParameters : NSObject <VTFrameProcessorParameters>

/// Describes the frames to make between two.
- (nullable instancetype)initWithSourceFrame:(VTFrameProcessorFrame *)sourceFrame previousFrame:(VTFrameProcessorFrame *)previousFrame interpolationPhase:(NSArray<NSNumber *> *)interpolationPhase destinationFrames:(NSArray<VTFrameProcessorFrame *> *)destinationFrames NS_REFINED_FOR_SWIFT;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The frame to process.
@property (nonatomic, readonly) VTFrameProcessorFrame *sourceFrame;
/// The frame before the source.
@property (nonatomic, readonly) VTFrameProcessorFrame *previousFrame;
/// How far each new frame is between the two given, from 0 to 1.
@property (nonatomic, readonly) NSArray<NSNumber *> *interpolationPhase NS_REFINED_FOR_SWIFT;
/// The frames that receive the results.
@property (nonatomic, readonly) NSArray<VTFrameProcessorFrame *> *destinationFrames;
@end
NS_HEADER_AUDIT_END(nullability, sendability)
#endif
#endif
