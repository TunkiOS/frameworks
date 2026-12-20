#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKPhysicsContact.h>
#import <SpriteKit/SpriteKitBase.h>
@class SKPhysicsJoint;
@class SKFieldNode;
NS_ASSUME_NONNULL_BEGIN
SK_EXPORT @protocol SKPhysicsContactDelegate<NSObject>
@optional
/// Instance method: did begin contact.
- (void)didBeginContact:(SKPhysicsContact *)contact;
/// Instance method: did end contact.
- (void)didEndContact:(SKPhysicsContact *)contact;
@end
/// The physics world class.
SK_EXPORT @interface SKPhysicsWorld : NSObject<NSSecureCoding>
/// The gravity.
@property (nonatomic) CGVector gravity;
/// The speed.
@property (nonatomic) CGFloat speed;
/// The contact delegate.
@property (nonatomic, assign, nullable) id<SKPhysicsContactDelegate> contactDelegate;
/// Instance method: add joint.
- (void)addJoint:(SKPhysicsJoint *)joint;
/// Instance method: remove joint.
- (void)removeJoint:(SKPhysicsJoint *)joint;
/// Instance method: remove all joints.
- (void)removeAllJoints;
/// Instance method: sample fields at.
- (vector_float3)sampleFieldsAt:(vector_float3)position API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Instance method: body at point.
- (nullable SKPhysicsBody *)bodyAtPoint:(CGPoint)point;
/// Instance method: body in rect.
- (nullable SKPhysicsBody *)bodyInRect:(CGRect)rect;
/// Instance method: body along ray start end.
- (nullable SKPhysicsBody *)bodyAlongRayStart:(CGPoint)start end:(CGPoint)end;
/// Instance method: enumerate bodies at point using block.
- (void)enumerateBodiesAtPoint:(CGPoint)point usingBlock:(void (^)(SKPhysicsBody *body, BOOL *stop))block;
/// Instance method: enumerate bodies in rect using block.
- (void)enumerateBodiesInRect:(CGRect)rect usingBlock:(void (^)(SKPhysicsBody *body, BOOL *stop))block;
/// Instance method: enumerate bodies along ray start end using block.
- (void)enumerateBodiesAlongRayStart:(CGPoint)start end:(CGPoint)end
                          usingBlock:(void (^)(SKPhysicsBody *body, CGPoint point, CGVector normal, BOOL *stop))block;
@end
NS_ASSUME_NONNULL_END
