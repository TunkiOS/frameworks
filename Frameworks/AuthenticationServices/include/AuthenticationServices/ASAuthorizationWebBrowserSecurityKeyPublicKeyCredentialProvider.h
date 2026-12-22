#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>

@class ASAuthorizationSecurityKeyPublicKeyCredentialAssertionRequest;
@class ASAuthorizationSecurityKeyPublicKeyCredentialRegistrationRequest;
@class ASPublicKeyCredentialClientData;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.4), macos(14.4)) API_UNAVAILABLE(tvos, watchos)
@protocol ASAuthorizationWebBrowserSecurityKeyPublicKeyCredentialProvider
- (nonnull ASAuthorizationSecurityKeyPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithClientData:(nonnull ASPublicKeyCredentialClientData *)clientData displayName:(nonnull NSString *)displayName name:(nonnull NSString *)name userID:(nonnull NSData *)userID;
- (nonnull ASAuthorizationSecurityKeyPublicKeyCredentialAssertionRequest *)createCredentialAssertionRequestWithClientData:(nonnull ASPublicKeyCredentialClientData *)clientData;
@end

#ifdef __cplusplus
}
#endif
