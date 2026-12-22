#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SKShader.h>
#import <SpriteKit/SKWarpGeometry.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
@class  SKLightNode;
/// A node that draws a rectangle filled with a texture, a solid color, or a texture tinted by a color.
/// Ours keeps a `warpGeometry` assigned to a sprite without bending its drawing yet; warp actions do bend it.
/// See https://developer.apple.com/documentation/spritekit/skspritenode
SK_EXPORT @interface SKSpriteNode : SKNode <SKWarpable>
/// A sprite drawing the texture stretched to the size, in points.
+ (instancetype)spriteNodeWithTexture:(nullable SKTexture *)texture size:(CGSize)size;
/// Class form of `initWithTexture:`.
+ (instancetype)spriteNodeWithTexture:(nullable SKTexture *)texture;
/// A sprite drawing the texture at its own size, lit with the normal map.
+ (instancetype)spriteNodeWithTexture:(nullable SKTexture *)texture normalMap:(nullable SKTexture *)normalMap;
/// Class form of `initWithImageNamed:`.
+ (instancetype)spriteNodeWithImageNamed:(NSString *)name;
/// A sprite of the named image; with `generateNormalMap` YES it also gets a normal map made from the image, so lights shade it.
+ (instancetype)spriteNodeWithImageNamed:(NSString *)name normalMapped:(BOOL)generateNormalMap;
/// Class form of `initWithColor:size:`.
+ (instancetype)spriteNodeWithColor:(SKColor *)color size:(CGSize)size;
/// Makes a sprite with a texture (or none), a color and a size in points. The color tints the texture only once `colorBlendFactor` is raised.
- (instancetype)initWithTexture:(nullable SKTexture *)texture color:(SKColor *)color size:(CGSize)size NS_DESIGNATED_INITIALIZER;
/// Makes a sprite drawing the texture at the texture's own size, with a white color; nil gives an empty sprite.
- (instancetype)initWithTexture:(nullable SKTexture *)texture;
/// Makes a sprite of the image with this name in the app's resources, at the image's size.
- (instancetype)initWithImageNamed:(NSString *)name;
/// Makes an untextured sprite filled with the color, of the size in points.
- (instancetype)initWithColor:(SKColor *)color size:(CGSize)size;
/// Restores a sprite from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// The texture the sprite draws; nil fills the rectangle with `color`. Changing it does not change `size`.
@property (nonatomic, retain, nullable) SKTexture *texture;
/// A texture of surface directions that light nodes use to shade the sprite as if it had relief.
@property (nonatomic, retain, nullable) SKTexture *normalTexture API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The lights that shine on the sprite: those whose category mask shares a bit with this mask.
@property (nonatomic) uint32_t lightingBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The lights for which the sprite blocks light and casts a shadow.
@property (nonatomic) uint32_t shadowCastBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The lights whose shadows darken the sprite.
@property (nonatomic) uint32_t shadowedBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The middle part of the texture, in unit coordinates, that stretches when the sprite is scaled; the edges outside it keep their size, as in a nine-part image. (0, 0, 1, 1), the whole texture, by default.
@property (nonatomic) CGRect centerRect;
/// How far the texture's colors are mixed toward `color`, from 0 (texture alone) to 1 (fully tinted); values outside are clamped.
@property (nonatomic) CGFloat colorBlendFactor;
/// The color that tints the texture, or fills the sprite when it has no texture.
@property (nonatomic, retain) SKColor *color;
/// How the sprite's pixels are combined with what is already drawn behind it.
@property (nonatomic) SKBlendMode blendMode;
/// The point of the sprite placed at the node's position, as a fraction of its size; (0.5, 0.5), the center, by default. The sprite also turns and scales about it.
@property (nonatomic) CGPoint anchorPoint;
/// The size the sprite is drawn at, in points, before the node's scale.
@property (nonatomic) CGSize size;
/// Makes the sprite draw at the size, in points. Ours does it by setting `size`; the node's scale is left alone.
- (void)scaleToSize:(CGSize)size API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// A fragment shader that computes the sprite's pixels instead of the standard drawing.
@property (nonatomic, retain, nullable) SKShader *shader API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The values this sprite gives its shader's attributes, by attribute name.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The value this sprite gives the shader attribute of that name, or nil if none was set.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Sets the value this sprite gives the shader attribute of that name.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
@end
NS_ASSUME_NONNULL_END
