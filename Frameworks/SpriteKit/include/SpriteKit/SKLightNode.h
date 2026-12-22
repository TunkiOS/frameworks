#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// A point light in the scene. It lights, and casts shadows from, the sprites whose masks share a bit with its category mask.
/// See https://developer.apple.com/documentation/spritekit/sklightnode
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKLightNode : SKNode
/// Whether the light takes part in drawing. A disabled light lights nothing and casts no shadows.
@property (nonatomic, getter = isEnabled) BOOL enabled;
/// The color the light shines with; white by default.
@property (nonatomic) SKColor *lightColor;
/// A color added evenly to every sprite the light affects, however far away it is; opaque black (none) by default.
@property (nonatomic) SKColor *ambientColor;
/// The color laid over areas in a shadow cast from this light; half-transparent black by default.
@property (nonatomic) SKColor *shadowColor;
/// The exponent of the light's fall-off with distance: larger values make it fade faster. 1 by default.
@property (nonatomic) CGFloat falloff;
/// The bits that select which sprites this light affects, through their lighting, shadow-casting and shadowed masks; 1 by default.
@property (nonatomic) uint32_t categoryBitMask;
@end
NS_ASSUME_NONNULL_END
