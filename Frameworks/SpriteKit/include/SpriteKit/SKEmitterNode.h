#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SKKeyframeSequence.h>
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKShader.h>
/// A set of related constants.
typedef NS_ENUM(NSUInteger, SKParticleRenderOrder) {
    /// Particle render order oldest last.
    SKParticleRenderOrderOldestLast,
    /// Particle render order oldest first.
    SKParticleRenderOrderOldestFirst,
    /// Particle render order dont care.
    SKParticleRenderOrderDontCare,
} NS_ENUM_AVAILABLE(10_11, 9_0);
NS_ASSUME_NONNULL_BEGIN
/// The emitter node class.
SK_EXPORT @interface SKEmitterNode : SKNode
/// Instance method: advance simulation time.
- (void)advanceSimulationTime:(NSTimeInterval)sec;
/// Instance method: reset simulation.
- (void)resetSimulation;
/// The particle texture.
@property (nonatomic, retain, nullable) SKTexture *particleTexture;
/// The particle blend mode.
@property (nonatomic) SKBlendMode particleBlendMode;
/// The particle color.
@property (nonatomic, retain) SKColor *particleColor;
/// The particle color red range.
@property (nonatomic) CGFloat particleColorRedRange;
/// The particle color green range.
@property (nonatomic) CGFloat particleColorGreenRange;
/// The particle color blue range.
@property (nonatomic) CGFloat particleColorBlueRange;
/// The particle color alpha range.
@property (nonatomic) CGFloat particleColorAlphaRange;
/// The particle color red speed.
@property (nonatomic) CGFloat particleColorRedSpeed;
/// The particle color green speed.
@property (nonatomic) CGFloat particleColorGreenSpeed;
/// The particle color blue speed.
@property (nonatomic) CGFloat particleColorBlueSpeed;
/// The particle color alpha speed.
@property (nonatomic) CGFloat particleColorAlphaSpeed;
/// The particle color sequence.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleColorSequence;
/// The particle color blend factor.
@property (nonatomic) CGFloat particleColorBlendFactor;
/// The particle color blend factor range.
@property (nonatomic) CGFloat particleColorBlendFactorRange;
/// The particle color blend factor speed.
@property (nonatomic) CGFloat particleColorBlendFactorSpeed;
/// The particle color blend factor sequence.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleColorBlendFactorSequence;
/// The particle position.
@property (nonatomic) CGPoint particlePosition;
/// The particle position range.
@property (nonatomic) CGVector particlePositionRange;
/// The particle speed.
@property (nonatomic) CGFloat particleSpeed;
/// The particle speed range.
@property (nonatomic) CGFloat particleSpeedRange;
/// The emission angle.
@property (nonatomic) CGFloat emissionAngle;
/// The emission angle range.
@property (nonatomic) CGFloat emissionAngleRange;
/// The x acceleration.
@property (nonatomic) CGFloat xAcceleration;
/// The y acceleration.
@property (nonatomic) CGFloat yAcceleration;
/// The particle birth rate.
@property (nonatomic) CGFloat particleBirthRate;
/// The num particles to emit.
@property (nonatomic) NSUInteger numParticlesToEmit;
/// The particle lifetime.
@property (nonatomic) CGFloat particleLifetime;
/// The particle lifetime range.
@property (nonatomic) CGFloat particleLifetimeRange;
/// The particle rotation.
@property (nonatomic) CGFloat particleRotation;
/// The particle rotation range.
@property (nonatomic) CGFloat particleRotationRange;
/// The particle rotation speed.
@property (nonatomic) CGFloat particleRotationSpeed;
/// The particle size.
@property (nonatomic) CGSize particleSize;
/// The particle scale.
@property (nonatomic) CGFloat particleScale;
/// The particle scale range.
@property (nonatomic) CGFloat particleScaleRange;
/// The particle scale speed.
@property (nonatomic) CGFloat particleScaleSpeed;
/// The particle scale sequence.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleScaleSequence;
/// The particle alpha.
@property (nonatomic) CGFloat particleAlpha;
/// The particle alpha range.
@property (nonatomic) CGFloat particleAlphaRange;
/// The particle alpha speed.
@property (nonatomic) CGFloat particleAlphaSpeed;
/// The particle alpha sequence.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleAlphaSequence;
/// The particle action.
@property (nonatomic, copy, nullable) SKAction *particleAction;
/// The field bit mask.
@property (nonatomic, assign) uint32_t fieldBitMask;
/// The target node.
@property (nonatomic, weak, nullable) SKNode *targetNode;
/// The shader.
@property (nonatomic, retain, nullable) SKShader *shader;
/// The attribute values.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: value for attribute named.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: set value for attribute named for attribute.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The particle z position.
@property (nonatomic) CGFloat particleZPosition;
/// The particle render order.
@property (nonatomic) SKParticleRenderOrder particleRenderOrder API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// The particle z position range.
@property (nonatomic) CGFloat particleZPositionRange NS_DEPRECATED(10_8, 10_10, 7_0, 8_0);
/// The particle z position speed.
@property (nonatomic) CGFloat particleZPositionSpeed NS_DEPRECATED(10_8, 10_10, 7_0, 8_0);
@end
NS_ASSUME_NONNULL_END
