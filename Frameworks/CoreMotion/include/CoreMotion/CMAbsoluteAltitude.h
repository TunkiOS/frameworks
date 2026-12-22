#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMLogItem.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(macos, tvos)
@interface CMAbsoluteAltitudeData : CMLogItem
@property (readonly, nonatomic) double altitude;
@property (readonly, nonatomic) double accuracy;
@property (readonly, nonatomic) double precision;
@end

#ifdef __cplusplus
}
#endif
