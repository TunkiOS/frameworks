#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKSample.h>
#import <HealthKit/HKWorkoutActivityType.h>

@class HKQuantity;
@class HKQuantityType;
@class HKStatistics;
@class HKWorkoutActivity;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKWorkoutEventType : NSInteger;
typedef enum HKWorkoutEventType HKWorkoutEventType;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKWorkoutEventType : NSInteger {
    HKWorkoutEventTypePause = 1,
    HKWorkoutEventTypeResume,
    HKWorkoutEventTypeLap API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0)),
    HKWorkoutEventTypeMarker API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0)),
    HKWorkoutEventTypeMotionPaused API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0)),
    HKWorkoutEventTypeMotionResumed API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0)),
    HKWorkoutEventTypeSegment API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0)),
    HKWorkoutEventTypePauseOrResumeRequest API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0))
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKWorkoutEvent : NSObject <NSSecureCoding, NSCopying>
@property (readonly, assign) HKWorkoutEventType type;
@property (readonly, copy) NSDate * _Nonnull date API_DEPRECATED("No longer supported.", ios(8.0, 11.0), watchos(2.0, 4.0));
@property (readonly, copy) NSDateInterval * _Nonnull dateInterval API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(13.0), watchos(4.0));
@property (readonly, copy, nullable) NSDictionary<NSString *,id> *metadata API_AVAILABLE(ios(10.0), macCatalyst(13.0), macos(13.0), watchos(3.0));
+ (nonnull instancetype)workoutEventWithType:(HKWorkoutEventType)type date:(nonnull NSDate *)date API_DEPRECATED("No longer supported.", ios(8.0, 11.0), watchos(2.0, 4.0));
+ (nonnull instancetype)workoutEventWithType:(HKWorkoutEventType)type date:(nonnull NSDate *)date metadata:(nonnull NSDictionary<NSString *,id> *)metadata API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.0, 4.0));
+ (nonnull instancetype)workoutEventWithType:(HKWorkoutEventType)type dateInterval:(nonnull NSDateInterval *)dateInterval metadata:(nullable NSDictionary<NSString *,id> *)metadata API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0));
- (nonnull instancetype)init __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKWorkout : HKSample
@property (readonly, assign) HKWorkoutActivityType workoutActivityType;
@property (readonly, copy, nullable) NSArray<HKWorkoutEvent *> *workoutEvents;
@property (readonly, copy) NSArray<HKWorkoutActivity *> * _Nonnull workoutActivities API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), watchos(9.0));
@property (readonly, assign) NSTimeInterval duration;
@property (readonly, strong, nullable) HKQuantity *totalEnergyBurned API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macCatalyst(13.0, 18.0), macos(13.0, 15.0), watchos(2.0, 11.0));
@property (readonly, strong, nullable) HKQuantity *totalDistance API_DEPRECATED("No longer supported.", ios(8.0, 100000.0), macCatalyst(13.0, 100000.0), macos(13.0, 100000.0), watchos(2.0, 100000.0));
@property (readonly, strong, nullable) HKQuantity *totalSwimmingStrokeCount API_DEPRECATED("No longer supported.", ios(10.0, 18.0), macCatalyst(13.0, 18.0), macos(13.0, 15.0), watchos(3.0, 11.0));
@property (readonly, strong, nullable) HKQuantity *totalFlightsClimbed API_DEPRECATED("No longer supported.", ios(11.0, 18.0), macCatalyst(13.0, 18.0), macos(13.0, 15.0), watchos(4.0, 11.0));
@property (readonly, copy) NSDictionary<HKQuantityType *,HKStatistics *> * _Nonnull allStatistics API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), watchos(9.0));
- (nullable HKStatistics *)statisticsForType:(nonnull HKQuantityType *)quantityType API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(2.0, 10.0), macCatalyst(13.0, 16.0), macos(13.0, 14.0));
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate workoutEvents:(nullable NSArray<HKWorkoutEvent *> *)workoutEvents totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance metadata:(nullable NSDictionary<NSString *,id> *)metadata API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(2.0, 10.0), macCatalyst(13.0, 16.0), macos(13.0, 14.0));
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate workoutEvents:(nullable NSArray<HKWorkoutEvent *> *)workoutEvents totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata API_DEPRECATED("No longer supported.", ios(9.0, 17.0), watchos(2.0, 10.0), macCatalyst(13.0, 16.0), macos(13.0, 14.0));
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate duration:(NSTimeInterval)duration totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance metadata:(nullable NSDictionary<NSString *,id> *)metadata API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(2.0, 10.0), macCatalyst(13.0, 16.0), macos(13.0, 14.0));
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate duration:(NSTimeInterval)duration totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata API_DEPRECATED("No longer supported.", ios(9.0, 17.0), watchos(2.0, 10.0), macCatalyst(13.0, 16.0), macos(13.0, 14.0));
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate workoutEvents:(nullable NSArray<HKWorkoutEvent *> *)workoutEvents totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance totalSwimmingStrokeCount:(nullable HKQuantity *)totalSwimmingStrokeCount device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata API_DEPRECATED("No longer supported.", ios(10.0, 17.0), watchos(3.0, 10.0), macCatalyst(13.0, 16.0), macos(13.0, 14.0));
+ (nonnull instancetype)workoutWithActivityType:(HKWorkoutActivityType)workoutActivityType startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate workoutEvents:(nullable NSArray<HKWorkoutEvent *> *)workoutEvents totalEnergyBurned:(nullable HKQuantity *)totalEnergyBurned totalDistance:(nullable HKQuantity *)totalDistance totalFlightsClimbed:(nullable HKQuantity *)totalFlightsClimbed device:(nullable HKDevice *)device metadata:(nullable NSDictionary<NSString *,id> *)metadata API_DEPRECATED("No longer supported.", ios(11.0, 17.0), watchos(4.0, 10.0), macCatalyst(13.0, 16.0), macos(13.0, 14.0));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutDuration API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutTotalDistance API_DEPRECATED("No longer supported.", ios(8.0, 100000), watchos(2.0, 100000), macCatalyst(13.0, 100000), macos(13.0, 100000));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutTotalEnergyBurned API_DEPRECATED("No longer supported.", ios(8.0, 18.0), watchos(2.0, 11.0), macCatalyst(13.0, 18.0), macos(13.0, 15.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutType API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutTotalSwimmingStrokeCount API_DEPRECATED("No longer supported.", ios(10.0, 18.0), watchos(3.0, 11.0), macCatalyst(13.0, 18.0), macos(13.0, 15.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutTotalFlightsClimbed API_DEPRECATED("No longer supported.", ios(11.0, 18.0), watchos(4.0, 11.0), macCatalyst(13.0, 18.0), macos(13.0, 15.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutSumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutMinimumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutMaximumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutAverageQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathWorkoutActivity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKWorkoutSortIdentifierDuration API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKWorkoutSortIdentifierTotalDistance API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKWorkoutSortIdentifierTotalEnergyBurned API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKWorkoutSortIdentifierTotalSwimmingStrokeCount API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKWorkoutSortIdentifierTotalFlightsClimbed API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0));

#ifdef __cplusplus
}
#endif
