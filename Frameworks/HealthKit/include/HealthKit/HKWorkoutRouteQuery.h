#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>

@class HKWorkoutRoute;
@class CLLocation;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), watchos(4.0), macCatalyst(13.0), macos(13.0))
@interface HKWorkoutRouteQuery : HKQuery
- (nonnull instancetype)initWithRoute:(nonnull HKWorkoutRoute *)workoutRoute dataHandler:(nonnull void (^)(HKWorkoutRouteQuery * _Nonnull __strong, NSArray<CLLocation *> * _Nullable __strong, BOOL, NSError * _Nullable))dataHandler;
- (nonnull instancetype)initWithRoute:(nonnull HKWorkoutRoute *)workoutRoute dateInterval:(nonnull NSDateInterval *)dateInterval dataHandler:(nonnull void (^)(HKWorkoutRouteQuery * _Nonnull __strong, NSArray<CLLocation *> * _Nullable __strong, BOOL, NSError * _Nullable))dataHandler API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0));
@end

#ifdef __cplusplus
}
#endif
