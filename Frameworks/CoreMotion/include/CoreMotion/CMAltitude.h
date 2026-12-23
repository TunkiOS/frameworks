#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMLogItem.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How much higher the device is than at first.
__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, visionos)
@interface CMAltitudeData : CMLogItem
/// Meters above where it was at first.
@property (readonly, nonatomic) NSNumber * _Nonnull relativeAltitude;
/// The pressure of the air in kilopascals.
@property (readonly, nonatomic) NSNumber * _Nonnull pressure;
@end

#ifdef __cplusplus
}
#endif
