#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class UIDynamicAnimator, UIBezierPath;

/// The shape an item collides as.
typedef NS_ENUM(NSUInteger, UIDynamicItemCollisionBoundsType) {
    /// Its bounds rectangle.
    UIDynamicItemCollisionBoundsTypeRectangle,
    /// The ellipse inside its bounds.
    UIDynamicItemCollisionBoundsTypeEllipse,
    /// The path it gives as `collisionBoundingPath`.
    UIDynamicItemCollisionBoundsTypePath
} API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos);

/// Something a dynamic animator can move: it has a centre, bounds and a
/// transform the animator sets.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIDynamicItem <NSObject>
/// The centre, which the animator moves.
@property (nonatomic, readwrite) CGPoint center;
/// The bounds, whose size the animator reads.
@property (nonatomic, readonly) CGRect bounds;
/// The transform, whose rotation the animator sets.
@property (nonatomic, readwrite) CGAffineTransform transform;
@optional
/// The shape the item collides as; a rectangle when not given.
@property (nonatomic, readonly) UIDynamicItemCollisionBoundsType collisionBoundsType API_AVAILABLE(ios(9.0));
/// For the path shape: a convex outline around the item's centre.
@property (nonatomic, readonly) UIBezierPath *collisionBoundingPath API_AVAILABLE(ios(9.0));
@end

/// Items that move together as one.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIDynamicItemGroup : NSObject <UIDynamicItem>
/// Makes a group of items.
- (instancetype)initWithItems:(NSArray<id<UIDynamicItem>> *)items;
/// The items.
@property (nonatomic, readonly, copy) NSArray<id<UIDynamicItem>> *items;
@end

/// A behaviour of a dynamic animator: a force, tie or rule on some items,
/// or, for this base class, a set of child behaviours.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIDynamicBehavior : NSObject
/// Adds a child behaviour, which acts with this one.
- (void)addChildBehavior:(UIDynamicBehavior *)behavior;
/// Takes a child behaviour out.
- (void)removeChildBehavior:(UIDynamicBehavior *)behavior;
/// The children.
@property (nonatomic, readonly, copy) NSArray<__kindof UIDynamicBehavior *> *childBehaviors;
/// A block run at every step of the animation.
@property (nullable, nonatomic, copy) void (^action)(void);
/// Called before the behaviour joins an animator, or with nil before it
/// leaves one.
- (void)willMoveToAnimator:(nullable UIDynamicAnimator *)dynamicAnimator;
/// The animator the behaviour is in.
@property (nullable, nonatomic, readonly) UIDynamicAnimator *dynamicAnimator;
@end

NS_ASSUME_NONNULL_END
