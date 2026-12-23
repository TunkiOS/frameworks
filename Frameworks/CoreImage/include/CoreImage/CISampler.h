#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CoreImageDefines.h>
#include <Foundation/Foundation.h>

@class CIFilterShape;
@class CIImage;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// An image, with how a kernel reads it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4))
@interface CISampler : NSObject <NSCopying> {
@protected
    void *_priv;
}
/// A new sampler for an image.
+ (nonnull instancetype)samplerWithImage:(nonnull CIImage *)im;
/// A new sampler, with options as keys and values up to nil.
+ (nonnull instancetype)samplerWithImage:(nonnull CIImage *)im keysAndValues:(id)key0, ... __attribute__((sentinel(0, 1)));
/// A new sampler with options.
+ (nonnull instancetype)samplerWithImage:(nonnull CIImage *)im options:(nullable NSDictionary *)dict;
/// Reads an image in the usual way.
- (nonnull instancetype)initWithImage:(nonnull CIImage *)im;
/// Reads an image, with options as keys and values up to nil.
- (nonnull instancetype)initWithImage:(nonnull CIImage *)im keysAndValues:(id)key0, ...;
/// Reads an image with options.
- (nonnull instancetype)initWithImage:(nonnull CIImage *)im options:(nullable NSDictionary *)dict __attribute__((objc_designated_initializer));
/// The shape that has pixels.
@property (readonly) CIFilterShape * _Nonnull definition;
/// The area that has pixels.
@property (readonly) CGRect extent;
@end

/// The option for a transform, as an array or an object.
__attribute__((visibility("default"))) extern NSString *const kCISamplerAffineMatrix API_AVAILABLE(macos(10.4));
/// The option for what is around the image.
__attribute__((visibility("default"))) extern NSString *const kCISamplerWrapMode API_AVAILABLE(macos(10.4));
/// The option for what is between pixels.
__attribute__((visibility("default"))) extern NSString *const kCISamplerFilterMode API_AVAILABLE(macos(10.4));
/// Clear pixels are around it.
__attribute__((visibility("default"))) extern NSString *const kCISamplerWrapBlack API_AVAILABLE(macos(10.4));
/// The pixels at the edges go on.
__attribute__((visibility("default"))) extern NSString *const kCISamplerWrapClamp API_AVAILABLE(macos(10.4));
/// The nearest pixel.
__attribute__((visibility("default"))) extern NSString *const kCISamplerFilterNearest API_AVAILABLE(macos(10.4));
/// A mix of the pixels around.
__attribute__((visibility("default"))) extern NSString *const kCISamplerFilterLinear API_AVAILABLE(macos(10.4));
/// The option for the color space to read in.
__attribute__((visibility("default"))) extern NSString *const kCISamplerColorSpace API_AVAILABLE(macos(10.4));
#endif

#ifdef __cplusplus
}
#endif
