#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKElectrocardiogram.h>
#import <HealthKit/HKFHIRResource.h>
#import <HealthKit/HKMedicationDoseEvent.h>
#import <HealthKit/HKStateOfMind.h>
#import <HealthKit/HKWorkout.h>
#import <HealthKit/HKWorkoutActivityType.h>

@class HKObjectType;
@class HKQuantity;
@class HKSampleType;
@class HKSource;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKQuery : NSObject
@property (readonly, strong, nullable) HKObjectType *objectType API_AVAILABLE(ios(9.3), macCatalyst(13.0), macos(13.0), watchos(2.2));
@property (readonly, strong, nullable) HKSampleType *sampleType API_DEPRECATED("No longer supported.", ios(8.0, 9.3), watchos(2.0, 2.2));
@property (readonly, strong, nullable) NSPredicate *predicate;
- (nonnull instancetype)init __attribute__((unavailable));
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) HKQueryOptions : NSUInteger;
typedef enum HKQueryOptions HKQueryOptions;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKQueryOptions : NSUInteger {
    HKQueryOptionNone = 0,
    HKQueryOptionStrictStartDate = 1 << 0,
    HKQueryOptionStrictEndDate = 1 << 1
};

@interface HKQuery(HKObjectPredicates)
+ (nonnull NSPredicate *)predicateForObjectsWithMetadataKey:(nonnull NSString *)key;
+ (nonnull NSPredicate *)predicateForObjectsWithMetadataKey:(nonnull NSString *)key allowedValues:(nonnull NSArray *)allowedValues;
+ (nonnull NSPredicate *)predicateForObjectsWithMetadataKey:(nonnull NSString *)key operatorType:(NSPredicateOperatorType)operatorType value:(nonnull id)value;
+ (nonnull NSPredicate *)predicateForObjectsFromSource:(nonnull HKSource *)source;
+ (nonnull NSPredicate *)predicateForObjectsFromSources:(nonnull NSSet<HKSource *> *)sources;
+ (nonnull NSPredicate *)predicateForObjectsFromSourceRevisions:(nonnull NSSet<HKSourceRevision *> *)sourceRevisions API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
+ (nonnull NSPredicate *)predicateForObjectsFromDevices:(nonnull NSSet<HKDevice *> *)devices API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
+ (nonnull NSPredicate *)predicateForObjectsWithDeviceProperty:(nonnull NSString *)key allowedValues:(nonnull NSSet<NSString *> *)allowedValues API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
+ (nonnull NSPredicate *)predicateForObjectWithUUID:(nonnull NSUUID *)UUID;
+ (nonnull NSPredicate *)predicateForObjectsWithUUIDs:(nonnull NSSet<NSUUID *> *)UUIDs;
+ (nonnull NSPredicate *)predicateForObjectsWithNoCorrelation;
+ (nonnull NSPredicate *)predicateForObjectsFromWorkout:(nonnull HKWorkout *)workout;
+ (nonnull NSPredicate *)predicateForObjectsAssociatedWithElectrocardiogram:(nonnull HKElectrocardiogram *)electrocardiogram API_AVAILABLE(ios(14.0), watchos(7.0)) __attribute__((swift_name("predicateForObjectsAssociated(electrocardiogram:)")));
+ (nonnull NSPredicate *)predicateForWorkoutEffortSamplesRelatedToWorkout:(nonnull HKWorkout *)workout activity:(nullable HKWorkoutActivity *)activity API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) __attribute__((swift_name("predicateForWorkoutEffortSamplesRelated(workout:activity:)")));
@end

@interface HKQuery(HKSamplePredicates)
+ (nonnull NSPredicate *)predicateForSamplesWithStartDate:(nullable NSDate *)startDate endDate:(nullable NSDate *)endDate options:(HKQueryOptions)options;
@end

@interface HKQuery(HKQuantitySamplePredicates)
+ (nonnull NSPredicate *)predicateForQuantitySamplesWithOperatorType:(NSPredicateOperatorType)operatorType quantity:(nonnull HKQuantity *)quantity;
@end

