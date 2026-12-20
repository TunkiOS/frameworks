#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKPhysicsContact.h>
#import <SpriteKit/SpriteKitBase.h>
@class SKPhysicsJoint;
@class SKFieldNode;
NS_ASSUME_NONNULL_BEGIN
/// Receives notifications when physics bodies begin or stop touching.
SK_EXPORT @protocol SKPhysicsContactDelegate<NSObject>
@optional
/// Called when two bodies that are set up for contact testing start touching.
- (void)didBeginContact:(SKPhysicsContact *)contact;
/// Called when two bodies stop touching.
- (void)didEndContact:(SKPhysicsContact *)contact;
@end
/// The simulation environment of a scene: global gravity and speed, joints, and spatial queries.
SK_EXPORT @interface SKPhysicsWorld : NSObject<NSSecureCoding>
/// The acceleration applied to bodies affected by gravity, in meters per second squared.
@property (nonatomic) CGVector gravity;
/// The rate at which the simulation runs relative to real time.
@property (nonatomic) CGFloat speed;
/// The object notified when contacts begin and end.
@property (nonatomic, assign, nullable) id<SKPhysicsContactDelegate> contactDelegate;
/// Adds a joint to the world so it constrains its bodies.
- (void)addJoint:(SKPhysicsJoint *)joint;
/// Removes a joint from the world.
- (void)removeJoint:(SKPhysicsJoint *)joint;
/// Removes every joint from the world.
- (void)removeAllJoints;
/// Returns the combined force of the fields acting on a unit body at the given position.
- (vector_float3)sampleFieldsAt:(vector_float3)position API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Returns a body containing the point, or nil if there is none.
- (nullable SKPhysicsBody *)bodyAtPoint:(CGPoint)point;
/// Returns a body that overlaps the rectangle, or nil if there is none.
- (nullable SKPhysicsBody *)bodyInRect:(CGRect)rect;
/// Returns the first body hit by a ray from the start point to the end point, or nil if none is hit.
- (nullable SKPhysicsBody *)bodyAlongRayStart:(CGPoint)start end:(CGPoint)end;
/// Calls the block for each body containing the point. Set the stop flag to end enumeration early.
- (void)enumerateBodiesAtPoint:(CGPoint)point usingBlock:(void (^)(SKPhysicsBody *body, BOOL *stop))block;
/// Calls the block for each body overlapping the rectangle. Set the stop flag to end enumeration early.
- (void)enumerateBodiesInRect:(CGRect)rect usingBlock:(void (^)(SKPhysicsBody *body, BOOL *stop))block;
/// Calls the block for each body hit by the ray, giving the hit point and surface normal. Set the stop flag to end enumeration early.
- (void)enumerateBodiesAlongRayStart:(CGPoint)start end:(CGPoint)end
                          usingBlock:(void (^)(SKPhysicsBody *body, CGPoint point, CGVector normal, BOOL *stop))block;
@end
NS_ASSUME_NONNULL_END
