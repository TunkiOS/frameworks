#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>

@class HKQuantity;
@class HKQuantitySample;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0))
@interface HKQuantitySeriesSampleQuery : HKQuery
@property (assign, nonatomic) BOOL includeSample API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(13.0), watchos(6.0));
@property (assign, nonatomic) BOOL orderByQuantitySampleStartDate API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(13.0), watchos(6.0));
- (nonnull instancetype)initWithQuantityType:(nonnull HKQuantityType *)quantityType predicate:(nullable NSPredicate *)predicate quantityHandler:(nonnull void (^)(HKQuantitySeriesSampleQuery * _Nonnull __strong, HKQuantity * _Nullable __strong, NSDateInterval * _Nullable __strong, __kindof HKQuantitySample * _Nullable __strong, BOOL, NSError * _Nullable))quantityHandler API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
- (nonnull instancetype)initWithSample:(nonnull HKQuantitySample *)quantitySample quantityHandler:(nonnull void (^)(HKQuantitySeriesSampleQuery * _Nonnull __strong, HKQuantity * _Nullable __strong, NSDate * _Nullable __strong, BOOL, NSError * _Nullable))quantityHandler API_DEPRECATED("No longer supported.", ios(12.0, 13.0), watchos(5.0, 6.0));
@end

#ifdef __cplusplus
}
#endif
