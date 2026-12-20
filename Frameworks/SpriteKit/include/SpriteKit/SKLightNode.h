#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// The light node class.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKLightNode : SKNode
/// Whether it is enabled.
@property (nonatomic, getter = isEnabled) BOOL enabled;
/// The light color.
@property (nonatomic) SKColor *lightColor;
/// The ambient color.
@property (nonatomic) SKColor *ambientColor;
/// The shadow color.
@property (nonatomic) SKColor *shadowColor;
/// The falloff.
@property (nonatomic) CGFloat falloff;
/// The category bit mask.
@property (nonatomic) uint32_t categoryBitMask;
@end
NS_ASSUME_NONNULL_END
