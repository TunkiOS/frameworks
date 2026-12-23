#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ModelIO/ModelIOExports.h>
#import <ModelIO/MDLTypes.h>
#import <ModelIO/MDLObject.h>
#import <ModelIO/MDLAssetResolver.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreGraphics/CGImage.h>
#import <simd/simd.h>

@class NSURL;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MDLTextureChannelEncoding : NSInteger;
typedef enum MDLTextureChannelEncoding MDLTextureChannelEncoding;

/// What a part of a pixel is.
enum MDLTextureChannelEncoding : NSInteger {
    /// 8 bits without a sign.
    MDLTextureChannelEncodingUInt8 = 1,
    /// 8 bits without a sign.
    MDLTextureChannelEncodingUint8 = 1,
    /// 16 bits without a sign.
    MDLTextureChannelEncodingUInt16 = 2,
    /// 16 bits without a sign.
    MDLTextureChannelEncodingUint16 = 2,
    /// 24 bits without a sign.
    MDLTextureChannelEncodingUInt24 = 3,
    /// 24 bits without a sign.
    MDLTextureChannelEncodingUint24 = 3,
    /// 32 bits without a sign.
    MDLTextureChannelEncodingUInt32 = 4,
    /// 32 bits without a sign.
    MDLTextureChannelEncodingUint32 = 4,
    /// A floating-point number of 16 bits.
    MDLTextureChannelEncodingFloat16 = 258,
    /// A floating-point number of 16 bits that other hardware can read.
    MDLTextureChannelEncodingFloat16SR = 770,
    /// A floating-point number of 32 bits.
    MDLTextureChannelEncodingFloat32 = 260
};

/// An image, or the six sides of a cube.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLTexture : NSObject <MDLNamed>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Works out what something white looks like from each side, in the light of a cube.
+ (nonnull instancetype)irradianceTextureCubeWithTexture:(nonnull MDLTexture *)texture name:(nullable NSString *)name dimensions:(vector_int2)dimensions;
/// Works out what something more or less rough looks like from each side, in the light of a cube.
+ (nonnull instancetype)irradianceTextureCubeWithTexture:(nonnull MDLTexture *)texture name:(nullable NSString *)name dimensions:(vector_int2)dimensions roughness:(float)roughness;
/// Makes one of pixels.
- (nonnull instancetype)initWithData:(nullable NSData *)pixelData topLeftOrigin:(BOOL)topLeftOrigin name:(nullable NSString *)name dimensions:(vector_int2)dimensions rowStride:(NSInteger)rowStride channelCount:(NSUInteger)channelCount channelEncoding:(MDLTextureChannelEncoding)channelEncoding isCube:(BOOL)isCube __attribute__((objc_designated_initializer));
/// Writes it to a file, and returns whether that worked.
- (BOOL)writeToURL:(nonnull NSURL *)URL;
/// Writes one of its sizes to a file.
- (BOOL)writeToURL:(nonnull NSURL *)URL level:(NSUInteger)level API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Writes it to a file of a type.
- (BOOL)writeToURL:(nonnull NSURL *)nsurl type:(nonnull CFStringRef)type;
/// Writes one of its sizes to a file of a type.
- (BOOL)writeToURL:(nonnull NSURL *)nsurl type:(nonnull CFStringRef)type level:(NSUInteger)level API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// The image.
- (nullable CGImageRef)imageFromTexture;
/// The image in one of its sizes.
- (nullable CGImageRef)imageFromTextureAtLevel:(NSUInteger)level API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// The pixels, from the top row on.
- (nullable NSData *)texelDataWithTopLeftOrigin;
/// The pixels, from the bottom row on.
- (nullable NSData *)texelDataWithBottomLeftOrigin;
/// The pixels of one of its sizes, from the top row on. It can be made if it isn't there.
- (nullable NSData *)texelDataWithTopLeftOriginAtMipLevel:(NSInteger)level create:(BOOL)create;
/// The pixels of one of its sizes, from the bottom row on. It can be made if it isn't there.
- (nullable NSData *)texelDataWithBottomLeftOriginAtMipLevel:(NSInteger)level create:(BOOL)create;
/// How large it is, in pixels.
@property (readonly, nonatomic) vector_int2 dimensions;
/// How many bytes it is from one row to the next.
@property (readonly, nonatomic) NSInteger rowStride;
/// How many parts a pixel has.
@property (readonly, nonatomic) NSUInteger channelCount;
/// How many sizes there are.
@property (readonly, nonatomic) NSUInteger mipLevelCount;
/// What each part of a pixel is.
@property (readonly, nonatomic) MDLTextureChannelEncoding channelEncoding;
/// Whether it is the six sides of a cube.
@property (nonatomic) BOOL isCube;
/// Whether some of it can be seen through.
@property (nonatomic) BOOL hasAlphaValues;
@end

