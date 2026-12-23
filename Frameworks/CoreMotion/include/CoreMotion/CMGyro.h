#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMLogItem.h>
#import <CoreMotion/CMAvailability.h>

/// How fast something turns, in radians a second.
typedef struct {
    /// Around the x axis.
    double x;
    /// Around the y axis.
    double y;
    /// Around the z axis.
    double z;
} CMRotationRate;

#ifdef __cplusplus
extern "C" {
#endif

/// What the gyroscope measured.
__attribute__((visibility("default"))) API_AVAILABLE(ios(4.0))
@interface CMGyroData : CMLogItem {
@private
    id _internal;
}
/// How fast the device turned.
@property (readonly, nonatomic) CMRotationRate rotationRate;
@end

#ifdef __cplusplus
}
#endif
