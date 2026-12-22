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

enum __attribute__((swift_name("CMDeviceMotion.SensorLocation"))) CMDeviceMotionSensorLocation : NSInteger {
    CMDeviceMotionSensorLocationDefault,
    CMDeviceMotionSensorLocationHeadphoneLeft,
    CMDeviceMotionSensorLocationHeadphoneRight
};
enum __attribute__((enum_extensibility(open))) CMMagneticFieldCalibrationAccuracy : int;
typedef enum CMMagneticFieldCalibrationAccuracy CMMagneticFieldCalibrationAccuracy;

enum CMMagneticFieldCalibrationAccuracy : int {
    CMMagneticFieldCalibrationAccuracyUncalibrated = -1,
    CMMagneticFieldCalibrationAccuracyLow,
    CMMagneticFieldCalibrationAccuracyMedium,
    CMMagneticFieldCalibrationAccuracyHigh
};

typedef struct {
    CMMagneticField field;
    CMMagneticFieldCalibrationAccuracy accuracy;
} CMCalibratedMagneticField;

__attribute__((visibility("default"))) API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(tvos)
@interface CMDeviceMotion : CMLogItem {
@private
    id _internal;
}
@property (readonly, nonatomic) CMAttitude * _Nonnull attitude;
@property (readonly, nonatomic) CMRotationRate rotationRate;
@property (readonly, nonatomic) CMAcceleration gravity;
@property (readonly, nonatomic) CMAcceleration userAcceleration;
@property (readonly, nonatomic) CMCalibratedMagneticField magneticField API_AVAILABLE(ios(5.0));
@property (readonly, nonatomic) double heading API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(visionos);
@property (readonly, nonatomic) double headingAccuracy API_AVAILABLE(ios(27.0));
@property (readonly, nonatomic) CMDeviceMotionSensorLocation sensorLocation API_AVAILABLE(ios(14.0));
@end

#ifdef __cplusplus
}
#endif
