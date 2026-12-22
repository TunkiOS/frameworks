#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialAssertionRequest.h>
#import <AuthenticationServices/ASAuthorizationRequest.h>
#import <AuthenticationServices/ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor.h>
#import <AuthenticationServices/ASAuthorizationWebBrowserSecurityKeyPublicKeyCredentialAssertionRequest.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationPublicKeyCredentialPRFAssertionInput;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos)
@interface ASAuthorizationSecurityKeyPublicKeyCredentialAssertionRequest : ASAuthorizationRequest <ASAuthorizationPublicKeyCredentialAssertionRequest>
@property (copy, nonatomic) NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor *> * _Nonnull allowedCredentials;
@property (copy, nonatomic, nullable) NSString *appID API_AVAILABLE(ios(17.5), macos(14.5));
@property (nonatomic, nullable) ASAuthorizationPublicKeyCredentialPRFAssertionInput *prf API_AVAILABLE(ios(26.4), macos(26.4)) API_UNAVAILABLE(tvos, watchos, visionos);
@end

API_AVAILABLE(ios(17.4), macos(14.4)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationSecurityKeyPublicKeyCredentialAssertionRequest() <ASAuthorizationWebBrowserSecurityKeyPublicKeyCredentialAssertionRequest>
@end

#ifdef __cplusplus
}
#endif
