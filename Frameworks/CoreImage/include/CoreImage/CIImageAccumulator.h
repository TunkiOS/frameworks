#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CoreImageDefines.h>
#include <CoreImage/CIImage.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// Keeps an image that changes, such as a painting.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface CIImageAccumulator : NSObject {
@protected
    void *_state;
}
/// A new, clear accumulator; nil without an area.
+ (nullable instancetype)imageAccumulatorWithExtent:(CGRect)extent format:(CIFormat)format;
/// A new, clear accumulator; nil without an area.
+ (nullable instancetype)imageAccumulatorWithExtent:(CGRect)extent format:(CIFormat)format colorSpace:(nonnull CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.7));
/// Makes a clear accumulator, or returns nil without an area.
- (nullable instancetype)initWithExtent:(CGRect)extent format:(CIFormat)format;
/// Makes a clear accumulator, or returns nil without an area.
- (nullable instancetype)initWithExtent:(CGRect)extent format:(CIFormat)format colorSpace:(nonnull CGColorSpaceRef)colorSpace API_AVAILABLE(macos(10.7));
/// The area it covers.
@property (readonly) CGRect extent;
/// The format of its pixels.
@property (readonly) CIFormat format;
/// The image as it is now.
- (nonnull CIImage *)image;
/// Replaces the image.
- (void)setImage:(nonnull CIImage *)image;
/// Replaces the part inside a rectangle.
- (void)setImage:(nonnull CIImage *)image dirtyRect:(CGRect)dirtyRect;
/// Makes it clear again.
- (void)clear;
@end

#endif

#ifdef __cplusplus
}
#endif
