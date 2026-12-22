#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKPhysicsBody.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// A report of two physics bodies touching, handed to the world's contact delegate when the bodies' contact masks ask for it.
/// See https://developer.apple.com/documentation/spritekit/skphysicscontact
SK_EXPORT @interface SKPhysicsContact : NSObject
/// The first body of the pair; which of the two comes first is not meaningful.
@property (nonatomic, readonly) SKPhysicsBody *bodyA;
/// The second body of the pair.
@property (nonatomic, readonly) SKPhysicsBody *bodyB;
/// Where the bodies touch, in the scene's coordinates.
@property (nonatomic, readonly) CGPoint contactPoint;
/// The unit normal of the touching surfaces, as the physics engine reports it.
@property (nonatomic, readonly) CGVector contactNormal;
/// How hard the bodies struck each other: the impulse of the collision, in newton-seconds.
@property (nonatomic, readonly) CGFloat collisionImpulse;
@end
NS_ASSUME_NONNULL_END
