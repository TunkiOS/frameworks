#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CGBase.h>
#import <CoreGraphics/CGGeometry.h>
#import <CoreMedia/CMFormatDescription.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The largest rectangle of a shape that fits into another, in its middle.
extern CGRect AVMakeRectWithAspectRatioInsideRect(CGSize aspectRatio, CGRect boundingRect) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Sizes in objects.
@interface NSValue(NSValueCMVideoDimensionsExtensions)
/// An object with a size in pixels.
+ (NSValue *)valueWithCMVideoDimensions:(CMVideoDimensions)dimensions API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// The size in it.
@property (readonly) CMVideoDimensions CMVideoDimensionsValue API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
