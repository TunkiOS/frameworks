#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialConstants.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@protocol ASAuthorizationPublicKeyCredentialRegistrationRequest <NSObject, NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) NSString * _Nonnull relyingPartyIdentifier;
@property (copy, nonatomic) NSData * _Nonnull userID;
@property (copy, nonatomic) NSString * _Nonnull name;
@property (copy, nonatomic, nullable) NSString *displayName;
@property (copy, nonatomic) NSData * _Nonnull challenge;
@property (nonatomic) ASAuthorizationPublicKeyCredentialUserVerificationPreference _Nonnull userVerificationPreference;
@property (nonatomic) ASAuthorizationPublicKeyCredentialAttestationKind attestationPreference API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
