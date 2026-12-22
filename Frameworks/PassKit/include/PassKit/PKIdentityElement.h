#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface PKIdentityElement : NSObject <NSCopying>
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull givenNameElement;
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull familyNameElement;
@property (readonly, nonatomic, class) PKIdentityElement *nameElement API_AVAILABLE(ios(27.0));
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull portraitElement;
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull addressElement;
@property (readonly, nonatomic, class) PKIdentityElement *heightElement API_AVAILABLE(ios(26.0));
@property (readonly, nonatomic, class) PKIdentityElement *weightElement API_AVAILABLE(ios(26.0));
@property (readonly, nonatomic, class) PKIdentityElement *eyeColorElement API_AVAILABLE(ios(26.0));
@property (readonly, nonatomic, class) PKIdentityElement *hairColorElement API_AVAILABLE(ios(26.0));
@property (readonly, nonatomic, class) PKIdentityElement *organDonorStatusElement API_AVAILABLE(ios(26.0));
@property (readonly, nonatomic, class) PKIdentityElement *veteranStatusElement API_AVAILABLE(ios(26.0));
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull issuingAuthorityElement;
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull documentIssueDateElement;
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull documentExpirationDateElement;
@property (readonly, nonatomic, class) PKIdentityElement *documentDHSComplianceStatusElement API_AVAILABLE(ios(17.2));
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull documentNumberElement;
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull drivingPrivilegesElement;
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull ageElement;
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull dateOfBirthElement;
@property (readonly, nonatomic, class) PKIdentityElement *sexElement API_AVAILABLE(ios(17.2));
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull signatureUsualMarkElement API_AVAILABLE(ios(26.4), visionos(26.4));
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull placeOfBirthElement API_AVAILABLE(ios(26.4), visionos(26.4));
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull nationalityElement API_AVAILABLE(ios(26.4), visionos(26.4));
@property (readonly, nonatomic, class) PKIdentityElement * _Nonnull dhsTemporaryLawfulStatusElement API_AVAILABLE(ios(26.4), visionos(26.4));
+ (nonnull instancetype)ageThresholdElementWithAge:(NSInteger)age __attribute__((swift_name("age(atLeast:)")));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
