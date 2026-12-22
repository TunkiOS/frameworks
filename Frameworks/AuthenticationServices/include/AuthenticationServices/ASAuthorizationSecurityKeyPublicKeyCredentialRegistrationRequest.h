#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialParameters.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialRegistrationRequest.h>
#import <AuthenticationServices/ASAuthorizationRequest.h>
#import <AuthenticationServices/ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor.h>
#import <AuthenticationServices/ASAuthorizationWebBrowserSecurityKeyPublicKeyCredentialRegistrationRequest.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationPublicKeyCredentialPRFRegistrationInput;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos)
@interface ASAuthorizationSecurityKeyPublicKeyCredentialRegistrationRequest : ASAuthorizationRequest <ASAuthorizationPublicKeyCredentialRegistrationRequest>
@property (copy, nonatomic) NSArray<ASAuthorizationPublicKeyCredentialParameters *> * _Nonnull credentialParameters;
@property (copy, nonatomic) NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor *> * _Nonnull excludedCredentials;
@property (nonatomic) ASAuthorizationPublicKeyCredentialResidentKeyPreference _Nonnull residentKeyPreference;
@property (nonatomic, nullable) ASAuthorizationPublicKeyCredentialPRFRegistrationInput *prf __attribute__((swift_private)) API_AVAILABLE(ios(26.4), macos(26.4));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(ios(17.4), macos(14.4)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationSecurityKeyPublicKeyCredentialRegistrationRequest() <ASAuthorizationWebBrowserSecurityKeyPublicKeyCredentialRegistrationRequest>
@end

#ifdef __cplusplus
}
#endif
