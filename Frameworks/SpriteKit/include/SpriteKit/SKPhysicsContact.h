#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKPhysicsBody.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// Describes a contact between two physics bodies, delivered to the world's contact delegate.
SK_EXPORT @interface SKPhysicsContact : NSObject
/// One of the two bodies involved in the contact.
@property (nonatomic, readonly) SKPhysicsBody *bodyA;
/// The other body involved in the contact.
@property (nonatomic, readonly) SKPhysicsBody *bodyB;
/// The point of contact, in scene coordinates.
@property (nonatomic, readonly) CGPoint contactPoint;
/// The direction of the contact surface's normal, pointing from the first body toward the second.
@property (nonatomic, readonly) CGVector contactNormal;
/// The size of the impulse applied by the collision, in newton-seconds.
@property (nonatomic, readonly) CGFloat collisionImpulse;
@end
NS_ASSUME_NONNULL_END
