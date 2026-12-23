#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// An acceleration along one axis, in multiples of gravity.
typedef double UIAccelerationValue API_OBSOLETED("UIAcceleration has been replaced by the CoreMotion framework", ios(2.0, 13.0, 27.0), tvos(9.0, 13.0, 27.0)) API_UNAVAILABLE(watchos, visionos);

@protocol UIAccelerometerDelegate;

/// One reading of the accelerometer, in the device's axes: x toward the
/// right of the portrait screen, y toward its top, z out of it.
API_OBSOLETED("UIAcceleration has been replaced by the CoreMotion framework", ios(2.0, 5.0, 27.0)) API_UNAVAILABLE(tvos, watchos, visionos) NS_SWIFT_UI_ACTOR
@interface UIAcceleration : NSObject
/// When the reading was taken, in seconds since the system started.
@property (nonatomic, readonly) NSTimeInterval timestamp;
/// The acceleration along x.
@property (nonatomic, readonly) UIAccelerationValue x;
/// The acceleration along y.
@property (nonatomic, readonly) UIAccelerationValue y;
/// The acceleration along z.
@property (nonatomic, readonly) UIAccelerationValue z;
@end

/// The device's accelerometer, as older programs read it. There is no
/// accelerometer here, so its delegate hears of a device held still and
/// upright in the interface's orientation.
API_OBSOLETED("UIAcceleration has been replaced by the CoreMotion framework", ios(2.0, 5.0, 27.0)) API_UNAVAILABLE(tvos, watchos, visionos) NS_SWIFT_UI_ACTOR
@interface UIAccelerometer : NSObject
/// The one accelerometer.
+ (UIAccelerometer *)sharedAccelerometer;
/// Seconds between readings, as set; readings come no more often than a
/// hundred times a second and no less than once a second.
@property (nonatomic) NSTimeInterval updateInterval;
/// The object told of each reading; not retained.
@property (nullable, nonatomic, weak) id<UIAccelerometerDelegate> delegate;
@end

/// What the accelerometer tells of its readings.
API_OBSOLETED("UIAcceleration has been replaced by the CoreMotion framework", ios(2.0, 13.0, 27.0)) API_UNAVAILABLE(tvos, watchos, visionos) NS_SWIFT_UI_ACTOR
@protocol UIAccelerometerDelegate <NSObject>
@optional
/// Called on the main queue with each reading.
- (void)accelerometer:(UIAccelerometer *)accelerometer didAccelerate:(UIAcceleration *)acceleration API_DEPRECATED("", ios(2.0, 5.0)) API_UNAVAILABLE(tvos, visionos, watchos);
@end

NS_ASSUME_NONNULL_END
