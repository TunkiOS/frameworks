#import <CoreImage/CoreImageDefines.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class CIFilterShape, CIImage;

/// How a kernel reads an image: the image, with a transform and the way pixels
/// beyond its edges and between its pixels are read. Kernels are not run
/// here, so a sampler only keeps what it was given.
@interface CISampler : NSObject <NSCopying>

/// Makes a sampler of an image with the default options.
+ (instancetype)samplerWithImage:(CIImage *)im;
/// Makes a sampler of an image with options given as `key, value, ..., nil`.
+ (instancetype)samplerWithImage:(CIImage *)im keysAndValues:key0, ... NS_REQUIRES_NIL_TERMINATION;
/// Makes a sampler of an image with options.
+ (instancetype)samplerWithImage:(CIImage *)im options:(nullable NSDictionary *)dict;
/// Makes a sampler of an image with the default options.
- (instancetype)initWithImage:(CIImage *)im;
/// Makes a sampler of an image with options given as `key, value, ..., nil`.
- (instancetype)initWithImage:(CIImage *)im keysAndValues:key0, ...;
/// Makes a sampler of an image with options.
- (instancetype)initWithImage:(CIImage *)im options:(nullable NSDictionary *)dict NS_DESIGNATED_INITIALIZER;

/// The area the sampler's image defines.
@property (readonly) CIFilterShape * definition;
/// The rectangle the sampler's image covers.
@property (readonly) CGRect extent;

@end

/// Sampler option: the transform applied to the image when it is sampled.
extern NSString * const kCISamplerAffineMatrix;
/// Sampler option: the color space the image is read in.
extern NSString * const kCISamplerColorSpace;
/// Filter mode: neighboring pixels are mixed.
extern NSString * const kCISamplerFilterLinear;
/// Sampler option: how pixels between samples are read.
extern NSString * const kCISamplerFilterMode;
/// Filter mode: the nearest pixel is used.
extern NSString * const kCISamplerFilterNearest;
/// Wrap mode: pixels beyond the extent are transparent black.
extern NSString * const kCISamplerWrapBlack;
/// Wrap mode: pixels beyond the extent repeat the nearest edge pixel.
extern NSString * const kCISamplerWrapClamp;
/// Sampler option: how pixels beyond the extent are read.
extern NSString * const kCISamplerWrapMode;

NS_ASSUME_NONNULL_END
