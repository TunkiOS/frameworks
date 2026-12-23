#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

@class UIView, UIWindow, UIGestureRecognizer;

NS_ASSUME_NONNULL_BEGIN

/// Where a touch is in its lifetime.
typedef NS_ENUM(NSInteger, UITouchPhase) {
    /// The touch has just come down.
    UITouchPhaseBegan,
    /// The touch has moved since the last report.
    UITouchPhaseMoved,
    /// The touch is down but has not moved since the last report.
    UITouchPhaseStationary,
    /// The touch has lifted.
    UITouchPhaseEnded,
    /// The system stopped following the touch before it lifted.
    UITouchPhaseCancelled,
    /// A pointer that is not pressed has come over the window.
    UITouchPhaseRegionEntered API_AVAILABLE(ios(13.4), macCatalyst(13.4)),
    /// A pointer that is not pressed moved within the window.
    UITouchPhaseRegionMoved API_AVAILABLE(ios(13.4), macCatalyst(13.4)),
    /// A pointer that is not pressed has left the window.
    UITouchPhaseRegionExited API_AVAILABLE(ios(13.4), macCatalyst(13.4)),
} NS_SWIFT_NAME(UITouch.Phase);

/// What produced a touch. Every touch here is a direct one for now.
typedef NS_ENUM(NSInteger, UITouchType) {
    /// A finger on the screen.
    UITouchTypeDirect API_AVAILABLE(ios(9.0), macCatalyst(13.1)),
    /// A touch that does not land on the screen, such as from a remote.
    UITouchTypeIndirect API_AVAILABLE(ios(9.0), macCatalyst(13.1)),
    /// A pen on the screen.
    UITouchTypePencil API_AVAILABLE(ios(9.1), macCatalyst(13.1)),
    /// Another name for the pen.
    UITouchTypeStylus API_AVAILABLE(ios(9.1), macCatalyst(13.1)) = UITouchTypePencil,
    /// A mouse or trackpad pointer.
    UITouchTypeIndirectPointer API_AVAILABLE(ios(13.4), macCatalyst(13.4)),
} NS_SWIFT_NAME(UITouch.TouchType) API_AVAILABLE(ios(9.0), macCatalyst(13.1));

/// A set of a touch's values, used to say which are estimates.
typedef NS_OPTIONS(NSInteger, UITouchProperties) {
    /// The pressure.
    UITouchPropertyForce API_AVAILABLE(ios(9.1), macCatalyst(13.1)) = (1UL << 0),
    /// The direction a pen points in, across the screen.
    UITouchPropertyAzimuth API_AVAILABLE(ios(9.1), macCatalyst(13.1)) = (1UL << 1),
    /// The angle of a pen to the screen.
    UITouchPropertyAltitude API_AVAILABLE(ios(9.1), macCatalyst(13.1)) = (1UL << 2),
    /// The position.
    UITouchPropertyLocation API_AVAILABLE(ios(9.1), macCatalyst(13.1)) = (1UL << 3),
    /// How far a pen is turned about its own axis.
    UITouchPropertyRoll API_AVAILABLE(ios(17.5)) API_UNAVAILABLE(watchos, tvos) = (1UL << 4),
} NS_SWIFT_NAME(UITouch.Properties) API_AVAILABLE(ios(9.1), macCatalyst(13.1));

/// One finger, pen or pointer in contact with the screen, followed from the
/// moment it lands until it lifts.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UITouch : NSObject

