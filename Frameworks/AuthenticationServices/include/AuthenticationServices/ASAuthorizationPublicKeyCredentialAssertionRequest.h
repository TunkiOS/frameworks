#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialConstants.h>
#import <Foundation/Foundation.h>

@protocol ASAuthorizationPublicKeyCredentialDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@protocol ASAuthorizationPublicKeyCredentialAssertionRequest <NSObject, NSSecureCoding, NSCopying>
@property (copy, nonatomic) NSData * _Nonnull challenge;
@property (copy, nonatomic) NSString * _Nonnull relyingPartyIdentifier;
@property (copy, nonatomic) NSArray<id<ASAuthorizationPublicKeyCredentialDescriptor>> * _Nonnull allowedCredentials;
@property (nonatomic) ASAuthorizationPublicKeyCredentialUserVerificationPreference _Nonnull userVerificationPreference;
@end

#ifdef __cplusplus
}
#endif
