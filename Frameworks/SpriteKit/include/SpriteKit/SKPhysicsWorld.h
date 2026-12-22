#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKPhysicsContact.h>
#import <SpriteKit/SpriteKitBase.h>
@class SKPhysicsJoint;
@class SKFieldNode;
NS_ASSUME_NONNULL_BEGIN
/// Methods an object implements to hear when two physics bodies start or stop touching. Only pairs whose contact test masks ask for it are reported.
SK_EXPORT @protocol SKPhysicsContactDelegate<NSObject>
@optional
/// Called during a simulation step when two bodies have just come into contact.
- (void)didBeginContact:(SKPhysicsContact *)contact;
/// Called during a simulation step when two bodies that were touching have separated.
- (void)didEndContact:(SKPhysicsContact *)contact;
@end
/// The physics simulation of one scene: its gravity and speed, the joints between its bodies, and queries for the bodies at a place.
/// Every scene has one; programs reach it through the scene rather than making their own.
/// See https://developer.apple.com/documentation/spritekit/skphysicsworld
SK_EXPORT @interface SKPhysicsWorld : NSObject<NSSecureCoding>
/// The acceleration of gravity on bodies that are affected by it, in meters per second squared; (0, -9.8) by default.
@property (nonatomic) CGVector gravity;
/// How fast simulated time passes compared with the scene's time: 1 is normal, 0 freezes the simulation.
@property (nonatomic) CGFloat speed;
/// The object told about contacts. Not retained.
@property (nonatomic, assign, nullable) id<SKPhysicsContactDelegate> contactDelegate;
/// Puts a joint into the simulation, so it starts holding its two bodies together. The world keeps the joint until it is removed.
- (void)addJoint:(SKPhysicsJoint *)joint;
/// Takes a joint out of the simulation, freeing its bodies from each other.
- (void)removeJoint:(SKPhysicsJoint *)joint;
/// Takes every joint out of the simulation.
- (void)removeAllJoints;
/// The total force the scene's fields would put on a body with unit mass and unit charge at a position; z is always 0.
- (vector_float3)sampleFieldsAt:(vector_float3)position API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// A body whose shape contains the point, in scene coordinates, or nil if none does.
- (nullable SKPhysicsBody *)bodyAtPoint:(CGPoint)point;
/// A body whose shape overlaps the rectangle, in scene coordinates, or nil if none does.
- (nullable SKPhysicsBody *)bodyInRect:(CGRect)rect;
/// The body a line from the start to the end point meets first, or nil if it meets none.
- (nullable SKPhysicsBody *)bodyAlongRayStart:(CGPoint)start end:(CGPoint)end;
/// Calls the block with each body whose shape contains the point; set `*stop` to YES to end early.
- (void)enumerateBodiesAtPoint:(CGPoint)point usingBlock:(void (^)(SKPhysicsBody *body, BOOL *stop))block;
/// Calls the block with each body whose shape overlaps the rectangle; set `*stop` to YES to end early.
- (void)enumerateBodiesInRect:(CGRect)rect usingBlock:(void (^)(SKPhysicsBody *body, BOOL *stop))block;
/// Calls the block with each body a line from the start to the end point meets, with the point where it enters the body and the surface normal there; set `*stop` to YES to end early.
- (void)enumerateBodiesAlongRayStart:(CGPoint)start end:(CGPoint)end
                          usingBlock:(void (^)(SKPhysicsBody *body, CGPoint point, CGVector normal, BOOL *stop))block;
@end
NS_ASSUME_NONNULL_END
