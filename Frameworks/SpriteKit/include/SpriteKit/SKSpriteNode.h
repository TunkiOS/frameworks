#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SKShader.h>
#import <SpriteKit/SKWarpGeometry.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
@class  SKLightNode;
/// A node that draws a textured or solid-colored rectangle.
SK_EXPORT @interface SKSpriteNode : SKNode <SKWarpable>
/// Creates a sprite showing the texture at the given size.
+ (instancetype)spriteNodeWithTexture:(nullable SKTexture *)texture size:(CGSize)size;
/// Creates a sprite showing the texture at the texture's natural size.
+ (instancetype)spriteNodeWithTexture:(nullable SKTexture *)texture;
/// Creates a sprite with a texture and a normal map used for lighting.
+ (instancetype)spriteNodeWithTexture:(nullable SKTexture *)texture normalMap:(nullable SKTexture *)normalMap;
/// Creates a sprite from an image in the app bundle.
+ (instancetype)spriteNodeWithImageNamed:(NSString *)name;
/// Creates a sprite from a named image, optionally generating a normal map from it.
+ (instancetype)spriteNodeWithImageNamed:(NSString *)name normalMapped:(BOOL)generateNormalMap;
/// Creates a solid-colored sprite of the given size.
+ (instancetype)spriteNodeWithColor:(SKColor *)color size:(CGSize)size;
/// Designated initializer: sets the texture, tint color and size.
- (instancetype)initWithTexture:(nullable SKTexture *)texture color:(SKColor *)color size:(CGSize)size NS_DESIGNATED_INITIALIZER;
/// Creates a sprite showing the texture at its natural size.
- (instancetype)initWithTexture:(nullable SKTexture *)texture;
/// Creates a sprite from an image in the app bundle.
- (instancetype)initWithImageNamed:(NSString *)name;
/// Creates a solid-colored sprite of the given size.
- (instancetype)initWithColor:(SKColor *)color size:(CGSize)size;
/// Creates a sprite from an archive; returns nil if decoding fails.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// The image drawn by the sprite, or nil for a plain colored rectangle.
@property (nonatomic, retain, nullable) SKTexture *texture;
/// A normal map used when light nodes illuminate the sprite.
@property (nonatomic, retain, nullable) SKTexture *normalTexture API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Selects which light nodes illuminate this sprite, by matching category masks.
@property (nonatomic) uint32_t lightingBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Selects which light nodes cause this sprite to cast shadows.
@property (nonatomic) uint32_t shadowCastBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Selects which light nodes' shadows fall on this sprite.
@property (nonatomic) uint32_t shadowedBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The unit-coordinate region of the texture that is stretched, as in nine-part scaling; the rest keeps its size.
@property (nonatomic) CGRect centerRect;
/// How strongly the sprite's color tints its texture, from 0.0 (not at all) to 1.0 (fully).
@property (nonatomic) CGFloat colorBlendFactor;
/// The tint color, or the fill color when there is no texture.
@property (nonatomic, retain) SKColor *color;
/// How the sprite is blended with what is behind it.
@property (nonatomic) SKBlendMode blendMode;
/// The point of the sprite, in unit coordinates, that sits at the node's position; (0.5, 0.5) is the center.
@property (nonatomic) CGPoint anchorPoint;
/// The sprite's dimensions in points.
@property (nonatomic) CGSize size;
/// Scales the sprite so that its size matches the given size.
- (void)scaleToSize:(CGSize)size API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// A custom fragment shader used to draw the sprite.
@property (nonatomic, retain, nullable) SKShader *shader API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Values for the custom shader attributes of the sprite, keyed by attribute name.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Returns the value stored for the named shader attribute, or nil.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Stores a value for the named shader attribute.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
@end
NS_ASSUME_NONNULL_END
