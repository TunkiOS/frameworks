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

__attribute__((visibility("default"))) API_AVAILABLE(watchos(10.0)) API_UNAVAILABLE(tvos, macos)
@interface CMBatchedSensorManager : NSObject
@property (readonly, nonatomic, class) CMAuthorizationStatus authorizationStatus;
@property (readonly, getter=isAccelerometerSupported, nonatomic, class) BOOL accelerometerSupported;
@property (readonly, getter=isAccelerometerActive, nonatomic) BOOL accelerometerActive;
@property (readonly, nonatomic) NSInteger accelerometerDataFrequency;
@property (readonly, nullable) NSArray<CMAccelerometerData *> *accelerometerBatch;
- (void)startAccelerometerUpdates;
- (void)startAccelerometerUpdatesWithHandler:(nonnull void (^)(NSArray<CMAccelerometerData *> * _Nullable __strong, NSError * _Nullable))handler;
- (void)stopAccelerometerUpdates;
@property (readonly, getter=isDeviceMotionSupported, nonatomic, class) BOOL deviceMotionSupported;
@property (readonly, nonatomic) NSInteger deviceMotionDataFrequency;
@property (readonly, getter=isDeviceMotionActive, nonatomic) BOOL deviceMotionActive;
@property (readonly, nullable) NSArray<CMDeviceMotion *> *deviceMotionBatch;
- (void)startDeviceMotionUpdates;
- (void)startDeviceMotionUpdatesWithHandler:(nonnull void (^)(NSArray<CMDeviceMotion *> * _Nullable __strong, NSError * _Nullable))handler;
- (void)stopDeviceMotionUpdates;
@end

#ifdef __cplusplus
}
#endif
