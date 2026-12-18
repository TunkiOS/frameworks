#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

@class UIView, UIWindow, UIGestureRecognizer;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, UITouchPhase) {
    UITouchPhaseBegan,
    UITouchPhaseMoved,
    UITouchPhaseStationary,
    UITouchPhaseEnded,
    UITouchPhaseCancelled,
    UITouchPhaseRegionEntered,
    UITouchPhaseRegionMoved,
    UITouchPhaseRegionExited,
} NS_SWIFT_NAME(UITouch.Phase);

typedef NS_ENUM(NSInteger, UITouchType) {
    UITouchTypeDirect,
    UITouchTypeIndirect,
    UITouchTypePencil,
    UITouchTypeStylus = UITouchTypePencil,
    UITouchTypeIndirectPointer,
} NS_SWIFT_NAME(UITouch.TouchType);

typedef NS_OPTIONS(NSInteger, UITouchProperties) {
    UITouchPropertiesForce = (1UL << 0),
    UITouchPropertiesAzimuth = (1UL << 1),
    UITouchPropertiesAltitude = (1UL << 2),
    UITouchPropertiesLocation = (1UL << 3),
} NS_SWIFT_NAME(UITouch.Properties);

/// One finger, pen or pointer in contact with the screen, followed from the
/// moment it lands until it lifts.
NS_SWIFT_UI_ACTOR
@interface UITouch : NSObject

- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// When the touch last changed, in seconds since the system started.
@property (nonatomic, readonly) NSTimeInterval timestamp;
/// Where the touch is in its lifetime.
@property (nonatomic, readonly) UITouchPhase phase;
/// How many taps in a row this touch is part of, counting this one.
@property (nonatomic, readonly) NSUInteger tapCount;
/// What produced the touch.
@property (nonatomic, readonly) UITouchType type;
/// The pressure of the touch; 0 when the input has no pressure.
@property (nonatomic, readonly) CGFloat force;
/// The largest pressure the input can report.
@property (nonatomic, readonly) CGFloat maximumPossibleForce;
/// The radius of the contact area, in points.
@property (nonatomic, readonly) CGFloat majorRadius;
/// How far the contact radius may be off, in points.
@property (nonatomic, readonly) CGFloat majorRadiusTolerance;
/// The angle between a pen and the screen's surface; a right angle for a finger.
@property (nonatomic, readonly) CGFloat altitudeAngle;
/// The rotation of a pen around its own axis; 0 when it has none.
@property (nonatomic, readonly) CGFloat rollAngle;
/// The values still to be refined by later updates.
@property (nonatomic, readonly) UITouchProperties estimatedProperties;
/// The values for which an update is still on its way.
@property (nonatomic, readonly) UITouchProperties estimatedPropertiesExpectingUpdates;

/// The window the touch began in.
@property (nonatomic, readonly, nullable, strong) UIWindow *window;
/// The view the touch began in, found by hit testing; nil if it hit none.
@property (nonatomic, readonly, nullable, strong) UIView *view;
/// The touch's position in a view's coordinates, or the window's if nil.
- (CGPoint)locationInView:(nullable UIView *)view;
/// Where the touch was before its latest move, in a view's coordinates.
- (CGPoint)previousLocationInView:(nullable UIView *)view;

/// The gesture recognizers the touch is being delivered to, set when it began.
@property (nonatomic, readonly, copy) NSArray<UIGestureRecognizer *> *gestureRecognizers;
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
