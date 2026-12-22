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

typedef void (^CMAccelerometerHandler)(CMAccelerometerData * _Nullable __strong, NSError * _Nullable) API_UNAVAILABLE(tvos);
typedef void (^CMGyroHandler)(CMGyroData * _Nullable __strong, NSError * _Nullable) API_UNAVAILABLE(tvos);
typedef void (^CMDeviceMotionHandler)(CMDeviceMotion * _Nullable __strong, NSError * _Nullable) API_UNAVAILABLE(tvos);
typedef void (^CMMagnetometerHandler)(CMMagnetometerData * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos, visionos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(macos)
@interface CMMotionManager : NSObject {
@private
    id _internal;
}
@property (readonly, nonatomic, class) CMAuthorizationStatus authorizationStatus API_AVAILABLE(ios(27.2), watchos(27.2), visionos(27.2)) API_UNAVAILABLE(macos, tvos);
@property (assign, nonatomic) NSTimeInterval accelerometerUpdateInterval API_UNAVAILABLE(tvos);
@property (readonly, getter=isAccelerometerAvailable, nonatomic) BOOL accelerometerAvailable API_UNAVAILABLE(tvos);
@property (readonly, getter=isAccelerometerActive, nonatomic) BOOL accelerometerActive API_UNAVAILABLE(tvos);
@property (readonly, nullable) CMAccelerometerData *accelerometerData API_UNAVAILABLE(tvos);
- (void)startAccelerometerUpdates API_UNAVAILABLE(tvos);
- (void)startAccelerometerUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMAccelerometerHandler)handler API_UNAVAILABLE(tvos);
- (void)stopAccelerometerUpdates API_UNAVAILABLE(tvos);
@property (assign, nonatomic) NSTimeInterval gyroUpdateInterval API_UNAVAILABLE(tvos);
@property (readonly, getter=isGyroAvailable, nonatomic) BOOL gyroAvailable API_UNAVAILABLE(tvos);
@property (readonly, getter=isGyroActive, nonatomic) BOOL gyroActive API_UNAVAILABLE(tvos);
@property (readonly, nullable) CMGyroData *gyroData API_UNAVAILABLE(tvos);
- (void)startGyroUpdates API_UNAVAILABLE(tvos);
- (void)startGyroUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMGyroHandler)handler API_UNAVAILABLE(tvos);
- (void)stopGyroUpdates API_UNAVAILABLE(tvos);
@property (assign, nonatomic) NSTimeInterval magnetometerUpdateInterval API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, getter=isMagnetometerAvailable, nonatomic) BOOL magnetometerAvailable API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, getter=isMagnetometerActive, nonatomic) BOOL magnetometerActive API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (readonly, nullable) CMMagnetometerData *magnetometerData API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
- (void)startMagnetometerUpdates __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
- (void)startMagnetometerUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMMagnetometerHandler)handler __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
- (void)stopMagnetometerUpdates __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos, visionos);
@property (assign, nonatomic) NSTimeInterval deviceMotionUpdateInterval API_UNAVAILABLE(tvos);
+ (CMAttitudeReferenceFrame)availableAttitudeReferenceFrames __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos);
@property (readonly, nonatomic) CMAttitudeReferenceFrame attitudeReferenceFrame API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);
@property (retain, nonatomic, nullable) id<CMBodyIdentifiable> deviceMotionBody API_AVAILABLE(ios(27.0), watchos(27.0), visionos(27.0)) API_UNAVAILABLE(macos, tvos);
@property (readonly, getter=isDeviceMotionAvailable, nonatomic) BOOL deviceMotionAvailable API_UNAVAILABLE(tvos);
@property (readonly, getter=isDeviceMotionActive, nonatomic) BOOL deviceMotionActive API_UNAVAILABLE(tvos);
@property (readonly, nullable) CMDeviceMotion *deviceMotion API_UNAVAILABLE(tvos);
- (void)startDeviceMotionUpdates API_UNAVAILABLE(tvos);
- (void)startDeviceMotionUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMDeviceMotionHandler)handler API_UNAVAILABLE(tvos);
- (void)startDeviceMotionUpdatesUsingReferenceFrame:(CMAttitudeReferenceFrame)referenceFrame __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos);
- (void)startDeviceMotionUpdatesUsingReferenceFrame:(CMAttitudeReferenceFrame)referenceFrame toQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMDeviceMotionHandler)handler __attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos);
- (void)stopDeviceMotionUpdates API_UNAVAILABLE(tvos);
@property (assign, nonatomic) BOOL showsDeviceMovementDisplay API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(macos, tvos);
@end

#ifdef __cplusplus
}
#endif
