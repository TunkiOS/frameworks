#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <AuthenticationServices/ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest.h>

@class ASAuthorizationPlatformPublicKeyCredentialAssertionRequest;
@class ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest;
@class ASPublicKeyCredentialClientData;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.4), macCatalyst(16.6), macos(13.5)) API_UNAVAILABLE(tvos, watchos)
@protocol ASAuthorizationWebBrowserPlatformPublicKeyCredentialProvider
- (nonnull ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithClientData:(nonnull ASPublicKeyCredentialClientData *)clientData name:(nonnull NSString *)name userID:(nonnull NSData *)userID;
- (nonnull ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithClientData:(nonnull ASPublicKeyCredentialClientData *)clientData name:(nonnull NSString *)name userID:(nonnull NSData *)userID requestStyle:(ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyle)requestStyle API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(tvos, watchos, visionos);
- (nonnull ASAuthorizationPlatformPublicKeyCredentialAssertionRequest *)createCredentialAssertionRequestWithClientData:(nonnull ASPublicKeyCredentialClientData *)clientData;
@end

#ifdef __cplusplus
}
#endif
