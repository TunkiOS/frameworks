#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SpriteKitBase.h>
#if __has_include(<CoreImage/CIFilter.h>)
@class CIFilter;
#endif
/// How a texture's pixels are read when it is drawn larger or smaller than its own size.
typedef NS_ENUM(NSInteger, SKTextureFilteringMode) {
    /// Each drawn pixel takes the color of the single texel under it, which keeps hard, blocky edges.
    SKTextureFilteringNearest,
    /// Each drawn pixel blends the four texels around it, which smooths the picture. The default.
    SKTextureFilteringLinear,
} NS_ENUM_AVAILABLE(10_9, 7_0);
NS_ASSUME_NONNULL_BEGIN
/// Image data that sprites, shapes, tiles and particles draw, or a rectangle cut from such data.
/// Textures are immutable; ours keep their pixels in memory from the moment they are made.
/// See https://developer.apple.com/documentation/spritekit/sktexture
SK_EXPORT @interface SKTexture : NSObject <NSCopying, NSSecureCoding>
/// A texture of the image with this name in the app's resources or asset catalog.
+ (instancetype)textureWithImageNamed:(NSString *)name;
/// A texture showing part of another, given as a rectangle in unit coordinates of that texture (0 to 1, origin at the bottom left). It shares the other texture's pixels.
+ (instancetype)textureWithRect:(CGRect)rect inTexture:(SKTexture *)texture;
/// A texture of random directions stored as colors, of the size in pixels; smoother as the value nears 1. Suited to velocity fields and normal maps.
+ (instancetype)textureVectorNoiseWithSmoothness:(CGFloat)smoothness size:(CGSize)size API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A texture of random noise of the size in pixels, in gray or in color; smoother as the value nears 1.
+ (instancetype)textureNoiseWithSmoothness:(CGFloat)smoothness size:(CGSize)size grayscale:(BOOL)grayscale API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A texture holding a copy of a Core Graphics image's pixels.
+ (instancetype)textureWithCGImage:(CGImageRef)image;
#if TARGET_OS_IPHONE
/// A texture holding a copy of a UIImage's pixels.
+ (instancetype)textureWithImage:(UIImage *)image;
#else
/// A texture holding a copy of an NSImage's pixels.
+ (instancetype)textureWithImage:(NSImage *)image;
#endif
/// A texture from tightly packed RGBA bytes, four per pixel, bottom row first; the size is in pixels.
+ (instancetype)textureWithData:(NSData *)pixelData size:(CGSize)size;
/// A texture from tightly packed RGBA bytes; with `flipped` YES the rows run from the top instead of the bottom.
+ (instancetype)textureWithData:(NSData *)pixelData size:(CGSize)size flipped:(BOOL)flipped;
/// A texture from RGBA bytes whose rows are `rowLength` pixels long, for data padded past the image's width. Ours ignores the alignment.
+ (instancetype)textureWithData:(NSData *)pixelData size:(CGSize)size rowLength:(unsigned int)rowLength alignment:(unsigned int)alignment;
#if __has_include(<CoreImage/CIFilter.h>)
/// A new texture of this texture's pixels after a Core Image filter has run on them; this texture again if the filter makes no image.
- (instancetype)textureByApplyingCIFilter:(CIFilter *)filter;
#endif
/// A new texture that treats this one's brightness as height and stores the surface's slope as colors, for lighting.
- (instancetype)textureByGeneratingNormalMap API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Like `textureByGeneratingNormalMap`, with control over the result: the smoothness (0 to 1) sets how wide an area each slope is measured over, and the contrast scales the slopes.
- (instancetype)textureByGeneratingNormalMapWithSmoothness:(CGFloat)smoothness contrast:(CGFloat)contrast API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The part of the underlying image this texture shows, in unit coordinates; the whole image is (0, 0, 1, 1).
- (CGRect)textureRect;
/// The texture's size in points, taking any region into account.
- (CGSize)size;
/// How the texture's pixels are read when it is drawn at another size; linear by default. Every texture cut from the same image shares the setting.
@property (nonatomic) SKTextureFilteringMode filteringMode;
/// Whether scaled-down copies are made to draw the texture small without shimmering. Stored only: ours draws without them.
@property (nonatomic) BOOL usesMipmaps;
/// A new Core Graphics image of the pixels the texture shows; the caller releases it.
- (CGImageRef)CGImage CF_RETURNS_RETAINED API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Calls the handler once the textures are ready to draw. Ours hold their pixels already, so the handler runs before this method returns.
+ (void)preloadTextures:(NSArray<SKTexture*> *)textures withCompletionHandler:(void(^)(void))completionHandler;
/// Calls the handler once this texture is ready to draw; it runs before this method returns.
- (void)preloadWithCompletionHandler:(void(^)(void))completionHandler;
@end
NS_ASSUME_NONNULL_END
