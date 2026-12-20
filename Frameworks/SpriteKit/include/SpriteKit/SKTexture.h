#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
#if __has_include(<CoreImage/CIFilter.h>)
@class CIFilter;
#endif
/// A set of related constants.
typedef NS_ENUM(NSInteger, SKTextureFilteringMode) {
    /// Texture filtering nearest.
    SKTextureFilteringNearest,
    /// Texture filtering linear.
    SKTextureFilteringLinear,
} NS_ENUM_AVAILABLE(10_9, 7_0);
NS_ASSUME_NONNULL_BEGIN
/// The texture class.
SK_EXPORT @interface SKTexture : NSObject <NSCopying, NSSecureCoding>
/// Class method: texture with image named.
+ (instancetype)textureWithImageNamed:(NSString *)name;
/// Class method: texture with rect in texture.
+ (instancetype)textureWithRect:(CGRect)rect inTexture:(SKTexture *)texture;
/// Class method: texture vector noise with smoothness size.
+ (instancetype)textureVectorNoiseWithSmoothness:(CGFloat)smoothness size:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: texture noise with smoothness size grayscale.
+ (instancetype)textureNoiseWithSmoothness:(CGFloat)smoothness size:(CGSize)size grayscale:(BOOL)grayscale API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Class method: texture with cg image.
+ (instancetype)textureWithCGImage:(CGImageRef)image;
#if TARGET_OS_IPHONE
/// Class method: texture with image.
+ (instancetype)textureWithImage:(UIImage *)image;
#else
/// Class method: texture with image.
+ (instancetype)textureWithImage:(NSImage *)image;
#endif
/// Class method: texture with data size.
+ (instancetype)textureWithData:(NSData *)pixelData size:(CGSize)size;
/// Class method: texture with data size flipped.
+ (instancetype)textureWithData:(NSData *)pixelData size:(CGSize)size flipped:(BOOL)flipped;
/// Class method: texture with data size row length alignment.
+ (instancetype)textureWithData:(NSData *)pixelData size:(CGSize)size rowLength:(unsigned int)rowLength alignment:(unsigned int)alignment;
#if __has_include(<CoreImage/CIFilter.h>)
/// Instance method: texture by applying ci filter.
- (instancetype)textureByApplyingCIFilter:(CIFilter *)filter;
#endif
/// Instance method: texture by generating normal map.
- (instancetype)textureByGeneratingNormalMap API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Instance method: texture by generating normal map with smoothness contrast.
- (instancetype)textureByGeneratingNormalMapWithSmoothness:(CGFloat)smoothness contrast:(CGFloat)contrast API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Instance method: texture rect.
- (CGRect)textureRect;
/// Instance method: size.
- (CGSize)size;
/// The filtering mode.
@property (nonatomic) SKTextureFilteringMode filteringMode;
/// Whether uses mipmaps.
@property (nonatomic) BOOL usesMipmaps;
/// Instance method: image.
- (CGImageRef)CGImage CF_RETURNS_RETAINED API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: preload textures with completion handler.
+ (void)preloadTextures:(NSArray<SKTexture*> *)textures withCompletionHandler:(void(^)(void))completionHandler;
/// Instance method: preload with completion handler.
- (void)preloadWithCompletionHandler:(void(^)(void))completionHandler;
@end
NS_ASSUME_NONNULL_END
