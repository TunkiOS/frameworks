#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKAction.h>
#import <SpriteKit/SKNode.h>
#import <Foundation/Foundation.h>
@class SKTexture, SKRegion;
NS_ASSUME_NONNULL_BEGIN
/// A node that exerts a force on physics bodies and particles within its region, such as gravity, drag, or noise.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKFieldNode : SKNode
/// The area in which the field has an effect. When nil, the field affects the whole scene.
@property (nonatomic, retain, nullable) SKRegion *region;
/// How strongly the field acts. Its meaning depends on the type of field.
@property (nonatomic) float strength;
/// The exponent controlling how quickly the field weakens with distance from the node.
@property (nonatomic) float falloff;
/// The distance within which the field acts at full strength.
@property (nonatomic) float minimumRadius;
/// Whether the field currently has any effect.
@property (nonatomic, getter = isEnabled) BOOL enabled;
/// Whether this field blocks other fields from acting on bodies it affects.
@property (nonatomic, getter = isExclusive) BOOL exclusive;
/// A mask of the categories this field belongs to; bodies with a matching field mask are affected.
@property (nonatomic) uint32_t categoryBitMask;
/// The direction in which the field acts, for fields that have one.
@property (nonatomic) vector_float3 direction;
/// How smooth the noise is, for noise and turbulence fields.
@property (nonatomic) float smoothness;
/// How fast the noise pattern changes over time, for noise and turbulence fields.
@property (nonatomic) float animationSpeed;
/// A texture whose color values give the field's velocity at each point.
@property (nonatomic, retain, nullable) SKTexture* texture;
/// Creates a field that slows bodies in proportion to their velocity.
+ (SKFieldNode *)dragField;
/// Creates a field that pushes bodies in circles around the node.
+ (SKFieldNode *)vortexField;
/// Creates a field that pulls bodies toward the node.
+ (SKFieldNode *)radialGravityField;
/// Creates a field that pulls bodies in a constant direction.
+ (SKFieldNode *)linearGravityFieldWithVector:(vector_float3)direction;
/// Creates a field that moves bodies toward a fixed velocity.
+ (SKFieldNode *)velocityFieldWithVector:(vector_float3)direction;
/// Creates a field that moves bodies toward velocities read from a texture.
+ (SKFieldNode *)velocityFieldWithTexture:(SKTexture *)velocityTexture;
/// Creates a field applying smoothly varying random forces that change over time.
+ (SKFieldNode *)noiseFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
/// Creates a noise field whose force scales with the velocity of the body.
+ (SKFieldNode *)turbulenceFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
/// Creates a field that pulls bodies toward the node in proportion to their distance from it.
+ (SKFieldNode *)springField;
/// Creates a field that acts on bodies in proportion to their charge, pulling or pushing them.
+ (SKFieldNode *)electricField;
/// Creates a field that bends the path of moving charged bodies.
+ (SKFieldNode *)magneticField;
/// Block type that computes the force on a body from its position, velocity, mass and charge over a time step.
typedef vector_float3 (^SKFieldForceEvaluator)(vector_float3 position, vector_float3 velocity, float mass, float charge, NSTimeInterval deltaTime);
/// Creates a field whose force is computed by the given block.
+ (SKFieldNode *)customFieldWithEvaluationBlock:(SKFieldForceEvaluator)block;
@end
NS_ASSUME_NONNULL_END
