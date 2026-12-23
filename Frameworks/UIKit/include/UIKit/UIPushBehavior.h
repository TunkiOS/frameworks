#import <Foundation/Foundation.h>
#import <UIKit/UIDynamicBehavior.h>
#import <UIKit/UIEdgeInsets.h>

NS_ASSUME_NONNULL_BEGIN

/// Whether a push goes on or happens once.
typedef NS_ENUM(NSInteger, UIPushBehaviorMode) {
    /// A force for as long as the push is active.
    UIPushBehaviorModeContinuous,
    /// One change of speed, after which the push makes itself inactive.
    UIPushBehaviorModeInstantaneous
} API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIPushBehavior.Mode);

/// Pushes items: a force of magnitude 1 accelerates a 100 by 100 point item
/// of density 1 by 100 points a second squared.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIPushBehavior : UIDynamicBehavior
/// Makes a push of a mode for items.
- (instancetype)initWithItems:(NSArray<id<UIDynamicItem>> *)items mode:(UIPushBehaviorMode)mode NS_DESIGNATED_INITIALIZER;
/// Adds an item once.
- (void)addItem:(id<UIDynamicItem>)item;
/// Takes an item out.
- (void)removeItem:(id<UIDynamicItem>)item;
/// The items.
@property (nonatomic, readonly, copy) NSArray<id<UIDynamicItem>> *items;
/// Where the push meets an item, from its centre; off centre, it turns it.
- (UIOffset)targetOffsetFromCenterForItem:(id<UIDynamicItem>)item;
/// Sets where the push meets an item.
- (void)setTargetOffsetFromCenter:(UIOffset)o forItem:(id<UIDynamicItem>)item;
/// The mode.
@property (nonatomic, readonly) UIPushBehaviorMode mode;
/// Whether the push acts.
@property (nonatomic, readwrite) BOOL active;
/// The push's direction in radians, clockwise from the right.
@property (readwrite, nonatomic) CGFloat angle;
/// The push's strength.
@property (readwrite, nonatomic) CGFloat magnitude;
/// The push as a vector.
@property (readwrite, nonatomic) CGVector pushDirection;
/// Sets direction and strength at once.
- (void)setAngle:(CGFloat)angle magnitude:(CGFloat)magnitude;
@end

NS_ASSUME_NONNULL_END
