#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPlatformPublicKeyCredentialDescriptor.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialAssertionRequest.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialLargeBlobAssertionInput.h>
#import <AuthenticationServices/ASAuthorizationRequest.h>
#import <AuthenticationServices/ASAuthorizationWebBrowserExternallyAuthenticatableRequest.h>
#import <AuthenticationServices/ASAuthorizationWebBrowserPlatformPublicKeyCredentialAssertionRequest.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationPublicKeyCredentialPRFAssertionInput;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface ASAuthorizationPlatformPublicKeyCredentialAssertionRequest : ASAuthorizationRequest <ASAuthorizationPublicKeyCredentialAssertionRequest>
@property (copy, nonatomic) NSArray<ASAuthorizationPlatformPublicKeyCredentialDescriptor *> * _Nonnull allowedCredentials;
@property (nonatomic, nullable) ASAuthorizationPublicKeyCredentialLargeBlobAssertionInput *largeBlob __attribute__((swift_private)) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, nullable) ASAuthorizationPublicKeyCredentialPRFAssertionInput *prf __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos)
@interface ASAuthorizationPlatformPublicKeyCredentialAssertionRequest() <ASAuthorizationWebBrowserExternallyAuthenticatableRequest>
@end

API_AVAILABLE(ios(17.4), macCatalyst(16.6), macos(13.5)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationPlatformPublicKeyCredentialAssertionRequest() <ASAuthorizationWebBrowserPlatformPublicKeyCredentialAssertionRequest>
@end

#ifdef __cplusplus
}
#endif
