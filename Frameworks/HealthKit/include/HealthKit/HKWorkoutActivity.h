#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKQuantityType;
@class HKStatistics;
@class HKWorkoutConfiguration;
@class HKWorkoutEvent;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0))
@interface HKWorkoutActivity : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy) NSUUID * _Nonnull UUID;
@property (readonly, copy) HKWorkoutConfiguration * _Nonnull workoutConfiguration;
@property (readonly, copy) NSDate * _Nonnull startDate;
@property (readonly, copy, nullable) NSDate *endDate;
@property (readonly, copy, nullable) NSDictionary<NSString *,id> *metadata;
@property (readonly, assign) NSTimeInterval duration;
@property (readonly, copy) NSArray<HKWorkoutEvent *> * _Nonnull workoutEvents;
@property (readonly, copy) NSDictionary<HKQuantityType *,HKStatistics *> * _Nonnull allStatistics API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), watchos(9.0));
- (nullable HKStatistics *)statisticsForType:(nonnull HKQuantityType *)quantityType;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithWorkoutConfiguration:(nonnull HKWorkoutConfiguration *)workoutConfiguration startDate:(nonnull NSDate *)startDate endDate:(nullable NSDate *)endDate metadata:(nullable NSDictionary<NSString *,id> *)metadata;
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutActivityType API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutActivityDuration API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutActivityStartDate API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutActivityEndDate API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutActivitySumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutActivityMinimumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutActivityMaximumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutActivityAverageQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));

#ifdef __cplusplus
}
#endif
