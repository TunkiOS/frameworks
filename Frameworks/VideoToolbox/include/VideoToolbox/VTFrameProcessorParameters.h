#pragma once

#include <CoreMedia/CMBase.h>
#include <Foundation/Foundation.h>
#include <VideoToolbox/VTFrameProcessorFrame.h>

#ifdef __OBJC__
NS_HEADER_AUDIT_BEGIN(nullability)

/// What every effect's parameters have: the frame to process and where the results go.
API_AVAILABLE(macos(15.4), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@protocol VTFrameProcessorParameters <NSObject>

@required
/// The frame to process.
@property (nonatomic, readonly) VTFrameProcessorFrame *sourceFrame;
@optional
/// The frame that receives the result, for effects that make one.
@property (nonatomic, readonly) VTFrameProcessorFrame *destinationFrame NS_REFINED_FOR_SWIFT;
/// The frames that receive the results, for effects that make several.
@property (nonatomic, readonly) NSArray<VTFrameProcessorFrame *> *destinationFrames NS_REFINED_FOR_SWIFT;
@end
NS_HEADER_AUDIT_END(nullability)
#endif
