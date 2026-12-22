#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMLogItem.h>
#import <CoreMotion/CMAvailability.h>

/// An acceleration as parts of the earth's gravity.
typedef struct {
    /// Along the x axis.
    double x;
    /// Along the y axis.
    double y;
    /// Along the z axis.
    double z;
} CMAcceleration;

#ifdef __cplusplus
extern "C" {
#endif

/// What the accelerometer measured.
__attribute__((visibility("default"))) API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(tvos)
@interface CMAccelerometerData : CMLogItem {
@private
    id _internal;
}
/// The acceleration, with gravity in it.
@property (readonly, nonatomic) CMAcceleration acceleration;
@end

#ifdef __cplusplus
}
#endif
