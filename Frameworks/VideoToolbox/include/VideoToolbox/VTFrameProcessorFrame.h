#pragma once

#include <CoreMedia/CMBase.h>
#include <CoreVideo/CoreVideo.h>
#include <CoreMedia/CMTime.h>

#ifdef __OBJC__
NS_HEADER_AUDIT_BEGIN(nullability, sendability)

/// A picture and the time it is shown, to process or to receive a result.
API_AVAILABLE(macos(15.4), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface VTFrameProcessorFrame : NSObject

/// Makes a frame, or nil for a buffer that no IOSurface backs.
- (nullable instancetype)initWithBuffer:(CVPixelBufferRef)buffer presentationTimeStamp:(CMTime)presentationTimeStamp;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The frame's picture.
@property (nonatomic, readonly) CVPixelBufferRef buffer;
/// When the frame is shown.
@property (nonatomic, readonly) CMTime presentationTimeStamp;
@end

/// How the content of two frames moves from each to the other.
API_AVAILABLE(macos(15.4), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface VTFrameProcessorOpticalFlow : NSObject

/// Pairs two flows, or gives nil if no IOSurface backs one of them.
- (nullable instancetype)initWithForwardFlow:(CVPixelBufferRef)forwardFlow backwardFlow:(CVPixelBufferRef)backwardFlow;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The movement from the source frame to the next.
@property (nonatomic, readonly) CVPixelBufferRef forwardFlow;
/// The movement from the next frame to the source.
@property (nonatomic, readonly) CVPixelBufferRef backwardFlow;
@end
NS_HEADER_AUDIT_END(nullability, sendability)
#endif
