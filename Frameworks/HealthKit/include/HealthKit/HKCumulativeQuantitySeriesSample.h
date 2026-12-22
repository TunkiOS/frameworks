#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKCumulativeQuantitySample.h>
#import <HealthKit/HKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", ios(12.0, 13.0), watchos(5.0, 6.0))
@interface HKCumulativeQuantitySeriesSample : HKCumulativeQuantitySample
@property (readonly, copy) HKQuantity * _Nonnull sum;
@end

#ifdef __cplusplus
}
#endif
