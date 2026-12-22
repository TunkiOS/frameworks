#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKAction.h>
#import <SpriteKit/SKNode.h>
#import <Foundation/Foundation.h>
@class SKTexture, SKRegion;
NS_ASSUME_NONNULL_BEGIN
/// A node that pushes on physics bodies near it, such as a point of gravity, a whirlpool, drag or random turbulence. Which kind it is depends on the class method that made it.
/// A body feels a field when its field bit mask shares a bit with the field's category mask.
/// See https://developer.apple.com/documentation/spritekit/skfieldnode
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKFieldNode : SKNode
/// The area, in the node's coordinates, where the field acts. Nil means everywhere.
@property (nonatomic, retain, nullable) SKRegion *region;
/// How hard the field pushes; what the number scales depends on the kind of field.
@property (nonatomic) float strength;
/// The power of the distance by which the field weakens away from the node: 0 means no weakening, 2 weakens with the square of the distance.
@property (nonatomic) float falloff;
/// Distances closer than this are treated as this distance, so the field does not grow without bound near the node.
@property (nonatomic) float minimumRadius;
/// Whether the field acts at all.
@property (nonatomic, getter = isEnabled) BOOL enabled;
/// Whether a body inside this field's region feels this field alone, ignoring every other field.
@property (nonatomic, getter = isExclusive) BOOL exclusive;
/// The categories the field belongs to, compared with each body's field bit mask.
@property (nonatomic) uint32_t categoryBitMask;
/// The direction of a linear gravity or velocity field, from the vector it was made with; only x and y are used.
@property (nonatomic) vector_float3 direction;
/// How smooth a noise or turbulence field's pattern is, from 0 (rough) to 1 (smooth).
@property (nonatomic) float smoothness;
/// How quickly a noise or turbulence field's pattern changes over time.
@property (nonatomic) float animationSpeed;
/// A texture whose red and green channels give a velocity field its velocities. Setting it changes a velocity field only; setting nil makes it use `direction` again. Reading it always gives nil, as observed in the system.
@property (nonatomic, retain, nullable) SKTexture* texture;
/// Makes a field that slows bodies down in proportion to their speed.
+ (SKFieldNode *)dragField;
/// Makes a field that pushes bodies sideways around the node, so they circle it.
+ (SKFieldNode *)vortexField;
/// Makes a field that pulls bodies toward the node, like a planet's gravity.
+ (SKFieldNode *)radialGravityField;
/// Makes a field that accelerates bodies along one direction, like the world's gravity but limited to the field's region.
+ (SKFieldNode *)linearGravityFieldWithVector:(vector_float3)direction;
/// Makes a field that sets the velocity of the bodies inside it to the vector.
+ (SKFieldNode *)velocityFieldWithVector:(vector_float3)direction;
/// Makes a velocity field whose velocity comes from the texture's red and green channels. Ours reads the middle texel wherever the body is.
+ (SKFieldNode *)velocityFieldWithTexture:(SKTexture *)velocityTexture;
/// Makes a field that pushes bodies in random directions that vary smoothly across space and over time.
+ (SKFieldNode *)noiseFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
/// Makes a noise field whose push grows with each body's speed, so still bodies are left alone.
+ (SKFieldNode *)turbulenceFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
/// Makes a field that pulls bodies toward the node harder the farther away they are, so they bounce around it like weights on a spring.
+ (SKFieldNode *)springField;
/// Makes a field that pushes bodies by their charge: bodies of the field's sign are pushed away, the others pulled in.
+ (SKFieldNode *)electricField;
/// Makes a field that bends the paths of charged bodies that move through it, without changing their speed.
+ (SKFieldNode *)magneticField;
/// A block that works out the force on one body: given its position, velocity, mass and charge and the length of the step in seconds, it returns the force. Only x and y are used.
typedef vector_float3 (^SKFieldForceEvaluator)(vector_float3 position, vector_float3 velocity, float mass, float charge, NSTimeInterval deltaTime);
/// Makes a field whose force on each body is whatever the block returns.
+ (SKFieldNode *)customFieldWithEvaluationBlock:(SKFieldForceEvaluator)block;
@end
NS_ASSUME_NONNULL_END
