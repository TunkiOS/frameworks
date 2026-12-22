#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKSeriesBuilder.h>

@class HKHealthStore;
@class HKDevice;
@class HKWorkout;
@class HKWorkoutRoute;
@class CLLocation;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0))
@interface HKWorkoutRouteBuilder : HKSeriesBuilder
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore device:(nullable HKDevice *)device;
- (void)insertRouteData:(nonnull NSArray<CLLocation *> *)routeData completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1)));
- (void)addMetadata:(nonnull NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1)));
- (void)finishRouteWithWorkout:(nonnull HKWorkout *)workout metadata:(nullable NSDictionary<NSString *,id> *)metadata completion:(nonnull void (^)(HKWorkoutRoute * _Nullable __strong, NSError * _Nullable))completion;
@end

#ifdef __cplusplus
}
#endif
