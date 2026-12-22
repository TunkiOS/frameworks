// Placeholder bodies for what CoreMotion declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CoreMotion/CoreMotion.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"_LocationEssentials\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CoreMotion: %s is not implemented\n", name);
    abort();
}


@implementation CMAccelerometerData
- (CMAcceleration)acceleration { Stop(__func__); }
@end

@implementation CMAmbientPressureData
- (NSMeasurement<NSUnitPressure *> *)pressure { Stop(__func__); }
- (NSMeasurement<NSUnitTemperature *> *)temperature { Stop(__func__); }
@end

@implementation CMAttitude
- (double)roll { Stop(__func__); }
- (double)pitch { Stop(__func__); }
- (double)yaw { Stop(__func__); }
- (CMRotationMatrix)rotationMatrix { Stop(__func__); }
- (CMQuaternion)quaternion { Stop(__func__); }
- (void)multiplyByInverseOfAttitude:(nonnull CMAttitude *)attitude { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CMDeviceMotion
- (CMAttitude *)attitude { Stop(__func__); }
- (CMRotationRate)rotationRate { Stop(__func__); }
- (CMAcceleration)gravity { Stop(__func__); }
- (CMAcceleration)userAcceleration { Stop(__func__); }
- (CMCalibratedMagneticField)magneticField { Stop(__func__); }
- (double)heading { Stop(__func__); }
- (double)headingAccuracy { Stop(__func__); }
- (CMDeviceMotionSensorLocation)sensorLocation { Stop(__func__); }
@end

@implementation CMGyroData
- (CMRotationRate)rotationRate { Stop(__func__); }
@end

@implementation CMHeadphoneActivityManager
+ (CMAuthorizationStatus)authorizationStatus { Stop(__func__); }
- (BOOL)isActivityAvailable { Stop(__func__); }
- (BOOL)isActivityActive { Stop(__func__); }
- (BOOL)isStatusAvailable { Stop(__func__); }
- (BOOL)isStatusActive { Stop(__func__); }
- (void)startActivityUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMHeadphoneActivityHandler)handler { Stop(__func__); }
- (void)stopActivityUpdates { Stop(__func__); }
- (void)startStatusUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMHeadphoneActivityStatusHandler)handler { Stop(__func__); }
- (void)stopStatusUpdates { Stop(__func__); }
@end

@implementation CMHeadphoneMotionManager
+ (CMAuthorizationStatus)authorizationStatus { Stop(__func__); }
- (id<CMHeadphoneMotionManagerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<CMHeadphoneMotionManagerDelegate>)value { Stop(__func__); }
- (BOOL)isConnectionStatusActive { Stop(__func__); }
- (BOOL)isDeviceMotionAvailable { Stop(__func__); }
- (BOOL)isDeviceMotionActive { Stop(__func__); }
- (CMDeviceMotion *)deviceMotion { Stop(__func__); }
- (void)startDeviceMotionUpdates { Stop(__func__); }
- (void)startDeviceMotionUpdatesToQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMHeadphoneDeviceMotionHandler)handler { Stop(__func__); }
- (void)stopDeviceMotionUpdates { Stop(__func__); }
- (void)startConnectionStatusUpdates { Stop(__func__); }
- (void)stopConnectionStatusUpdates { Stop(__func__); }
@end

@implementation CMLogItem
- (NSTimeInterval)timestamp { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CMMagnetometerData
- (CMMagneticField)magneticField { Stop(__func__); }
@end

@implementation CMMotionActivity
- (CMMotionActivityConfidence)confidence { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (BOOL)unknown { Stop(__func__); }
- (BOOL)stationary { Stop(__func__); }
- (BOOL)walking { Stop(__func__); }
- (BOOL)running { Stop(__func__); }
- (BOOL)automotive { Stop(__func__); }
@end

@implementation CMOdometerData
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (CLLocationDistance)deltaDistance { Stop(__func__); }
- (CLLocationAccuracy)deltaDistanceAccuracy { Stop(__func__); }
- (CLLocationSpeed)speed { Stop(__func__); }
- (CLLocationSpeedAccuracy)speedAccuracy { Stop(__func__); }
- (NSDate *)gpsDate { Stop(__func__); }
- (CLLocationDistance)deltaAltitude { Stop(__func__); }
- (CLLocationAccuracy)verticalAccuracy { Stop(__func__); }
- (CMOdometerOriginDevice)originDevice { Stop(__func__); }
- (NSNumber *)slope { Stop(__func__); }
- (NSNumber *)maxAbsSlope { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CMPedometer
+ (BOOL)isStepCountingAvailable { Stop(__func__); }
+ (BOOL)isDistanceAvailable { Stop(__func__); }
+ (BOOL)isFloorCountingAvailable { Stop(__func__); }
+ (BOOL)isPaceAvailable { Stop(__func__); }
- (void)queryPedometerDataFromDate:(nonnull NSDate *)start toDate:(nonnull NSDate *)end withHandler:(nonnull CMPedometerHandler)handler { Stop(__func__); }
- (void)startPedometerUpdatesFromDate:(nonnull NSDate *)start withHandler:(nonnull CMPedometerHandler)handler { Stop(__func__); }
- (void)stopPedometerUpdates { Stop(__func__); }
@end

@implementation CMPedometerData
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (NSNumber *)numberOfSteps { Stop(__func__); }
- (NSNumber *)distance { Stop(__func__); }
- (NSNumber *)floorsAscended { Stop(__func__); }
- (NSNumber *)floorsDescended { Stop(__func__); }
- (NSNumber *)currentPace { Stop(__func__); }
- (NSNumber *)currentCadence { Stop(__func__); }
- (NSNumber *)averageActivePace { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CMPedometerEvent
- (NSDate *)date { Stop(__func__); }
- (CMPedometerEventType)type { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CMRecordedDeviceMotion
- (uint64_t)identifier { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
@end

@implementation CMRecordedRotationRateData
- (NSDate *)startDate { Stop(__func__); }
@end

@implementation CMRotationRateData
- (CMRotationRate)rotationRate { Stop(__func__); }
@end
