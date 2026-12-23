#import <Foundation/Foundation.h>
#import <UIKit/UIDynamicBehavior.h>

NS_ASSUME_NONNULL_BEGIN

@class UIRegion;

/// A field of force over a region, acting on items inside it.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIFieldBehavior : UIDynamicBehavior
- (instancetype)init NS_UNAVAILABLE;
/// Adds an item once.
- (void)addItem:(id<UIDynamicItem>)item;
/// Takes an item out.
- (void)removeItem:(id<UIDynamicItem>)item;
/// The items.
@property (nonatomic, readonly, copy) NSArray<id<UIDynamicItem>> *items;
/// The field's origin, in the animator's coordinates.
@property (nonatomic, assign) CGPoint position;
/// Where the field acts, around its origin; everywhere by default.
@property (nonatomic, strong) UIRegion *region;
/// How strong the field is; 1 by default.
@property (nonatomic, assign) CGFloat strength;
/// The exponent by which strength falls with distance.
@property (nonatomic, assign) CGFloat falloff;
/// The distance within which strength does not fall.
@property (nonatomic, assign) CGFloat minimumRadius;
/// The direction of a linear gravity or velocity field.
@property (nonatomic, assign) CGVector direction;
/// How smooth a noise field is, from 0 to 1.
@property (nonatomic, assign) CGFloat smoothness;
/// How fast a noise field changes, in cycles a second.
@property (nonatomic, assign) CGFloat animationSpeed;
/// Slows items in proportion to their speed.
+ (instancetype)dragField;
/// Turns items counterclockwise around the origin.
+ (instancetype)vortexField;
/// Pulls items to a point.
+ (instancetype)radialGravityFieldWithPosition:(CGPoint)position NS_SWIFT_NAME(radialGravityField(position:));
/// Pulls items the same way everywhere.
+ (instancetype)linearGravityFieldWithVector:(CGVector)direction NS_SWIFT_NAME(linearGravityField(direction:));
/// Gives items a speed.
+ (instancetype)velocityFieldWithVector:(CGVector)direction NS_SWIFT_NAME(velocityField(direction:));
/// Pushes items about at random, smoothly in space and time.
+ (instancetype)noiseFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed NS_SWIFT_NAME(noiseField(smoothness:animationSpeed:));
/// Noise that grows with an item's speed.
+ (instancetype)turbulenceFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed NS_SWIFT_NAME(turbulenceField(smoothness:animationSpeed:));
/// Pulls items to the origin in proportion to their distance.
+ (instancetype)springField;
/// Pushes charged items away from the origin, in proportion to their charge.
+ (instancetype)electricField;
/// Turns moving charged items.
+ (instancetype)magneticField;
/// A field whose force a block gives, for an item's position, speed,
/// mass and charge and the step's time.
+ (instancetype)fieldWithEvaluationBlock:(CGVector (^)(UIFieldBehavior *field, CGPoint position, CGVector velocity, CGFloat mass, CGFloat charge, NSTimeInterval deltaTime))block;
@end

NS_ASSUME_NONNULL_END
