#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKFHIRVersion;
typedef NSString *HKFHIRResourceType __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeAllergyIntolerance API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeCondition API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeCoverage API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeDiagnosticReport API_AVAILABLE(ios(16.4), macCatalyst(16.4), macos(13.3)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeDocumentReference API_AVAILABLE(ios(16.4), macCatalyst(16.4), macos(13.3)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeImmunization API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeMedicationDispense API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeMedicationOrder API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeMedicationRequest API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeMedicationStatement API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeObservation API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRResourceType HKFHIRResourceTypeProcedure API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos)
@interface HKFHIRResource : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy) HKFHIRVersion *FHIRVersion API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(13.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy) HKFHIRResourceType _Nonnull resourceType;
@property (readonly, copy) NSString * _Nonnull identifier;
@property (readonly, copy) NSData * _Nonnull data;
@property (readonly, copy, nullable) NSURL *sourceURL;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
