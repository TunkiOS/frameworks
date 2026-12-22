#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKMedicationConcept;
@class HKUserAnnotatedMedicationType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0))
@interface HKUserAnnotatedMedication : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic, nullable) NSString *nickname;
@property (readonly, assign, nonatomic) BOOL isArchived;
@property (readonly, assign, nonatomic) BOOL hasSchedule;
@property (readonly, copy, nonatomic) HKMedicationConcept * _Nonnull medication;
- (nonnull instancetype)init __attribute__((unavailable));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKUserAnnotatedMedicationPredicateKeyPathIsArchived API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKUserAnnotatedMedicationPredicateKeyPathHasSchedule API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0));

#ifdef __cplusplus
}
#endif
