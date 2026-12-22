#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKWorkoutBuilder.h>

@class HKWorkoutConfiguration;
@class HKQuantityType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), watchos(5.0)) API_UNAVAILABLE(visionos)
@interface HKLiveWorkoutDataSource : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy) NSSet<HKQuantityType *> * _Nonnull typesToCollect API_AVAILABLE(ios(26.0), watchos(5.0));
- (nonnull instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore workoutConfiguration:(nullable HKWorkoutConfiguration *)configuration __attribute__((objc_designated_initializer));
- (void)enableCollectionForType:(nonnull HKQuantityType *)quantityType predicate:(nullable NSPredicate *)predicate;
- (void)disableCollectionForType:(nonnull HKQuantityType *)quantityType;
@end

#ifdef __cplusplus
}
#endif