@interface HKQuery(HKCategorySamplePredicates)
+ (nonnull NSPredicate *)predicateForCategorySamplesWithOperatorType:(NSPredicateOperatorType)operatorType value:(NSInteger)value;
+ (nonnull NSPredicate *)predicateForCategorySamplesEqualToValues:(nonnull NSSet<NSNumber *> *)values __attribute__((swift_private));
@end

@interface HKQuery(HKWorkoutPredicates)
+ (nonnull NSPredicate *)predicateForWorkoutsWithWorkoutActivityType:(HKWorkoutActivityType)workoutActivityType;
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType duration:(NSTimeInterval)duration;
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType totalEnergyBurned:(nonnull HKQuantity *)totalEnergyBurned API_DEPRECATED("No longer supported.", ios(8.0, 18.0), watchos(2.0, 11.0), macCatalyst(13.0, 18.0), macos(13.0, 15.0));
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType totalDistance:(nonnull HKQuantity *)totalDistance API_DEPRECATED("No longer supported.", ios(8.0, 100000), watchos(2.0, 100000), macCatalyst(13.0, 100000), macos(13.0, 100000));
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType totalSwimmingStrokeCount:(nonnull HKQuantity *)totalSwimmingStrokeCount API_DEPRECATED("No longer supported.", ios(10.0, 18.0), watchos(3.0, 11.0), macCatalyst(13.0, 18.0), macos(13.0, 15.0));
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType totalFlightsClimbed:(nonnull HKQuantity *)totalFlightsClimbed API_DEPRECATED("No longer supported.", ios(11.0, 18.0), watchos(4.0, 11.0), macCatalyst(13.0, 18.0), macos(13.0, 15.0));
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType sumQuantity:(nonnull HKQuantity *)sumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkouts(operatorType:quantityType:sumQuantity:)")));
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType minimumQuantity:(nonnull HKQuantity *)minimumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkouts(operatorType:quantityType:minimumQuantity:)")));
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType maximumQuantity:(nonnull HKQuantity *)maximumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkouts(operatorType:quantityType:maximumQuantity:)")));
+ (nonnull NSPredicate *)predicateForWorkoutsWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType averageQuantity:(nonnull HKQuantity *)averageQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkouts(operatorType:quantityType:averageQuantity:)")));
@end

@interface HKQuery(HKWorkoutActivityPredicates)
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithWorkoutActivityType:(HKWorkoutActivityType)workoutActivityType API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkoutActivities(workoutActivityType:)")));
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithOperatorType:(NSPredicateOperatorType)operatorType duration:(NSTimeInterval)duration API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkoutActivities(operatorType:duration:)")));
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithStartDate:(nullable NSDate *)startDate endDate:(nullable NSDate *)endDate options:(HKQueryOptions)options API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkoutActivities(start:end:options:)")));
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType sumQuantity:(nonnull HKQuantity *)sumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkoutActivities(operatorType:quantityType:sumQuantity:)")));
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType minimumQuantity:(nonnull HKQuantity *)minimumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkoutActivities(operatorType:quantityType:minimumQuantity:)")));
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType maximumQuantity:(nonnull HKQuantity *)maximumQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkoutActivities(operatorType:quantityType:maximumQuantity:)")));
+ (nonnull NSPredicate *)predicateForWorkoutActivitiesWithOperatorType:(NSPredicateOperatorType)operatorType quantityType:(nonnull HKQuantityType *)quantityType averageQuantity:(nonnull HKQuantity *)averageQuantity API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkoutActivities(operatorType:quantityType:averageQuantity:)")));
+ (nonnull NSPredicate *)predicateForWorkoutsWithActivityPredicate:(nonnull NSPredicate *)activityPredicate API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_name("predicateForWorkouts(activityPredicate:)")));
@end

@interface HKQuery(HKActivitySummaryPredicates)
+ (nonnull NSPredicate *)predicateForActivitySummaryWithDateComponents:(nonnull NSDateComponents *)dateComponents API_AVAILABLE(ios(9.3), watchos(2.2), macCatalyst(13.0), macos(13.0));
+ (nonnull NSPredicate *)predicateForActivitySummariesBetweenStartDateComponents:(nonnull NSDateComponents *)startDateComponents endDateComponents:(nonnull NSDateComponents *)endDateComponents API_AVAILABLE(ios(9.3), watchos(2.2), macCatalyst(13.0), macos(13.0));
@end

