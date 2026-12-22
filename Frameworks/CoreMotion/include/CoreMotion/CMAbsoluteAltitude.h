#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMLogItem.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How high the device is.
__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(macos, tvos)
@interface CMAbsoluteAltitudeData : CMLogItem
/// Meters above sea level.
@property (readonly, nonatomic) double altitude;
/// How far the altitude may be off, in meters.
@property (readonly, nonatomic) double accuracy;
/// How small a change can be noticed, in meters.
@property (readonly, nonatomic) double precision;
@end

#ifdef __cplusplus
}
#endif
