#pragma once
#import <SpriteKit/SKNode.h>
#import <SpriteKit/SKShader.h>
#import <SpriteKit/SKWarpGeometry.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
@class  SKLightNode;
/// The sprite node class.
SK_EXPORT @interface SKSpriteNode : SKNode <SKWarpable>
/// Class method: sprite node with texture size.
+ (instancetype)spriteNodeWithTexture:(nullable SKTexture *)texture size:(CGSize)size;
/// Class method: sprite node with texture.
+ (instancetype)spriteNodeWithTexture:(nullable SKTexture *)texture;
/// Class method: sprite node with texture normal map.
+ (instancetype)spriteNodeWithTexture:(nullable SKTexture *)texture normalMap:(nullable SKTexture *)normalMap;
/// Class method: sprite node with image named.
+ (instancetype)spriteNodeWithImageNamed:(NSString *)name;
/// Class method: sprite node with image named normal mapped.
+ (instancetype)spriteNodeWithImageNamed:(NSString *)name normalMapped:(BOOL)generateNormalMap;
/// Class method: sprite node with color size.
+ (instancetype)spriteNodeWithColor:(SKColor *)color size:(CGSize)size;
/// Instance method: init with texture color size.
- (instancetype)initWithTexture:(nullable SKTexture *)texture color:(SKColor *)color size:(CGSize)size NS_DESIGNATED_INITIALIZER;
/// Instance method: init with texture.
- (instancetype)initWithTexture:(nullable SKTexture *)texture;
/// Instance method: init with image named.
- (instancetype)initWithImageNamed:(NSString *)name;
/// Instance method: init with color size.
- (instancetype)initWithColor:(SKColor *)color size:(CGSize)size;
/// Instance method: init with coder.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// The texture.
@property (nonatomic, retain, nullable) SKTexture *texture;
/// The normal texture.
@property (nonatomic, retain, nullable) SKTexture *normalTexture API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The lighting bit mask.
@property (nonatomic) uint32_t lightingBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The shadow cast bit mask.
@property (nonatomic) uint32_t shadowCastBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The shadowed bit mask.
@property (nonatomic) uint32_t shadowedBitMask API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The center rect.
@property (nonatomic) CGRect centerRect;
/// The color blend factor.
@property (nonatomic) CGFloat colorBlendFactor;
/// The color.
@property (nonatomic, retain) SKColor *color;
/// The blend mode.
@property (nonatomic) SKBlendMode blendMode;
/// The anchor point.
@property (nonatomic) CGPoint anchorPoint;
/// The size.
@property (nonatomic) CGSize size;
/// Instance method: scale to size.
- (void)scaleToSize:(CGSize)size API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The shader.
@property (nonatomic, retain, nullable) SKShader *shader API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// The attribute values.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: value for attribute named.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: set value for attribute named for attribute.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
@end
NS_ASSUME_NONNULL_END
