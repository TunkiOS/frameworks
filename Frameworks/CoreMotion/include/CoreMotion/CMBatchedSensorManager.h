#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAccelerometer.h>
#import <CoreMotion/CMDeviceMotion.h>
#import <CoreMotion/CMAuthorization.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Gives measurements at a high rate, many at a time.
__attribute__((visibility("default"))) API_AVAILABLE(watchos(10.0)) API_UNAVAILABLE(tvos, macos)
@interface CMBatchedSensorManager : NSObject
/// Whether the user lets the program have this data.
@property (readonly, nonatomic, class) CMAuthorizationStatus authorizationStatus;
/// Whether the device can measure acceleration at a high rate.
@property (readonly, getter=isAccelerometerSupported, nonatomic, class) BOOL accelerometerSupported;
/// Whether acceleration is being measured.
@property (readonly, getter=isAccelerometerActive, nonatomic) BOOL accelerometerActive;
/// How often it is measured in a second.
@property (readonly, nonatomic) NSInteger accelerometerDataFrequency;
/// The latest measurements.
@property (readonly, nullable) NSArray<CMAccelerometerData *> *accelerometerBatch;
/// Starts to measure acceleration.
- (void)startAccelerometerUpdates;
/// Starts to measure acceleration, and calls a handler with each batch.
- (void)startAccelerometerUpdatesWithHandler:(nonnull void (^)(NSArray<CMAccelerometerData *> * _Nullable __strong, NSError * _Nullable))handler;
/// Stops measuring acceleration.
- (void)stopAccelerometerUpdates;
/// Whether the device can measure motion at a high rate.
@property (readonly, getter=isDeviceMotionSupported, nonatomic, class) BOOL deviceMotionSupported;
/// How often motion is measured in a second.
@property (readonly, nonatomic) NSInteger deviceMotionDataFrequency;
/// Whether motion is being measured.
@property (readonly, getter=isDeviceMotionActive, nonatomic) BOOL deviceMotionActive;
/// The latest motions.
@property (readonly, nullable) NSArray<CMDeviceMotion *> *deviceMotionBatch;
/// Starts to measure motion.
- (void)startDeviceMotionUpdates;
/// Starts to measure motion, and calls a handler with each batch.
- (void)startDeviceMotionUpdatesWithHandler:(nonnull void (^)(NSArray<CMDeviceMotion *> * _Nullable __strong, NSError * _Nullable))handler;
/// Stops measuring motion.
- (void)stopDeviceMotionUpdates;
@end

#ifdef __cplusplus
}
#endif
