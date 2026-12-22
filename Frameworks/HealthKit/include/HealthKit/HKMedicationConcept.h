#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKClinicalCoding;
@class HKHealthConceptIdentifier;
typedef NSString *HKMedicationGeneralForm __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormCapsule;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormCream;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormDevice;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormDrops;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormFoam;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormGel;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormInhaler;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormInjection;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormLiquid;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormLotion;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormOintment;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormPatch;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormPowder;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormSpray;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormSuppository;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormTablet;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormTopical;
__attribute__((visibility("default"))) extern const HKMedicationGeneralForm _Nonnull HKMedicationGeneralFormUnknown;

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0))
@interface HKMedicationConcept : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) HKHealthConceptIdentifier * _Nonnull identifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull displayText;
@property (readonly, copy, nonatomic) HKMedicationGeneralForm _Nonnull generalForm;
@property (readonly, copy, nonatomic) NSSet<HKClinicalCoding *> * _Nonnull relatedCodings;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
