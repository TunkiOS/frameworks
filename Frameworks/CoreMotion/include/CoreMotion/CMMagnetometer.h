#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMLogItem.h>
#import <CoreMotion/CMAvailability.h>

/// A magnetic field in microteslas.
typedef struct {
    /// Along the x axis.
    double x;
    /// Along the y axis.
    double y;
    /// Along the z axis.
    double z;
} CMMagneticField;

#ifdef __cplusplus
extern "C" {
#endif

/// What the magnetometer measured.
__attribute__((visibility("default"))) API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(visionos)
@interface CMMagnetometerData : CMLogItem {
@private
    id _internal;
}
/// The field, with that of the device itself.
@property (readonly, nonatomic) CMMagneticField magneticField;
@end

#ifdef __cplusplus
}
#endif
