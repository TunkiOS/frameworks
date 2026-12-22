#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SKKeyframeSequence.h>
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKShader.h>
/// The order an emitter draws its particles in, which decides which ones cover the others.
typedef NS_ENUM(NSUInteger, SKParticleRenderOrder) {
    /// The oldest particles are drawn last, on top of the newer ones.
    SKParticleRenderOrderOldestLast,
    /// The oldest particles are drawn first, so newer ones cover them.
    SKParticleRenderOrderOldestFirst,
    /// The order does not matter, so the renderer may draw particles in whatever order is fastest.
    SKParticleRenderOrderDontCare,
} NS_ENUM_AVAILABLE(10_11, 9_0);
NS_ASSUME_NONNULL_BEGIN
/// A node that keeps creating small sprites, called particles, and moves, fades, tints and scales each one over its short life, for effects such as fire, smoke or sparks.
/// Most particle properties come as a starting value, a random range around it, and a speed at which it changes each second; a keyframe sequence, where offered, replaces the speed with values over the particle's life.
/// See https://developer.apple.com/documentation/spritekit/skemitternode
SK_EXPORT @interface SKEmitterNode : SKNode
/// Moves the particles on by the number of seconds at once, as if that time had passed; useful to start an effect already under way.
- (void)advanceSimulationTime:(NSTimeInterval)sec;
/// Removes every particle and starts emitting again from the beginning, including the count of particles emitted.
- (void)resetSimulation;
/// The texture each particle shows; nil draws each particle as a plain square of its color.
@property (nonatomic, retain, nullable) SKTexture *particleTexture;
/// How each particle's pixels are combined with what is already drawn behind it.
@property (nonatomic) SKBlendMode particleBlendMode;
/// The color each particle starts with.
@property (nonatomic, retain) SKColor *particleColor;
/// How far a new particle's red may stray from the starting color, either way.
@property (nonatomic) CGFloat particleColorRedRange;
/// How far a new particle's green may stray from the starting color, either way.
@property (nonatomic) CGFloat particleColorGreenRange;
/// How far a new particle's blue may stray from the starting color, either way.
@property (nonatomic) CGFloat particleColorBlueRange;
/// How far a new particle's color alpha may stray from the starting color, either way.
@property (nonatomic) CGFloat particleColorAlphaRange;
/// How much a particle's red changes each second.
@property (nonatomic) CGFloat particleColorRedSpeed;
/// How much a particle's green changes each second.
@property (nonatomic) CGFloat particleColorGreenSpeed;
/// How much a particle's blue changes each second.
@property (nonatomic) CGFloat particleColorBlueSpeed;
/// How much a particle's color alpha changes each second.
@property (nonatomic) CGFloat particleColorAlphaSpeed;
/// Colors over a particle's life, with times from 0 (birth) to 1 (death). While it is set, the starting color, its ranges and speeds are not used.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleColorSequence;
/// How far a particle's texture is tinted toward its color when it starts, from 0 (not at all) to 1 (fully).
@property (nonatomic) CGFloat particleColorBlendFactor;
/// How far a new particle's blend factor may stray from the starting value, either way.
@property (nonatomic) CGFloat particleColorBlendFactorRange;
/// How much a particle's blend factor changes each second.
@property (nonatomic) CGFloat particleColorBlendFactorSpeed;
/// Blend factors over a particle's life, from 0 (birth) to 1 (death); while set, the starting value, range and speed are not used.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleColorBlendFactorSequence;
/// Where new particles appear, in the emitter's coordinates.
@property (nonatomic) CGPoint particlePosition;
/// The width and height of the box around `particlePosition` in which new particles are scattered at random.
@property (nonatomic) CGVector particlePositionRange;
/// How fast a new particle moves, in points per second.
@property (nonatomic) CGFloat particleSpeed;
/// How far a new particle's speed may stray from `particleSpeed`, either way.
@property (nonatomic) CGFloat particleSpeedRange;
/// The direction new particles move in, in radians; 0 points along the positive x axis.
@property (nonatomic) CGFloat emissionAngle;
/// How far, in radians, a new particle's direction may stray from `emissionAngle`, either way.
@property (nonatomic) CGFloat emissionAngleRange;
/// A steady acceleration of every particle along x, in points per second squared.
@property (nonatomic) CGFloat xAcceleration;
/// A steady acceleration of every particle along y, in points per second squared; a negative value works like gravity.
@property (nonatomic) CGFloat yAcceleration;
/// How many particles are created each second; 0 stops emission.
@property (nonatomic) CGFloat particleBirthRate;
/// How many particles to create before emission stops; 0 keeps emitting for ever.
@property (nonatomic) NSUInteger numParticlesToEmit;
/// How long a particle lives, in seconds.
@property (nonatomic) CGFloat particleLifetime;
/// How far a particle's life may stray from `particleLifetime`, either way, in seconds.
@property (nonatomic) CGFloat particleLifetimeRange;
/// The turn a new particle starts with, in radians.
@property (nonatomic) CGFloat particleRotation;
/// How far a new particle's turn may stray from `particleRotation`, either way.
@property (nonatomic) CGFloat particleRotationRange;
/// How fast particles turn, in radians per second.
@property (nonatomic) CGFloat particleRotationSpeed;
/// The size each particle is drawn at, in points, before its scale; zero uses the texture's size.
@property (nonatomic) CGSize particleSize;
/// The scale a new particle starts with.
@property (nonatomic) CGFloat particleScale;
/// How far a new particle's scale may stray from `particleScale`, either way.
@property (nonatomic) CGFloat particleScaleRange;
/// How much a particle's scale changes each second.
@property (nonatomic) CGFloat particleScaleSpeed;
/// Scales over a particle's life, from 0 (birth) to 1 (death); while set, the starting scale, range and speed are not used.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleScaleSequence;
/// How opaque a new particle is, from 0 (invisible) to 1.
@property (nonatomic) CGFloat particleAlpha;
/// How far a new particle's opacity may stray from `particleAlpha`, either way.
@property (nonatomic) CGFloat particleAlphaRange;
/// How much a particle's opacity changes each second; negative values fade particles out.
@property (nonatomic) CGFloat particleAlphaSpeed;
/// Opacities over a particle's life, from 0 (birth) to 1 (death); while set, the starting opacity, range and speed are not used.
@property (nonatomic, retain, nullable) SKKeyframeSequence *particleAlphaSequence;
/// An action each new particle runs, as if it were a node of its own.
@property (nonatomic, copy, nullable) SKAction *particleAction;
/// The physics fields that push the particles: those whose category mask shares a bit with this mask.
@property (nonatomic, assign) uint32_t fieldBitMask;
/// A node whose coordinates particles live in once emitted, so they stay behind when the emitter moves, like a trail. Nil keeps them in the emitter's coordinates, moving with it.
@property (nonatomic, weak, nullable) SKNode *targetNode;
/// A fragment shader that computes the particles' pixels.
@property (nonatomic, retain, nullable) SKShader *shader;
/// The values the emitter gives its shader's attributes, by attribute name.
@property (nonatomic, nonnull, copy) NSDictionary<NSString *, SKAttributeValue *> *attributeValues API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The value the emitter gives the shader attribute of that name, or nil if none was set.
- (nullable SKAttributeValue*)valueForAttributeNamed:(nonnull NSString *)key API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Sets the value the emitter gives the shader attribute of that name.
- (void)setValue:(SKAttributeValue*)value forAttributeNamed:(nonnull NSString *)key NS_SWIFT_NAME(setValue(_:forAttribute:)) API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The z position particles are drawn at, relative to the emitter.
@property (nonatomic) CGFloat particleZPosition;
/// The order particles are drawn in.
@property (nonatomic) SKParticleRenderOrder particleRenderOrder API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// How far a new particle's z position may stray from `particleZPosition`. Deprecated in the SDK.
@property (nonatomic) CGFloat particleZPositionRange NS_DEPRECATED(10_8, 10_10, 7_0, 8_0);
/// How much a particle's z position changes each second. Deprecated in the SDK.
@property (nonatomic) CGFloat particleZPositionSpeed NS_DEPRECATED(10_8, 10_10, 7_0, 8_0);
@end
NS_ASSUME_NONNULL_END
