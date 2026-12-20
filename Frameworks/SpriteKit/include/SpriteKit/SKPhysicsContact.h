#pragma once
#import <Foundation/Foundation.h>
#import <SpriteKit/SKPhysicsBody.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// The physics contact class.
SK_EXPORT @interface SKPhysicsContact : NSObject
/// The body a (read only).
@property (nonatomic, readonly) SKPhysicsBody *bodyA;
/// The body b (read only).
@property (nonatomic, readonly) SKPhysicsBody *bodyB;
/// The contact point (read only).
@property (nonatomic, readonly) CGPoint contactPoint;
/// The contact normal (read only).
@property (nonatomic, readonly) CGVector contactNormal;
/// The collision impulse (read only).
@property (nonatomic, readonly) CGFloat collisionImpulse;
@end
NS_ASSUME_NONNULL_END
