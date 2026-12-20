#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SKKeyframeSequence.h>
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKShader.h>
/// Order in which an emitter draws its particles when they overlap.
typedef NS_ENUM(NSUInteger, SKParticleRenderOrder) {
    /// Newest particles are drawn first, so the oldest appear on top.
    SKParticleRenderOrderOldestLast,
    /// Oldest particles are drawn first, so the newest appear on top.
    SKParticleRenderOrderOldestFirst,
    /// No particular draw order is required, which lets the renderer batch freely.
    SKParticleRenderOrderDontCare,
} NS_ENUM_AVAILABLE(10_11, 9_0);
NS_ASSUME_NONNULL_BEGIN
/// A node that spawns and animates a stream of particles from a texture, driven by the emission and per-particle properties below.
SK_EXPORT @interface SKEmitterNode : SKNode
/// Runs the particle simulation forward by the given number of seconds without waiting for real time.
- (void)advanceSimulationTime:(NSTimeInterval)sec;
/// Discards all live particles and restarts emission from the beginning.
- (void)resetSimulation;
/// The image drawn for each particle. When nil, particles are drawn as solid colored squares.
@property (nonatomic, retain, nullable) SKTexture *particleTexture;
/// How particle pixels are combined with what is already rendered beneath them.
@property (nonatomic) SKBlendMode particleBlendMode;
/// The starting color of each particle.
@property (nonatomic, retain) SKColor *particleColor;
/// Random variation applied to each particle's initial red component.
@property (nonatomic) CGFloat particleColorRedRange;
/// Random variation applied to each particle's initial green component.
@property (nonatomic) CGFloat particleColorGreenRange;
/// Random variation applied to each particle's initial blue component.
@property (nonatomic) CGFloat particleColorBlueRange;
/// Random variation applied to each particle's initial alpha component.
@property (nonatomic) CGFloat particleColorAlphaRange;
/// Rate, per second, at which a particle's red component changes over its life.
@property (nonatomic) CGFloat particleColorRedSpeed;
/// Rate, per second, at which a particle's green component changes over its life.
@property (nonatomic) CGFloat particleColorGreenSpeed;
/// Rate, per second, at which a particle's blue component changes over its life.
@property (nonatomic) CGFloat particleColorBlueSpeed;
/// Rate, per second, at which a particle's alpha component changes over its life.
@property (nonatomic) CGFloat particleColorAlphaSpeed;
/// Colors keyed over normalized particle lifetime; when set it replaces the color range and speed values.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleColorSequence;
/// How strongly the particle color is mixed into the texture, from 0 (texture only) to 1 (color only).
@property (nonatomic) CGFloat particleColorBlendFactor;
/// Random variation applied to each particle's initial color blend factor.
@property (nonatomic) CGFloat particleColorBlendFactorRange;
/// Rate, per second, at which a particle's color blend factor changes over its life.
@property (nonatomic) CGFloat particleColorBlendFactorSpeed;
/// Color blend factors keyed over normalized particle lifetime; overrides the range and speed values when set.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleColorBlendFactorSequence;
/// Origin, in the emitter's coordinate space, where new particles are placed.
@property (nonatomic) CGPoint particlePosition;
/// Size of the area around the emission position within which a particle may start.
@property (nonatomic) CGVector particlePositionRange;
/// Initial speed of a particle, in points per second.
@property (nonatomic) CGFloat particleSpeed;
/// Random variation applied to each particle's initial speed.
@property (nonatomic) CGFloat particleSpeedRange;
/// Direction, in radians, in which particles are launched.
@property (nonatomic) CGFloat emissionAngle;
/// Random variation, in radians, applied to the launch direction.
@property (nonatomic) CGFloat emissionAngleRange;
/// Horizontal acceleration applied to particles, in points per second squared.
@property (nonatomic) CGFloat xAcceleration;
/// Vertical acceleration applied to particles, in points per second squared.
@property (nonatomic) CGFloat yAcceleration;
/// Number of particles created per second.
@property (nonatomic) CGFloat particleBirthRate;
/// Total number of particles to create before emission stops. Zero means emit indefinitely.
@property (nonatomic) NSUInteger numParticlesToEmit;
/// Average time, in seconds, that a particle lives.
@property (nonatomic) CGFloat particleLifetime;
/// Random variation, in seconds, applied to each particle's lifetime.
@property (nonatomic) CGFloat particleLifetimeRange;
/// Initial rotation of each particle, in radians.
@property (nonatomic) CGFloat particleRotation;
/// Random variation, in radians, applied to each particle's initial rotation.
@property (nonatomic) CGFloat particleRotationRange;
/// Rate at which particles rotate, in radians per second.
@property (nonatomic) CGFloat particleRotationSpeed;
/// Size of each particle in points.
@property (nonatomic) CGSize particleSize;
/// Initial scale factor applied to each particle.
@property (nonatomic) CGFloat particleScale;
/// Random variation applied to each particle's initial scale.
@property (nonatomic) CGFloat particleScaleRange;
/// Rate, per second, at which a particle's scale changes over its life.
@property (nonatomic) CGFloat particleScaleSpeed;
/// Scale values keyed over normalized particle lifetime; overrides the scale range and speed when set.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleScaleSequence;
/// Initial opacity of each particle, from 0 to 1.
@property (nonatomic) CGFloat particleAlpha;
/// Random variation applied to each particle's initial opacity.
@property (nonatomic) CGFloat particleAlphaRange;
/// Rate, per second, at which a particle's opacity changes over its life.
@property (nonatomic) CGFloat particleAlphaSpeed;
/// Opacity values keyed over normalized particle lifetime; overrides the alpha range and speed when set.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleAlphaSequence;
/// An action that every particle runs for the duration of its life.
@property (nonatomic, copy, nullable) SKAction *particleAction;
/// Selects which physics fields affect the particles: a field applies when its category mask shares a bit with this one.
@property (nonatomic, assign) uint32_t fieldBitMask;
/// The node into whose coordinate space particles are emitted. When nil, particles move with the emitter.
@property (nonatomic, weak, nullable) SKNode *targetNode;
/// A custom fragment shader used to draw the particles.
@property (nonatomic, retain, nullable) SKShader *shader;
/// Values for the shader attributes, keyed by attribute name.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Returns the value currently stored for the named shader attribute, or nil if there is none.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Sets the value of the named shader attribute.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The z position of particles relative to the emitter.
@property (nonatomic) CGFloat particleZPosition;
/// Controls the order in which overlapping particles are drawn.
@property (nonatomic) SKParticleRenderOrder particleRenderOrder API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Random variation applied to each particle's z position. Deprecated.
@property (nonatomic) CGFloat particleZPositionRange NS_DEPRECATED(10_8, 10_10, 7_0, 8_0);
/// Rate at which a particle's z position changes. Deprecated.
@property (nonatomic) CGFloat particleZPositionSpeed NS_DEPRECATED(10_8, 10_10, 7_0, 8_0);
@end
NS_ASSUME_NONNULL_END
