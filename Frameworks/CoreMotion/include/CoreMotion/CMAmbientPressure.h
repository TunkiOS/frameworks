#pragma once
#include <os/availability.h>
#import <CoreMotion/CMLogItem.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0))
@interface CMAmbientPressureData : CMLogItem
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitPressure *> * _Nonnull pressure;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitTemperature *> * _Nonnull temperature;
@end

#ifdef __cplusplus
}
#endif