/// Makes a touch that has begun at the origin, in no window.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// When the touch last changed, in seconds since the system started.
@property (nonatomic, readonly) NSTimeInterval timestamp API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Where the touch is in its lifetime.
@property (nonatomic, readonly) UITouchPhase phase API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// How many taps in a row this touch is part of, counting this one.
@property (nonatomic, readonly) NSUInteger tapCount API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// What produced the touch; always a finger here for now.
@property (nonatomic, readonly) UITouchType type API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// The pressure of the touch; 0 when the input has no pressure, as for
/// every touch here.
@property (nonatomic, readonly) CGFloat force API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// The largest pressure the input can report; 0 here, where no input
/// reports pressure.
@property (nonatomic, readonly) CGFloat maximumPossibleForce API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// The radius of the contact area, in points; 20 here for every touch.
@property (nonatomic, readonly) CGFloat majorRadius API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// How far the contact radius may be off, in points; 5 here.
@property (nonatomic, readonly) CGFloat majorRadiusTolerance API_AVAILABLE(ios(8.0), macCatalyst(13.1));
/// The angle between a pen and the screen's surface; a right angle for a finger.
@property (nonatomic, readonly) CGFloat altitudeAngle API_AVAILABLE(ios(9.1), macCatalyst(13.1));
/// The rotation of a pen around its own axis; 0 when it has none.
@property (nonatomic, readonly) CGFloat rollAngle API_AVAILABLE(ios(17.5), macCatalyst(17.5));
/// The values still to be refined by later updates; none here.
@property (nonatomic, readonly) UITouchProperties estimatedProperties API_AVAILABLE(ios(9.1), macCatalyst(13.1));
/// The values for which an update is still on its way; none here.
@property (nonatomic, readonly) UITouchProperties estimatedPropertiesExpectingUpdates API_AVAILABLE(ios(9.1), macCatalyst(13.1));

/// The window the touch began in.
@property (nonatomic, readonly, nullable, strong) UIWindow *window API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The view the touch began in, found by hit testing; nil if it hit none.
@property (nonatomic, readonly, nullable, strong) UIView *view API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The touch's position in a view's coordinates, or the window's if nil.
- (CGPoint)locationInView:(nullable UIView *)view API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Where the touch was before its latest move, in a view's coordinates.
- (CGPoint)previousLocationInView:(nullable UIView *)view API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// The touch's position to the precision the input gives, in a view's
/// coordinates; the same as `locationInView:` here.
- (CGPoint)preciseLocationInView:(nullable UIView *)view API_AVAILABLE(ios(9.1));
/// The precise position before the latest move; the same as
/// `previousLocationInView:` here.
- (CGPoint)precisePreviousLocationInView:(nullable UIView *)view API_AVAILABLE(ios(9.1));
/// The direction a pen points across the screen, in radians in a view's
/// coordinates; 0 for a touch that is not a pen's, as every touch here.
- (CGFloat)azimuthAngleInView:(nullable UIView *)view API_AVAILABLE(ios(9.1));
/// The pen's direction as a unit vector; the zero vector for a touch that is
/// not a pen's.
- (CGVector)azimuthUnitVectorInView:(nullable UIView *)view API_AVAILABLE(ios(9.1));
/// The number that matches later updates of estimated values to this
/// touch; nil, as no values are estimated here.
@property (nonatomic, readonly) NSNumber * _Nullable estimationUpdateIndex API_AVAILABLE(ios(9.1));

/// The gesture recognizers the touch is being delivered to, set when it began; nil before.
@property (nullable, nonatomic, readonly, copy) NSArray<UIGestureRecognizer *> *gestureRecognizers API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Sets the recognizers of the touch, for the code that delivers touches.
- (void)_compatSetGestureRecognizers:(NSArray<UIGestureRecognizer *> *)recognizers;

/// The touch's position in its window's coordinates.
@property (nonatomic, readonly) CGPoint windowLocation;
/// Where the touch was before its latest move, in window coordinates.
@property (nonatomic, readonly) CGPoint previousWindowLocation;

/// Makes a touch in the given phase at a window location, for the code that
/// delivers touches.
+ (UITouch *)_compatTouchWithPhase:(UITouchPhase)phase
                        windowLocation:(CGPoint)location
                             timestamp:(NSTimeInterval)timestamp
                              tapCount:(NSUInteger)tapCount;
/// Ties the touch to the window and view it began in.
- (void)_compatAttachToWindow:(nullable UIWindow *)window view:(nullable UIView *)view;
/// Moves the touch to a new phase and location, remembering where it was.
- (void)_compatUpdateWithPhase:(UITouchPhase)phase
                windowLocation:(CGPoint)location
                     timestamp:(NSTimeInterval)timestamp;

@end

NS_ASSUME_NONNULL_END
