#pragma once
#include <os/availability.h>
#import <CoreMotion/CMAccelerometer.h>
#import <CoreMotion/CMAttitude.h>
#import <CoreMotion/CMGyro.h>
#import <CoreMotion/CMMagnetometer.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMDeviceMotionSensorLocation : NSInteger;
typedef enum CMDeviceMotionSensorLocation CMDeviceMotionSensorLocation;

/// Where the sensors are.
enum __attribute__((swift_name("CMDeviceMotion.SensorLocation"))) CMDeviceMotionSensorLocation : NSInteger {
    /// In the device.
    CMDeviceMotionSensorLocationDefault,
    /// In the left ear.
    CMDeviceMotionSensorLocationHeadphoneLeft,
    /// In the right ear.
    CMDeviceMotionSensorLocationHeadphoneRight
};
enum __attribute__((enum_extensibility(open))) CMMagneticFieldCalibrationAccuracy : int;
typedef enum CMMagneticFieldCalibrationAccuracy CMMagneticFieldCalibrationAccuracy;

/// How good the measured field is.
enum CMMagneticFieldCalibrationAccuracy : int {
    /// Not at all.
    CMMagneticFieldCalibrationAccuracyUncalibrated = -1,
    /// Not very good.
    CMMagneticFieldCalibrationAccuracyLow,
    /// Good.
    CMMagneticFieldCalibrationAccuracyMedium,
    /// Very good.
    CMMagneticFieldCalibrationAccuracyHigh
};

/// A magnetic field without that of the device itself.
typedef struct {
    /// The field.
    CMMagneticField field;
    /// How good it is.
    CMMagneticFieldCalibrationAccuracy accuracy;
} CMCalibratedMagneticField;

/// How a device moves, worked out from all of its sensors.
__attribute__((visibility("default"))) API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(tvos)
@interface CMDeviceMotion : CMLogItem {
@private
    id _internal;
}
/// How it is turned.
@property (readonly, nonatomic) CMAttitude * _Nonnull attitude;
/// How fast it turns.
@property (readonly, nonatomic) CMRotationRate rotationRate;
/// The part of the acceleration that is the earth's.
@property (readonly, nonatomic) CMAcceleration gravity;
/// The part of the acceleration that is the user's.
@property (readonly, nonatomic) CMAcceleration userAcceleration;
/// The magnetic field around it.
@property (readonly, nonatomic) CMCalibratedMagneticField magneticField API_AVAILABLE(ios(5.0));
/// The direction in degrees from north, or -1 if it isn't known.
@property (readonly, nonatomic) double heading API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(visionos);
/// How far the direction may be off, in degrees.
@property (readonly, nonatomic) double headingAccuracy API_AVAILABLE(ios(27.0));
/// Where the sensors are.
@property (readonly, nonatomic) CMDeviceMotionSensorLocation sensorLocation API_AVAILABLE(ios(14.0));
@end

#ifdef __cplusplus
}
#endif
