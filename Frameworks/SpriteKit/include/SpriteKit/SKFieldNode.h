#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKAction.h>
#import <SpriteKit/SKNode.h>
#import <Foundation/Foundation.h>
@class SKTexture, SKRegion;
NS_ASSUME_NONNULL_BEGIN
/// The field node class.
SK_EXPORT API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10)) @interface SKFieldNode : SKNode
/// The region.
@property (nonatomic, retain, nullable) SKRegion *region;
/// The strength.
@property (nonatomic) float strength;
/// The falloff.
@property (nonatomic) float falloff;
/// The minimum radius.
@property (nonatomic) float minimumRadius;
/// Whether it is enabled.
@property (nonatomic, getter = isEnabled) BOOL enabled;
/// Whether it is exclusive.
@property (nonatomic, getter = isExclusive) BOOL exclusive;
/// The category bit mask.
@property (nonatomic) uint32_t categoryBitMask;
/// The direction.
@property (nonatomic) vector_float3 direction;
/// The smoothness.
@property (nonatomic) float smoothness;
/// The animation speed.
@property (nonatomic) float animationSpeed;
/// The texture.
@property (nonatomic, retain, nullable) SKTexture* texture;
/// Class method: drag field.
+ (SKFieldNode *)dragField;
/// Class method: vortex field.
+ (SKFieldNode *)vortexField;
/// Class method: radial gravity field.
+ (SKFieldNode *)radialGravityField;
/// Class method: linear gravity field with vector.
+ (SKFieldNode *)linearGravityFieldWithVector:(vector_float3)direction;
/// Class method: velocity field with vector.
+ (SKFieldNode *)velocityFieldWithVector:(vector_float3)direction;
/// Class method: velocity field with texture.
+ (SKFieldNode *)velocityFieldWithTexture:(SKTexture *)velocityTexture;
/// Class method: noise field with smoothness animation speed.
+ (SKFieldNode *)noiseFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
/// Class method: turbulence field with smoothness animation speed.
+ (SKFieldNode *)turbulenceFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed;
/// Class method: spring field.
+ (SKFieldNode *)springField;
/// Class method: electric field.
+ (SKFieldNode *)electricField;
/// Class method: magnetic field.
+ (SKFieldNode *)magneticField;
typedef vector_float3 (^SKFieldForceEvaluator)(vector_float3 position, vector_float3 velocity, float mass, float charge, NSTimeInterval deltaTime);
/// Class method: custom field with evaluation block.
+ (SKFieldNode *)customFieldWithEvaluationBlock:(SKFieldForceEvaluator)block;
@end
NS_ASSUME_NONNULL_END
