#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKQuery.h>
#import <HealthKit/HKQueryAnchor.h>
#import <HealthKit/HKQueryDescriptor.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0))
@interface HKWorkoutEffortRelationship : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) HKWorkout * _Nonnull workout;
@property (readonly, copy, nonatomic, nullable) HKWorkoutActivity *activity;
@property (readonly, copy, nonatomic, nullable) NSArray<HKSample *> *samples;
@end

enum __attribute__((enum_extensibility(open))) HKWorkoutEffortRelationshipQueryOptions : NSInteger;
typedef enum HKWorkoutEffortRelationshipQueryOptions HKWorkoutEffortRelationshipQueryOptions;

enum API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) HKWorkoutEffortRelationshipQueryOptions : NSInteger {
    HKWorkoutEffortRelationshipQueryOptionsDefault = 0,
    HKWorkoutEffortRelationshipQueryOptionsMostRelevant = 1 << 0
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0))
@interface HKWorkoutEffortRelationshipQuery : HKQuery
- (nonnull instancetype)initWithPredicate:(nullable NSPredicate *)predicate anchor:(nullable HKQueryAnchor *)anchor options:(HKWorkoutEffortRelationshipQueryOptions)options resultsHandler:(nonnull void (^)(HKWorkoutEffortRelationshipQuery * _Nonnull __strong, NSArray<HKWorkoutEffortRelationship *> * _Nullable __strong, HKQueryAnchor * _Nullable __strong, NSError * _Nullable))resultsHandler;
@end

#ifdef __cplusplus
}
#endif
