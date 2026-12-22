#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKSample.h>

@class HKVerifiableClinicalRecordSubject;
typedef NSString *HKVerifiableClinicalRecordSourceType __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const HKVerifiableClinicalRecordSourceType _Nonnull HKVerifiableClinicalRecordSourceTypeSMARTHealthCard API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));
__attribute__((visibility("default"))) extern const HKVerifiableClinicalRecordSourceType _Nonnull HKVerifiableClinicalRecordSourceTypeEUDigitalCOVIDCertificate API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));
typedef NSString *HKVerifiableClinicalRecordCredentialType __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));
__attribute__((visibility("default"))) extern const HKVerifiableClinicalRecordCredentialType HKVerifiableClinicalRecordCredentialTypeCOVID19 __attribute__((swift_name("covid19"))) API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));
__attribute__((visibility("default"))) extern const HKVerifiableClinicalRecordCredentialType _Nonnull HKVerifiableClinicalRecordCredentialTypeImmunization API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));
__attribute__((visibility("default"))) extern const HKVerifiableClinicalRecordCredentialType _Nonnull HKVerifiableClinicalRecordCredentialTypeLaboratory API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));
__attribute__((visibility("default"))) extern const HKVerifiableClinicalRecordCredentialType _Nonnull HKVerifiableClinicalRecordCredentialTypeRecovery API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(13.0)) API_UNAVAILABLE(watchos)
@interface HKVerifiableClinicalRecord : HKSample
@property (readonly, copy) NSArray<NSString *> * _Nonnull recordTypes;
@property (readonly, copy) NSString * _Nonnull issuerIdentifier;
@property (readonly, copy) HKVerifiableClinicalRecordSubject * _Nonnull subject;
@property (readonly, copy) NSDate * _Nonnull issuedDate;
@property (readonly, copy) NSDate * _Nonnull relevantDate;
@property (readonly, copy, nullable) NSDate *expirationDate;
@property (readonly, copy) NSArray<NSString *> * _Nonnull itemNames;
@property (readonly, copy, nullable) HKVerifiableClinicalRecordSourceType sourceType API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));
@property (readonly, copy) NSData * _Nonnull dataRepresentation API_AVAILABLE(ios(15.4), macCatalyst(15.4), macos(13.0));
@property (readonly, copy) NSData *JWSRepresentation API_DEPRECATED("No longer supported.", ios(15.0, 15.4));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
