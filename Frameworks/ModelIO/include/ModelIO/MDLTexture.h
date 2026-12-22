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

enum MDLTextureChannelEncoding : NSInteger {
    MDLTextureChannelEncodingUInt8 = 1,
    MDLTextureChannelEncodingUint8 = 1,
    MDLTextureChannelEncodingUInt16 = 2,
    MDLTextureChannelEncodingUint16 = 2,
    MDLTextureChannelEncodingUInt24 = 3,
    MDLTextureChannelEncodingUint24 = 3,
    MDLTextureChannelEncodingUInt32 = 4,
    MDLTextureChannelEncodingUint32 = 4,
    MDLTextureChannelEncodingFloat16 = 258,
    MDLTextureChannelEncodingFloat16SR = 770,
    MDLTextureChannelEncodingFloat32 = 260
};

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLTexture : NSObject <MDLNamed>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
+ (nonnull instancetype)irradianceTextureCubeWithTexture:(nonnull MDLTexture *)texture name:(nullable NSString *)name dimensions:(vector_int2)dimensions;
+ (nonnull instancetype)irradianceTextureCubeWithTexture:(nonnull MDLTexture *)texture name:(nullable NSString *)name dimensions:(vector_int2)dimensions roughness:(float)roughness;
- (nonnull instancetype)initWithData:(nullable NSData *)pixelData topLeftOrigin:(BOOL)topLeftOrigin name:(nullable NSString *)name dimensions:(vector_int2)dimensions rowStride:(NSInteger)rowStride channelCount:(NSUInteger)channelCount channelEncoding:(MDLTextureChannelEncoding)channelEncoding isCube:(BOOL)isCube __attribute__((objc_designated_initializer));
- (BOOL)writeToURL:(nonnull NSURL *)URL;
- (BOOL)writeToURL:(nonnull NSURL *)URL level:(NSUInteger)level API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
- (BOOL)writeToURL:(nonnull NSURL *)nsurl type:(nonnull CFStringRef)type;
- (BOOL)writeToURL:(nonnull NSURL *)nsurl type:(nonnull CFStringRef)type level:(NSUInteger)level API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
- (nullable CGImageRef)imageFromTexture;
- (nullable CGImageRef)imageFromTextureAtLevel:(NSUInteger)level API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
- (nullable NSData *)texelDataWithTopLeftOrigin;
- (nullable NSData *)texelDataWithBottomLeftOrigin;
- (nullable NSData *)texelDataWithTopLeftOriginAtMipLevel:(NSInteger)level create:(BOOL)create;
- (nullable NSData *)texelDataWithBottomLeftOriginAtMipLevel:(NSInteger)level create:(BOOL)create;
@property (readonly, nonatomic) vector_int2 dimensions;
@property (readonly, nonatomic) NSInteger rowStride;
@property (readonly, nonatomic) NSUInteger channelCount;
@property (readonly, nonatomic) NSUInteger mipLevelCount;
@property (readonly, nonatomic) MDLTextureChannelEncoding channelEncoding;
@property (nonatomic) BOOL isCube;
@property (nonatomic) BOOL hasAlphaValues;
@end

// The factory methods are apart from the class because Swift, which implements it, takes them for initializers.
@interface MDLTexture (MDLTextureFactories)
+ (nullable instancetype)textureNamed:(nonnull NSString *)name;
+ (nullable instancetype)textureNamed:(nonnull NSString *)name bundle:(nullable NSBundle *)bundleOrNil;
+ (nullable instancetype)textureNamed:(nonnull NSString *)name assetResolver:(nonnull id<MDLAssetResolver>)resolver API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0));
+ (nullable instancetype)textureCubeWithImagesNamed:(nonnull NSArray<NSString *> *)names;
+ (nullable instancetype)textureCubeWithImagesNamed:(nonnull NSArray<NSString *> *)names bundle:(nullable NSBundle *)bundleOrNil;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLURLTexture : MDLTexture
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL name:(nullable NSString *)name;
@property (copy, nonatomic) NSURL * _Nonnull URL;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLCheckerboardTexture : MDLTexture
- (nonnull instancetype)initWithDivisions:(float)divisions name:(nullable NSString *)name dimensions:(vector_int2)dimensions channelCount:(int)channelCount channelEncoding:(MDLTextureChannelEncoding)channelEncoding color1:(nonnull CGColorRef)color1 color2:(nonnull CGColorRef)color2;
@property (assign, nonatomic) float divisions;
@property (nonatomic, nullable) CGColorRef color1;
@property (nonatomic, nullable) CGColorRef color2;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLSkyCubeTexture : MDLTexture
- (nonnull instancetype)initWithName:(nullable NSString *)name channelEncoding:(MDLTextureChannelEncoding)channelEncoding textureDimensions:(vector_int2)textureDimensions turbidity:(float)turbidity sunElevation:(float)sunElevation upperAtmosphereScattering:(float)upperAtmosphereScattering groundAlbedo:(float)groundAlbedo;
- (nonnull instancetype)initWithName:(nullable NSString *)name channelEncoding:(MDLTextureChannelEncoding)channelEncoding textureDimensions:(vector_int2)textureDimensions turbidity:(float)turbidity sunElevation:(float)sunElevation sunAzimuth:(float)sunAzimuth upperAtmosphereScattering:(float)upperAtmosphereScattering groundAlbedo:(float)groundAlbedo API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
- (void)updateTexture;
@property (assign, nonatomic) float turbidity;
@property (assign, nonatomic) float sunElevation;
@property (assign, nonatomic) float sunAzimuth API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0));
@property (assign, nonatomic) float upperAtmosphereScattering;
@property (assign, nonatomic) float groundAlbedo;
@property (assign, nonatomic) float horizonElevation;
@property (nonatomic, nullable) CGColorRef groundColor;
@property (assign, nonatomic) float gamma;
@property (assign, nonatomic) float exposure;
@property (assign, nonatomic) float brightness;
@property (assign, nonatomic) float contrast;
@property (assign, nonatomic) float saturation;
@property (assign, nonatomic) vector_float2 highDynamicRangeCompression;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLColorSwatchTexture : MDLTexture
- (nonnull instancetype)initWithColorTemperatureGradientFrom:(float)colorTemperature1 toColorTemperature:(float)colorTemperature2 name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions;
- (nonnull instancetype)initWithColorGradientFrom:(nonnull CGColorRef)color1 toColor:(nonnull CGColorRef)color2 name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLNoiseTexture : MDLTexture
- (nonnull instancetype)initVectorNoiseWithSmoothness:(float)smoothness name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions channelEncoding:(MDLTextureChannelEncoding)channelEncoding;
- (nonnull instancetype)initScalarNoiseWithSmoothness:(float)smoothness name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions channelCount:(int)channelCount channelEncoding:(MDLTextureChannelEncoding)channelEncoding grayscale:(BOOL)grayscale;
- (nonnull instancetype)initCellularNoiseWithFrequency:(float)frequency name:(nullable NSString *)name textureDimensions:(vector_int2)textureDimensions channelEncoding:(MDLTextureChannelEncoding)channelEncoding API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLNormalMapTexture : MDLTexture
- (nonnull instancetype)initByGeneratingNormalMapWithTexture:(nonnull MDLTexture *)sourceTexture name:(nullable NSString *)name smoothness:(float)smoothness contrast:(float)contrast;
@end

#ifdef __cplusplus
}
#endif
