#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKObjectType.h>

@class HKClinicalType;
typedef NSString *HKClinicalTypeIdentifier __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const HKClinicalTypeIdentifier _Nonnull HKClinicalTypeIdentifierAllergyRecord API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern const HKClinicalTypeIdentifier _Nonnull HKClinicalTypeIdentifierClinicalNoteRecord API_AVAILABLE(ios(16.4), watchos(9.4), macCatalyst(16.4), macos(13.3));
__attribute__((visibility("default"))) extern const HKClinicalTypeIdentifier _Nonnull HKClinicalTypeIdentifierConditionRecord API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern const HKClinicalTypeIdentifier _Nonnull HKClinicalTypeIdentifierImmunizationRecord API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern const HKClinicalTypeIdentifier _Nonnull HKClinicalTypeIdentifierLabResultRecord API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern const HKClinicalTypeIdentifier _Nonnull HKClinicalTypeIdentifierMedicationRecord API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern const HKClinicalTypeIdentifier _Nonnull HKClinicalTypeIdentifierProcedureRecord API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern const HKClinicalTypeIdentifier _Nonnull HKClinicalTypeIdentifierVitalSignRecord API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern const HKClinicalTypeIdentifier _Nonnull HKClinicalTypeIdentifierCoverageRecord API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0));

@interface HKObjectType(ClinicalType)
+ (nullable HKClinicalType *)clinicalTypeForIdentifier:(nonnull HKClinicalTypeIdentifier)identifier API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0))
@interface HKClinicalType : HKSampleType
@end

#ifdef __cplusplus
}
#endif
