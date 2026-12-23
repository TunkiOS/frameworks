#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIGestureRecognizer.h>

NS_ASSUME_NONNULL_BEGIN

/// Recognizes a pointer or a pencil hovering over its view: it begins when
/// the pointer comes over the view, changes as it moves and ends when it leaves.
API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface UIHoverGestureRecognizer : UIGestureRecognizer
/// How high a pencil is above the screen, from 0 to 1; 0 for a pointer.
@property (nonatomic, readonly) CGFloat zOffset API_AVAILABLE(ios(16.1));
/// A hovering pencil's direction in the view, in radians; 0 for a pointer.
- (CGFloat)azimuthAngleInView:(nullable UIView *)view API_AVAILABLE(ios(16.4));
/// A hovering pencil's direction in the view as a unit vector; zero for a pointer.
- (CGVector)azimuthUnitVectorInView:(nullable UIView *)view API_AVAILABLE(ios(16.4));
/// A hovering pencil's angle from the screen, in radians; 0 for a pointer.
@property (nonatomic, readonly) CGFloat altitudeAngle API_AVAILABLE(ios(16.4));
/// A hovering pencil's turn about its own axis, in radians; 0 for a pointer.
@property (nonatomic, readonly) CGFloat rollAngle API_AVAILABLE(ios(17.5)) API_UNAVAILABLE(watchos, tvos);

/// Tells the recognizer a pointer is at the location, in its view's
/// coordinates: it begins, or changes if it had begun. A platform layer
/// calls this as the pointer moves over the view.
- (void)_compatHoverAtLocation:(CGPoint)location;
/// Tells the recognizer the pointer left its view: it ends.
- (void)_compatHoverEnded;
@end

NS_ASSUME_NONNULL_END
