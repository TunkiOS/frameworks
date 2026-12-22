#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMLogItem.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, visionos)
@interface CMAltitudeData : CMLogItem
@property (readonly, nonatomic) NSNumber * _Nonnull relativeAltitude;
@property (readonly, nonatomic) NSNumber * _Nonnull pressure;
@end

#ifdef __cplusplus
}
#endif