// The factory methods are apart from the class because Swift, which implements it, takes them for initializers.
/// Images of the program.
@interface MDLTexture (MDLTextureFactories)
/// Reads the image with a name.
+ (nullable instancetype)textureNamed:(nonnull NSString *)name;
/// Reads the image with a name from a bundle.
+ (nullable instancetype)textureNamed:(nonnull NSString *)name bundle:(nullable NSBundle *)bundleOrNil;
/// Reads the image with a name that a resolver finds.
+ (nullable instancetype)textureNamed:(nonnull NSString *)name assetResolver:(nonnull id<MDLAssetResolver>)resolver API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0));
/// Makes a cube of six images, or of one with all sides.
+ (nullable instancetype)textureCubeWithImagesNamed:(nonnull NSArray<NSString *> *)names;
/// Makes a cube of images in a bundle.
+ (nullable instancetype)textureCubeWithImagesNamed:(nonnull NSArray<NSString *> *)names bundle:(nullable NSBundle *)bundleOrNil;
@end

/// An image that is read when it is needed.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLURLTexture : MDLTexture
/// Makes one of a file.
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL name:(nullable NSString *)name;
/// The file.
@property (copy, nonatomic) NSURL * _Nonnull URL;
@end

/// Squares of two colors.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLCheckerboardTexture : MDLTexture
/// Makes one.
- (nonnull instancetype)initWithDivisions:(float)divisions name:(nullable NSString *)name dimensions:(vector_int2)dimensions channelCount:(int)channelCount channelEncoding:(MDLTextureChannelEncoding)channelEncoding color1:(nonnull CGColorRef)color1 color2:(nonnull CGColorRef)color2;
/// How many squares there are in a row.
@property (assign, nonatomic) float divisions;
/// The first color.
@property (nonatomic, nullable) CGColorRef color1;
/// The second color.
@property (nonatomic, nullable) CGColorRef color2;
@end

/// The sky, as a cube.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLSkyCubeTexture : MDLTexture
/// Makes one.
- (nonnull instancetype)initWithName:(nullable NSString *)name channelEncoding:(MDLTextureChannelEncoding)channelEncoding textureDimensions:(vector_int2)textureDimensions turbidity:(float)turbidity sunElevation:(float)sunElevation upperAtmosphereScattering:(float)upperAtmosphereScattering groundAlbedo:(float)groundAlbedo;
/// Makes one with the sun on a side.
- (nonnull instancetype)initWithName:(nullable NSString *)name channelEncoding:(MDLTextureChannelEncoding)channelEncoding textureDimensions:(vector_int2)textureDimensions turbidity:(float)turbidity sunElevation:(float)sunElevation sunAzimuth:(float)sunAzimuth upperAtmosphereScattering:(float)upperAtmosphereScattering groundAlbedo:(float)groundAlbedo API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Makes the pixels again after something was changed.
- (void)updateTexture;
/// How much haze there is, from 0 to 1.
@property (assign, nonatomic) float turbidity;
/// How high the sun is, from 0 to 1. At 0.5 it is at the horizon.
@property (assign, nonatomic) float sunElevation;
/// On which side the sun is, in radians.
@property (assign, nonatomic) float sunAzimuth API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
/// How blue the sky is, from 0 to 1.
@property (assign, nonatomic) float upperAtmosphereScattering;
/// How much light the ground throws back, from 0 to 10.
@property (assign, nonatomic) float groundAlbedo;
/// How high the horizon is, in radians.
@property (assign, nonatomic) float horizonElevation;
/// The color of the ground.
@property (nonatomic, nullable) CGColorRef groundColor;
/// How the brightness is bent.
@property (assign, nonatomic) float gamma;
/// How bright it is made, in stops.
@property (assign, nonatomic) float exposure;
/// How much brightness is added.
@property (assign, nonatomic) float brightness;
/// How far dark and bright are apart.
@property (assign, nonatomic) float contrast;
/// How strong the colors are.
@property (assign, nonatomic) float saturation;
/// Where very bright parts are pressed together.
@property (assign, nonatomic) vector_float2 highDynamicRangeCompression;
@end

/// One color that becomes another.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLColorSwatchTexture : MDLTexture
/// Goes from the color of something as hot as this to another, in kelvins.
- (nonnull instancetype)initWithColorTemperatureGradientFrom:(float)colorTemperature1 toColorTemperature:(float)colorTemperature2 name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions;
/// Goes from a color to another.
- (nonnull instancetype)initWithColorGradientFrom:(nonnull CGColorRef)color1 toColor:(nonnull CGColorRef)color2 name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions;
@end

/// Pixels at random.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLNoiseTexture : MDLTexture
/// Each pixel is a direction.
- (nonnull instancetype)initVectorNoiseWithSmoothness:(float)smoothness name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions channelEncoding:(MDLTextureChannelEncoding)channelEncoding;
/// Each pixel is a brightness or a color.
- (nonnull instancetype)initScalarNoiseWithSmoothness:(float)smoothness name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions channelCount:(int)channelCount channelEncoding:(MDLTextureChannelEncoding)channelEncoding grayscale:(BOOL)grayscale;
/// Looks like cells.
- (nonnull instancetype)initCellularNoiseWithFrequency:(float)frequency name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions channelEncoding:(MDLTextureChannelEncoding)channelEncoding API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
@end

/// Which way a surface faces, from how high it is.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLNormalMapTexture : MDLTexture
/// Works it out from an image of heights.
- (nonnull instancetype)initByGeneratingNormalMapWithTexture:(nonnull MDLTexture *)sourceTexture name:(nullable NSString *)name smoothness:(float)smoothness contrast:(float)contrast;
@end

#ifdef __cplusplus
}
#endif
