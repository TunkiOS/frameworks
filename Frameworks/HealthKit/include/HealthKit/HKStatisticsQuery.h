#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>
#import <HealthKit/HKStatistics.h>

@class HKStatistics;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKStatisticsQuery : HKQuery
- (nonnull instancetype)initWithQuantityType:(nonnull HKQuantityType *)quantityType quantitySamplePredicate:(nullable NSPredicate *)quantitySamplePredicate options:(HKStatisticsOptions)options completionHandler:(nonnull void (^)(HKStatisticsQuery * _Nonnull __strong, HKStatistics * _Nullable __strong, NSError * _Nullable))handler;
@end

#ifdef __cplusplus
}
#endif
