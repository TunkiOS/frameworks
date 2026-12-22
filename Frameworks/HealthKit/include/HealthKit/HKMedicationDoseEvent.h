#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKSample.h>

@class HKHealthConceptIdentifier;
@class HKUnit;
@class HKMedicationDoseEventType;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKMedicationDoseEventLogStatus : NSInteger;
typedef enum HKMedicationDoseEventLogStatus HKMedicationDoseEventLogStatus;

enum API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0)) __attribute__((swift_name("HKMedicationDoseEvent.LogStatus"))) HKMedicationDoseEventLogStatus : NSInteger {
    HKMedicationDoseEventLogStatusNotInteracted = 1,
    HKMedicationDoseEventLogStatusNotificationNotSent,
    HKMedicationDoseEventLogStatusSnoozed,
    HKMedicationDoseEventLogStatusTaken,
    HKMedicationDoseEventLogStatusSkipped,
    HKMedicationDoseEventLogStatusNotLogged
};
enum __attribute__((enum_extensibility(open))) HKMedicationDoseEventScheduleType : NSInteger;
typedef enum HKMedicationDoseEventScheduleType HKMedicationDoseEventScheduleType;

enum API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0)) __attribute__((swift_name("HKMedicationDoseEvent.ScheduleType"))) HKMedicationDoseEventScheduleType : NSInteger {
    HKMedicationDoseEventScheduleTypeAsNeeded = 1,
    HKMedicationDoseEventScheduleTypeSchedule
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0))
@interface HKMedicationDoseEvent : HKSample <NSSecureCoding, NSCopying>
@property (readonly, copy) HKMedicationDoseEventType * _Nonnull medicationDoseEventType;
@property (readonly, assign, nonatomic) HKMedicationDoseEventScheduleType scheduleType;
@property (readonly, copy, nonatomic) HKHealthConceptIdentifier * _Nonnull medicationConceptIdentifier;
@property (readonly, copy, nonatomic, nullable) NSDate *scheduledDate;
@property (readonly, copy, nonatomic, nullable) NSNumber *scheduledDoseQuantity __attribute__((swift_private));
@property (readonly, copy, nonatomic, nullable) NSNumber *doseQuantity __attribute__((swift_private));
@property (readonly, assign, nonatomic) HKMedicationDoseEventLogStatus logStatus;
@property (readonly, copy, nonatomic, nonnull) HKUnit *unit;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathStatus API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathLogOrigin API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathScheduledDate API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathMedicationConceptIdentifier API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0));

#ifdef __cplusplus
}
#endif
