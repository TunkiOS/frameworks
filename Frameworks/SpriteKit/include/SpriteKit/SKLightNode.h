#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that lights sprites whose lighting mask matches its category mask.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKLightNode : SKNode
/// Whether the light currently illuminates sprites.
@property (nonatomic, getter = isEnabled) BOOL enabled;
/// The color of the light itself.
@property (nonatomic) SKColor *lightColor;
/// The color of ambient light applied to all lit sprites, regardless of distance.
@property (nonatomic) SKColor *ambientColor;
/// The color used to draw shadows cast by sprites.
@property (nonatomic) SKColor *shadowColor;
/// How quickly the light's intensity decreases with distance.
@property (nonatomic) CGFloat falloff;
/// Category mask matched against sprites' lighting, shadow-casting and shadowed masks.
@property (nonatomic) uint32_t categoryBitMask;
@end
NS_ASSUME_NONNULL_END
