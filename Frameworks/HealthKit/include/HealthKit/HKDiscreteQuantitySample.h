#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuantitySample.h>

@class HKQuantity;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0))
@interface HKDiscreteQuantitySample : HKQuantitySample
@property (readonly, copy) HKQuantity * _Nonnull minimumQuantity;
@property (readonly, copy) HKQuantity * _Nonnull averageQuantity;
@property (readonly, copy) HKQuantity * _Nonnull maximumQuantity;
@property (readonly, copy) HKQuantity * _Nonnull mostRecentQuantity;
@property (readonly, copy) NSDateInterval * _Nonnull mostRecentQuantityDateInterval;
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathMin API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathAverage API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathMax API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathMostRecent API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathMostRecentStartDate API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathMostRecentEndDate API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathMostRecentDuration API_AVAILABLE(ios(13.0), watchos(6.0), macCatalyst(13.0), macos(13.0));

#ifdef __cplusplus
}
#endif
