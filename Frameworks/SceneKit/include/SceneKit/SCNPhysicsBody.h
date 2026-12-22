#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>

@class SCNPhysicsShape;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNPhysicsBodyType : NSInteger;
typedef enum SCNPhysicsBodyType SCNPhysicsBodyType;

enum API_AVAILABLE(macos(10.10)) SCNPhysicsBodyType : NSInteger {
    SCNPhysicsBodyTypeStatic,
    SCNPhysicsBodyTypeDynamic,
    SCNPhysicsBodyTypeKinematic
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCNPhysicsCollisionCategory : NSUInteger;
typedef enum SCNPhysicsCollisionCategory SCNPhysicsCollisionCategory;

enum API_AVAILABLE(macos(10.10)) SCNPhysicsCollisionCategory : NSUInteger {
    SCNPhysicsCollisionCategoryDefault = 1 << 0,
    SCNPhysicsCollisionCategoryStatic = 1 << 1,
    SCNPhysicsCollisionCategoryAll = ~0UL
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsBody : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)staticBody;
+ (nonnull instancetype)dynamicBody;
+ (nonnull instancetype)kinematicBody;
+ (nonnull instancetype)bodyWithType:(SCNPhysicsBodyType)type shape:(nullable SCNPhysicsShape *)shape;
@property (nonatomic) SCNPhysicsBodyType type;
@property (nonatomic) CGFloat mass;
@property (nonatomic) SCNVector3 momentOfInertia API_AVAILABLE(ios(9.0), macos(10.11));
@property (nonatomic) BOOL usesDefaultMomentOfInertia API_AVAILABLE(ios(9.0), macos(10.11));
@property (nonatomic) CGFloat charge;
@property (nonatomic) CGFloat friction;
@property (nonatomic) CGFloat restitution;
@property (nonatomic) CGFloat rollingFriction;
@property (retain, nonatomic, nullable) SCNPhysicsShape *physicsShape;
@property (readonly, nonatomic) BOOL isResting;
@property (nonatomic) BOOL allowsResting;
@property (nonatomic) SCNVector3 velocity;
@property (nonatomic) SCNVector4 angularVelocity;
@property (nonatomic) CGFloat damping;
@property (nonatomic) CGFloat angularDamping;
@property (nonatomic) SCNVector3 velocityFactor;
@property (nonatomic) SCNVector3 angularVelocityFactor;
@property (nonatomic) NSUInteger categoryBitMask;
@property (nonatomic) NSUInteger collisionBitMask;
@property (nonatomic) NSUInteger contactTestBitMask API_AVAILABLE(ios(9.0), macos(10.11));
@property (getter=isAffectedByGravity, nonatomic) BOOL affectedByGravity API_AVAILABLE(ios(9.0), macos(10.11));
- (void)applyForce:(SCNVector3)direction impulse:(BOOL)impulse;
- (void)applyForce:(SCNVector3)direction atPosition:(SCNVector3)position impulse:(BOOL)impulse;
- (void)applyTorque:(SCNVector4)torque impulse:(BOOL)impulse;
- (void)clearAllForces;
- (void)resetTransform;
- (void)setResting:(BOOL)resting API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0));
@property (nonatomic) CGFloat continuousCollisionDetectionThreshold API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (nonatomic) SCNVector3 centerOfMassOffset API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (nonatomic) CGFloat linearRestingThreshold API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (nonatomic) CGFloat angularRestingThreshold API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@end

#ifdef __cplusplus
}
#endif
