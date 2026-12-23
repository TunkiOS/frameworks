#import <Foundation/Foundation.h>
#import <UIKit/UIDynamicBehavior.h>

NS_ASSUME_NONNULL_BEGIN

/// Sets how items respond: their bounce, friction, density, damping, charge
/// and whether they turn or move at all; and gives them speed.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIDynamicItemBehavior : UIDynamicBehavior
/// Makes a behaviour for items.
- (instancetype)initWithItems:(NSArray<id<UIDynamicItem>> *)items NS_DESIGNATED_INITIALIZER;
/// Adds an item once.
- (void)addItem:(id<UIDynamicItem>)item;
/// Takes an item out.
- (void)removeItem:(id<UIDynamicItem>)item;
/// The items.
@property (nonatomic, readonly, copy) NSArray<id<UIDynamicItem>> *items;
/// How much speed a collision keeps; 0 to 1.
@property (readwrite, nonatomic) CGFloat elasticity;
/// How much items resist sliding along each other.
@property (readwrite, nonatomic) CGFloat friction;
/// Mass per area; 1 by default.
@property (readwrite, nonatomic) CGFloat density;
/// How much speed is damped.
@property (readwrite, nonatomic) CGFloat resistance;
/// How much turning is damped.
@property (readwrite, nonatomic) CGFloat angularResistance;
/// The charge electric and magnetic fields act on.
@property (readwrite, nonatomic) CGFloat charge API_AVAILABLE(ios(9.0));
/// Whether the items stay still, colliding as boundaries do.
@property (nonatomic, getter=isAnchored) BOOL anchored API_AVAILABLE(ios(9.0));
/// Whether the items may turn.
@property (readwrite, nonatomic) BOOL allowsRotation;
/// Adds to an item's speed, in points a second.
- (void)addLinearVelocity:(CGPoint)velocity forItem:(id<UIDynamicItem>)item;
/// An item's speed, while the behaviour is in an animator.
- (CGPoint)linearVelocityForItem:(id<UIDynamicItem>)item;
/// Adds to an item's turning speed, in radians a second.
- (void)addAngularVelocity:(CGFloat)velocity forItem:(id<UIDynamicItem>)item;
/// An item's turning speed.
- (CGFloat)angularVelocityForItem:(id<UIDynamicItem>)item;
@end

NS_ASSUME_NONNULL_END
