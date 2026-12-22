#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKObjectType.h>
#import <HealthKit/HKWorkout.h>

@class HKHealthStore;
@class HKSeriesBuilder;
@class HKStatistics;
@class HKWorkoutConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), watchos(5.0))
@interface HKWorkoutBuilder : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy, nullable) HKDevice *device;
@property (readonly, copy, nullable) NSDate *startDate;
@property (readonly, copy, nullable) NSDate *endDate;
@property (readonly, copy) HKWorkoutConfiguration * _Nonnull workoutConfiguration;
@property (readonly, copy) NSDictionary<NSString *,id> * _Nonnull metadata;
@property (readonly, copy) NSArray<HKWorkoutEvent *> * _Nonnull workoutEvents;
@property (readonly, copy) NSArray<HKWorkoutActivity *> * _Nonnull workoutActivities API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), watchos(9.0));
@property (readonly, copy) NSDictionary<HKQuantityType *,HKStatistics *> * _Nonnull allStatistics API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), watchos(9.0));
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore configuration:(nonnull HKWorkoutConfiguration *)configuration device:(nullable HKDevice *)device;
- (void)beginCollectionWithStartDate:(nonnull NSDate *)startDate completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_name("beginCollection(at:)"))) __attribute__((swift_async_error(zero_argument, 1)));
- (void)addSamples:(nonnull NSArray<HKSample *> *)samples completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_name("addSamples(_:)"))) __attribute__((swift_async_error(zero_argument, 1)));
- (void)addWorkoutEvents:(nonnull NSArray<HKWorkoutEvent *> *)workoutEvents completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_name("addWorkoutEvents(_:)"))) __attribute__((swift_async_error(zero_argument, 1)));
- (void)addMetadata:(nonnull NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_name("addMetadata(_:)"))) __attribute__((swift_async_error(zero_argument, 1)));
- (void)addWorkoutActivity:(nonnull HKWorkoutActivity *)workoutActivity completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_async_name("addWorkoutActivity(_:)"))) __attribute__((swift_async_error(zero_argument, 1)));
- (void)updateActivityWithUUID:(nonnull NSUUID *)UUID endDate:(nonnull NSDate *)endDate completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("updateActivity(uuid:end:completion:)"))) __attribute__((swift_async_error(zero_argument, 1)));
- (void)updateActivityWithUUID:(nonnull NSUUID *)UUID addMedatata:(nonnull NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("updateActivity(uuid:adding:completion:)"))) __attribute__((swift_async_error(zero_argument, 1)));
- (void)endCollectionWithEndDate:(nonnull NSDate *)endDate completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_name("endCollection(at:)"))) __attribute__((swift_async_error(zero_argument, 1)));
- (void)finishWorkoutWithCompletion:(nonnull void (^)(HKWorkout * _Nullable_result __strong, NSError * _Nullable))completion;
- (void)discardWorkout;
- (NSTimeInterval)elapsedTimeAtDate:(nonnull NSDate *)date;
- (nullable HKStatistics *)statisticsForType:(nonnull HKQuantityType *)quantityType;
- (nullable __kindof HKSeriesBuilder *)seriesBuilderForType:(nonnull HKSeriesType *)seriesType;
@end

#ifdef __cplusplus
}
#endif
