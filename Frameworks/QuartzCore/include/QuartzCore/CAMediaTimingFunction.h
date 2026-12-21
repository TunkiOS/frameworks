#import <Foundation/Foundation.h>
#import <QuartzCore/CAMediaTiming.h>

NS_ASSUME_NONNULL_BEGIN

/// The name of a standard pacing curve.
typedef NSString * CAMediaTimingFunctionName NS_TYPED_ENUM API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));

/// Constant speed.
extern CAMediaTimingFunctionName const kCAMediaTimingFunctionLinear NS_SWIFT_NAME(linear) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Starts slowly and speeds up.
extern CAMediaTimingFunctionName const kCAMediaTimingFunctionEaseIn NS_SWIFT_NAME(easeIn) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Starts quickly and slows down at the end.
extern CAMediaTimingFunctionName const kCAMediaTimingFunctionEaseOut NS_SWIFT_NAME(easeOut) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// Slow at both ends, fast in the middle.
extern CAMediaTimingFunctionName const kCAMediaTimingFunctionEaseInEaseOut NS_SWIFT_NAME(easeInEaseOut) API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1));
/// The curve used when none is set: a gentle start and a longer ease at the end.
extern CAMediaTimingFunctionName const kCAMediaTimingFunctionDefault NS_SWIFT_NAME(default) API_AVAILABLE(macos(10.6), ios(3.0), macCatalyst(13.1));

/// A pacing curve: a cubic Bezier from (0, 0) to (1, 1) with two control
/// points, mapping the fraction of time that has passed to the fraction of
/// the change that has happened. Only the control points are public here;
/// `-_compatValueAtProgress:` evaluates the curve.
NS_SWIFT_NAME(CAMediaTimingFunction)
API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1))
@interface CAMediaTimingFunction : NSObject <NSSecureCoding>
{
@private
  struct CAMediaTimingFunctionPrivate *_priv;
}

/// Makes the linear curve.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// Makes the standard curve with the name; the same as `+functionWithName:`, spelled as an initializer.
- (instancetype)initWithName:(CAMediaTimingFunctionName)name;
/// The standard curve with the name; an unknown name raises an exception.
+ (instancetype)functionWithName:(CAMediaTimingFunctionName)name NS_SWIFT_NAME(function(withName:));
/// A curve through the two control points, given as x and y of each.
+ (instancetype)functionWithControlPoints:(float)c1x :(float)c1y :(float)c2x :(float)c2y NS_SWIFT_NAME(function(controlPoints:_:_:_:));
/// Makes a curve through the two control points, given as x and y of each.
- (instancetype)initWithControlPoints:(float)c1x :(float)c1y :(float)c2x :(float)c2y NS_DESIGNATED_INITIALIZER;

/// Writes the x and y of one of the curve's four points: 0 is the start
/// (0, 0), 1 and 2 are the control points, and 3 is the end (1, 1).
- (void)getControlPointAtIndex:(size_t)idx values:(float[_Nonnull 2])ptr NS_SWIFT_NAME(getControlPoint(at:values:));

/// The eased fraction for a fraction of the time in 0...1: the curve's y
/// at the point where its x equals the argument.
- (double)_compatValueAtProgress:(double)progress;

@end

NS_ASSUME_NONNULL_END
