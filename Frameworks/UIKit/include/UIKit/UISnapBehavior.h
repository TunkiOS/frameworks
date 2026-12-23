#import <Foundation/Foundation.h>
#import <UIKit/UIDynamicBehavior.h>

NS_ASSUME_NONNULL_BEGIN

/// Moves an item to a point, as on a damped spring, and keeps it from turning.
API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UISnapBehavior : UIDynamicBehavior
/// Makes a snap of an item to a point.
- (instancetype)initWithItem:(id<UIDynamicItem>)item snapToPoint:(CGPoint)point NS_DESIGNATED_INITIALIZER;
/// The point.
@property (nonatomic, assign) CGPoint snapPoint API_AVAILABLE(ios(9.0));
/// From 0 to 1: how little the item overshoots; 0.5 by default.
@property (nonatomic, assign) CGFloat damping;
@end

NS_ASSUME_NONNULL_END
