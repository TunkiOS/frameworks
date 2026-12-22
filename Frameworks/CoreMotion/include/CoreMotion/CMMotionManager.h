#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAccelerometer.h>
#import <CoreMotion/CMGyro.h>
#import <CoreMotion/CMDeviceMotion.h>
#import <CoreMotion/CMMagnetometer.h>
#import <CoreMotion/CMBody.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>

/// Gets what the accelerometer measured.
typedef void (^CMAccelerometerHandler)(CMAccelerometerData * _Nullable __strong, NSError * _Nullable) API_UNAVAILABLE(tvos);
/// Gets what the gyroscope measured.
typedef void (^CMGyroHandler)(CMGyroData * _Nullable __strong, NSError * _Nullable) API_UNAVAILABLE(tvos);
/// Gets how the device moves.
typedef void (^CMDeviceMotionHandler)(CMDeviceMotion * _Nullable __strong, NSError * _Nullable) API_UNAVAILABLE(tvos);
/// Gets what the magnetometer measured.
typedef void (^CMMagnetometerHandler)(CMMagnetometerData * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos, visionos);

#ifdef __cplusplus
extern "C" {
#endif

/// Measures how the device moves. A program needs only one.
__attribute__((visibility("default"))) API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(macos)
@interface CMMotionManager : NSObject {
@private
    id _internal;
}
/// Whether the user lets the program have this data.
@property (readonly, nonatomic, class) CMAuthorizationStatus authorizationStatus API_AVAILABLE(ios(27.2), watchos(27.2), visionos(27.2)) API_UNAVAILABLE(macos, tvos);
/// How many seconds are between two accelerations.
@property (assign, nonatomic) NSTimeInterval accelerometerUpdateInterval API_UNAVAILABLE(tvos);
/// Whether there is an accelerometer.
@property (readonly, getter=isAccelerometerAvailable, nonatomic) BOOL accelerometerAvailable API_UNAVAILABLE(tvos);
/// Whether acceleration is being measured.
@property (readonly, getter=isAccelerometerActive, nonatomic) BOOL accelerometerActive API_UNAVAILABLE(tvos);
/// The latest acceleration.
@property (readonly, nullable) CMAccelerometerData *accelerometerData API_UNAVAILABLE(tvos);
/// Starts to measure acceleration.
- (void)startAccelerometerUpdates API_UNAVAILABLE(tvos);
/// Starts to measure acceleration, and calls a handler each time.
- (void)startAccelerometerUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMAccelerometerHandler)handler API_UNAVAILABLE(tvos);
/// Stops measuring acceleration.
- (void)stopAccelerometerUpdates API_UNAVAILABLE(tvos);
/// How many seconds are between two rotation rates.
@property (assign, nonatomic) NSTimeInterval gyroUpdateInterval API_UNAVAILABLE(tvos);
/// Whether there is a gyroscope.
@property (readonly, getter=isGyroAvailable, nonatomic) BOOL gyroAvailable API_UNAVAILABLE(tvos);
/// Whether rotation is being measured.
@property (readonly, getter=isGyroActive, nonatomic) BOOL gyroActive API_UNAVAILABLE(tvos);
/// The latest rotation rate.
@property (readonly, nullable) CMGyroData *gyroData API_UNAVAILABLE(tvos);
/// Starts to measure rotation.
- (void)startGyroUpdates API_UNAVAILABLE(tvos);
/// Starts to measure rotation, and calls a handler each time.
- (void)startGyroUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMGyroHandler)handler API_UNAVAILABLE(tvos);
/// Stops measuring rotation.
- (void)stopGyroUpdates API_UNAVAILABLE(tvos);
/// How many seconds are between two magnetic fields.
@property (assign, nonatomic) NSTimeInterval magnetometerUpdateInterval API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
/// Whether there is a magnetometer.
@property (readonly, getter=isMagnetometerAvailable, nonatomic) BOOL magnetometerAvailable API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
/// Whether the magnetic field is being measured.
@property (readonly, getter=isMagnetometerActive, nonatomic) BOOL magnetometerActive API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
/// The latest magnetic field.
@property (readonly, nullable) CMMagnetometerData *magnetometerData API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
/// Starts to measure the magnetic field.
- (void)startMagnetometerUpdates __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
/// Starts to measure the magnetic field, and calls a handler each time.
- (void)startMagnetometerUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMMagnetometerHandler)handler __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
/// Stops measuring the magnetic field.
- (void)stopMagnetometerUpdates __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
/// How many seconds are between two motions.
@property (assign, nonatomic) NSTimeInterval deviceMotionUpdateInterval API_UNAVAILABLE(tvos);
/// What the attitude can be measured from here.
+ (CMAttitudeReferenceFrame)availableAttitudeReferenceFrames __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos);
/// What the attitude is measured from now.
@property (readonly, nonatomic) CMAttitudeReferenceFrame attitudeReferenceFrame API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);
/// The body whose motion is measured.
@property (retain, nonatomic, nullable) id<CMBodyIdentifiable> deviceMotionBody API_AVAILABLE(ios(27.0), watchos(27.0), visionos(27.0)) API_UNAVAILABLE(macos, tvos);
/// Whether motion can be measured.
@property (readonly, getter=isDeviceMotionAvailable, nonatomic) BOOL deviceMotionAvailable API_UNAVAILABLE(tvos);
/// Whether motion is being measured.
@property (readonly, getter=isDeviceMotionActive, nonatomic) BOOL deviceMotionActive API_UNAVAILABLE(tvos);
/// The latest motion.
@property (readonly, nullable) CMDeviceMotion *deviceMotion API_UNAVAILABLE(tvos);
/// Starts to measure motion.
- (void)startDeviceMotionUpdates API_UNAVAILABLE(tvos);
/// Starts to measure motion, and calls a handler each time.
- (void)startDeviceMotionUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMDeviceMotionHandler)handler API_UNAVAILABLE(tvos);
/// Starts to measure motion from a frame.
- (void)startDeviceMotionUpdatesUsingReferenceFrame:(CMAttitudeReferenceFrame)referenceFrame __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos);
/// Starts to measure motion from a frame, and calls a handler each time.
- (void)startDeviceMotionUpdatesUsingReferenceFrame:(CMAttitudeReferenceFrame)referenceFrame toQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMDeviceMotionHandler)handler __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos);
/// Stops measuring motion.
- (void)stopDeviceMotionUpdates API_UNAVAILABLE(tvos);
/// Whether the user is asked to move the device if the magnetometer needs that.
@property (assign, nonatomic) BOOL showsDeviceMovementDisplay API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos);
@end

#ifdef __cplusplus
}
#endif