@interface HKQuery(HKClinicalRecordPredicates)
+ (nonnull NSPredicate *)predicateForClinicalRecordsWithFHIRResourceType:(nonnull HKFHIRResourceType)resourceType API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
+ (nonnull NSPredicate *)predicateForClinicalRecordsFromSource:(nonnull HKSource *)source FHIRResourceType:(nonnull HKFHIRResourceType)resourceType identifier:(nonnull NSString *)identifier API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
@end

@interface HKQuery(HKElectrocardiogramPredicates)
+ (nonnull NSPredicate *)predicateForElectrocardiogramsWithClassification:(HKElectrocardiogramClassification)classification API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0)) __attribute__((swift_name("predicateForElectrocardiograms(classification:)")));
+ (nonnull NSPredicate *)predicateForElectrocardiogramsWithSymptomsStatus:(HKElectrocardiogramSymptomsStatus)symptomsStatus API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0)) __attribute__((swift_name("predicateForElectrocardiograms(symptomsStatus:)")));
@end

@interface HKQuery(HKVerifiableClinicalRecordPredicates)
+ (nonnull NSPredicate *)predicateForVerifiableClinicalRecordsWithRelevantDateWithinDateInterval:(nonnull NSDateInterval *)dateInterval API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(13.0)) __attribute__((swift_name("predicateForVerifiableClinicalRecords(withRelevantDateWithin:)")));
@end

@interface HKQuery(HKStateOfMind)
+ (nonnull NSPredicate *)predicateForStatesOfMindWithValence:(double)valence operatorType:(NSPredicateOperatorType)operatorType;
+ (nonnull NSPredicate *)predicateForStatesOfMindWithKind:(HKStateOfMindKind)kind;
+ (nonnull NSPredicate *)predicateForStatesOfMindWithLabel:(HKStateOfMindLabel)label;
+ (nonnull NSPredicate *)predicateForStatesOfMindWithAssociation:(HKStateOfMindAssociation)association;
@end

@interface HKQuery(HKMedicationDoseEvent)
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithStatus:(HKMedicationDoseEventLogStatus)status API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0)) __attribute__((swift_name("predicateForMedicationDoseEvent(status:)")));
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithStatuses:(nonnull NSSet<NSNumber *> *)statuses API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0)) __attribute__((swift_name("predicateForMedicationDoseEvent(statuses:)"))) __attribute__((swift_private));
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithScheduledDate:(nonnull NSDate *)scheduledDate API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0)) __attribute__((swift_name("predicateForMedicationDoseEvent(scheduledDate:)")));
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithScheduledDates:(nonnull NSSet<NSDate *> *)scheduledDates API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0)) __attribute__((swift_name("predicateForMedicationDoseEvent(scheduledDates:)")));
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithScheduledStartDate:(nullable NSDate *)startDate endDate:(nullable NSDate *)endDate API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0)) __attribute__((swift_name("predicateForMedicationDoseEvent(scheduledStart:end:)")));
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithMedicationConceptIdentifier:(nonnull HKHealthConceptIdentifier *)medicationConceptIdentifier API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0)) __attribute__((swift_name("predicateForMedicationDoseEvent(medicationConceptIdentifier:)")));
+ (nonnull NSPredicate *)predicateForMedicationDoseEventWithMedicationConceptIdentifiers:(nonnull NSSet<HKHealthConceptIdentifier *> *)medicationConceptIdentifiers API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0)) __attribute__((swift_name("predicateForMedicationDoseEvent(medicationConceptIdentifiers:)")));
@end

@interface HKQuery(HKUserAnnotatedMedications)
+ (nonnull NSPredicate *)predicateForUserAnnotatedMedicationsWithIsArchived:(BOOL)isArchived API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0)) __attribute__((swift_name("predicateForUserAnnotatedMedications(isArchived:)")));
+ (nonnull NSPredicate *)predicateForUserAnnotatedMedicationsWithHasSchedule:(BOOL)hasSchedule API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0)) __attribute__((swift_name("predicateForUserAnnotatedMedications(hasSchedule:)")));
@end

#ifdef __cplusplus
}
#endif
