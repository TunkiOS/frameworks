#import <Foundation/Foundation.h>
#import <UIKit/UIDynamicBehavior.h>

NS_ASSUME_NONNULL_BEGIN

/// Pulls items in a direction: a magnitude of 1 accelerates them by 1000
/// points a second squared.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIGravityBehavior : UIDynamicBehavior
/// Makes a behaviour pulling items down.
- (instancetype)initWithItems:(NSArray<id<UIDynamicItem>> *)items NS_DESIGNATED_INITIALIZER;
/// Adds an item once.
- (void)addItem:(id<UIDynamicItem>)item;
/// Takes an item out.
- (void)removeItem:(id<UIDynamicItem>)item;
/// The items.
@property (nonatomic, readonly, copy) NSArray<id<UIDynamicItem>> *items;
/// The pull as a vector; (0, 1) by default.
@property (readwrite, nonatomic) CGVector gravityDirection;
/// The pull's direction in radians, clockwise from the right.
@property (readwrite, nonatomic) CGFloat angle;
/// The pull's strength.
@property (readwrite, nonatomic) CGFloat magnitude;
/// Sets direction and strength at once.
- (void)setAngle:(CGFloat)angle magnitude:(CGFloat)magnitude;
@end

NS_ASSUME_NONNULL_END
