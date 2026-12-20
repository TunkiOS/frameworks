#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
#if __has_include(<CoreImage/CIFilter.h>)
@class CIFilter;
#endif
/// How a texture is sampled when drawn at a size different from its own.
typedef NS_ENUM(NSInteger, SKTextureFilteringMode) {
    /// Uses the nearest pixel, giving sharp, blocky results.
    SKTextureFilteringNearest,
    /// Blends neighboring pixels, giving smoother results.
    SKTextureFilteringLinear,
} NS_ENUM_AVAILABLE(10_9, 7_0);
NS_ASSUME_NONNULL_BEGIN
/// An image that can be drawn by sprites and other nodes, or a region of one.
SK_EXPORT @interface SKTexture : NSObject <NSCopying, NSSecureCoding>
/// Creates a texture from an image file in the app bundle or an asset catalog.
+ (instancetype)textureWithImageNamed:(NSString *)name;
/// Creates a texture from a sub-rectangle of another texture, given in unit coordinates.
+ (instancetype)textureWithRect:(CGRect)rect inTexture:(SKTexture *)texture;
/// Creates a texture of random vectors encoded as colors, for use with velocity fields.
+ (instancetype)textureVectorNoiseWithSmoothness:(CGFloat)smoothness size:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates a texture of smooth noise, in grayscale or color.
+ (instancetype)textureNoiseWithSmoothness:(CGFloat)smoothness size:(CGSize)size grayscale:(BOOL)grayscale API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates a texture from a Core Graphics image.
+ (instancetype)textureWithCGImage:(CGImageRef)image;
#if TARGET_OS_IPHONE
/// Creates a texture from a platform image.
+ (instancetype)textureWithImage:(UIImage *)image;
#else
/// Creates a texture from a platform image.
+ (instancetype)textureWithImage:(NSImage *)image;
#endif
/// Creates a texture from raw RGBA pixel data of the given size.
+ (instancetype)textureWithData:(NSData *)pixelData size:(CGSize)size;
/// Creates a texture from raw RGBA pixel data, optionally flipping it vertically.
+ (instancetype)textureWithData:(NSData *)pixelData size:(CGSize)size flipped:(BOOL)flipped;
/// Creates a texture from raw RGBA pixel data with the given row length and alignment.
+ (instancetype)textureWithData:(NSData *)pixelData size:(CGSize)size rowLength:(unsigned int)rowLength alignment:(unsigned int)alignment;
#if __has_include(<CoreImage/CIFilter.h>)
/// Returns a new texture produced by running the image through a Core Image filter.
- (instancetype)textureByApplyingCIFilter:(CIFilter *)filter;
#endif
/// Returns a normal map texture derived from this texture's brightness.
- (instancetype)textureByGeneratingNormalMap API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Returns a normal map derived from this texture, with the given smoothness and contrast.
- (instancetype)textureByGeneratingNormalMapWithSmoothness:(CGFloat)smoothness contrast:(CGFloat)contrast API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The portion of the source image this texture covers, in unit coordinates.
- (CGRect)textureRect;
/// The size of the texture in points.
- (CGSize)size;
/// How the texture is sampled when scaled.
@property (nonatomic) SKTextureFilteringMode filteringMode;
/// Whether smaller prefiltered copies are generated to reduce artifacts when the texture is shrunk.
@property (nonatomic) BOOL usesMipmaps;
/// Returns a Core Graphics image of the texture's contents.
- (CGImageRef)CGImage CF_RETURNS_RETAINED API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Loads the given textures into memory in the background and calls the handler when done.
+ (void)preloadTextures:(NSArray<SKTexture*> *)textures withCompletionHandler:(void(^)(void))completionHandler;
/// Loads this texture into memory in the background and calls the handler when done.
- (void)preloadWithCompletionHandler:(void(^)(void))completionHandler;
@end
NS_ASSUME_NONNULL_END
