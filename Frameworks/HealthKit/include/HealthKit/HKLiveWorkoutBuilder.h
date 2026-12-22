#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKLiveWorkoutDataSource.h>
#import <HealthKit/HKLiveWorkoutZoneUpdate.h>
#import <HealthKit/HKObjectType.h>
#import <HealthKit/HKWorkoutBuilder.h>

@class HKLiveWorkoutBuilder;
@class HKWorkoutSession;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), watchos(5.0)) API_UNAVAILABLE(visionos)
@protocol HKLiveWorkoutBuilderDelegate <NSObject>
- (void)workoutBuilder:(nonnull HKLiveWorkoutBuilder *)workoutBuilder didCollectDataOfTypes:(nonnull NSSet<HKSampleType *> *)collectedTypes;
- (void)workoutBuilderDidCollectEvent:(nonnull HKLiveWorkoutBuilder *)workoutBuilder;
@optional
- (void)workoutBuilder:(nonnull HKLiveWorkoutBuilder *)workoutBuilder didBeginActivity:(nonnull HKWorkoutActivity *)workoutActivity API_AVAILABLE(ios(26.0), watchos(9.0)) API_UNAVAILABLE(visionos);
- (void)workoutBuilder:(nonnull HKLiveWorkoutBuilder *)workoutBuilder didEndActivity:(nonnull HKWorkoutActivity *)workoutActivity API_AVAILABLE(ios(26.0), watchos(9.0)) API_UNAVAILABLE(visionos);
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), watchos(5.0)) API_UNAVAILABLE(visionos)
@interface HKLiveWorkoutBuilder : HKWorkoutBuilder
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore configuration:(nonnull HKWorkoutConfiguration *)configuration device:(nullable HKDevice *)device __attribute__((unavailable));
@property (weak) id<HKLiveWorkoutBuilderDelegate> _Nullable delegate;
@property (readonly, weak) HKWorkoutSession * _Nullable workoutSession;
@property (assign) BOOL shouldCollectWorkoutEvents;
@property (strong, nullable) HKLiveWorkoutDataSource *dataSource;
@property (readonly, assign) NSTimeInterval elapsedTime;
@property (readonly, copy, nullable) HKWorkoutActivity *currentWorkoutActivity API_AVAILABLE(ios(26.0), watchos(9.0)) API_UNAVAILABLE(visionos);
@end

#ifdef __cplusplus
}
#endif
