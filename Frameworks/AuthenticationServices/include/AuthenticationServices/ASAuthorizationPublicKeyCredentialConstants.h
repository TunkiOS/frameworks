#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *ASAuthorizationPublicKeyCredentialUserVerificationPreference API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) API_UNAVAILABLE(watchos) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) API_UNAVAILABLE(watchos) extern const ASAuthorizationPublicKeyCredentialUserVerificationPreference ASAuthorizationPublicKeyCredentialUserVerificationPreferencePreferred;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) API_UNAVAILABLE(watchos) extern const ASAuthorizationPublicKeyCredentialUserVerificationPreference ASAuthorizationPublicKeyCredentialUserVerificationPreferenceRequired;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) API_UNAVAILABLE(watchos) extern const ASAuthorizationPublicKeyCredentialUserVerificationPreference ASAuthorizationPublicKeyCredentialUserVerificationPreferenceDiscouraged;
typedef NSString *ASAuthorizationPublicKeyCredentialAttestationKind API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_wrapper(struct)));
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) extern const ASAuthorizationPublicKeyCredentialAttestationKind ASAuthorizationPublicKeyCredentialAttestationKindNone;
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) extern const ASAuthorizationPublicKeyCredentialAttestationKind ASAuthorizationPublicKeyCredentialAttestationKindDirect;
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) extern const ASAuthorizationPublicKeyCredentialAttestationKind ASAuthorizationPublicKeyCredentialAttestationKindIndirect;
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) extern const ASAuthorizationPublicKeyCredentialAttestationKind ASAuthorizationPublicKeyCredentialAttestationKindEnterprise;
typedef NSString *ASAuthorizationPublicKeyCredentialResidentKeyPreference API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_wrapper(struct)));
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) extern const ASAuthorizationPublicKeyCredentialResidentKeyPreference ASAuthorizationPublicKeyCredentialResidentKeyPreferenceDiscouraged;
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) extern const ASAuthorizationPublicKeyCredentialResidentKeyPreference ASAuthorizationPublicKeyCredentialResidentKeyPreferencePreferred;
API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos) extern const ASAuthorizationPublicKeyCredentialResidentKeyPreference ASAuthorizationPublicKeyCredentialResidentKeyPreferenceRequired;
enum __attribute__((enum_extensibility(open))) ASAuthorizationPublicKeyCredentialAttachment : NSInteger;
typedef enum ASAuthorizationPublicKeyCredentialAttachment ASAuthorizationPublicKeyCredentialAttachment API_AVAILABLE(macos(13.5), ios(16.6)) API_UNAVAILABLE(tvos, watchos);

enum ASAuthorizationPublicKeyCredentialAttachment : NSInteger {
    ASAuthorizationPublicKeyCredentialAttachmentPlatform,
    ASAuthorizationPublicKeyCredentialAttachmentCrossPlatform
};

#ifdef __cplusplus
}
#endif
