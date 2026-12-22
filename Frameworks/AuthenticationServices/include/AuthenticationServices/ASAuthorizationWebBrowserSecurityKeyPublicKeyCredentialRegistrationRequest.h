#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>

@class ASPublicKeyCredentialClientData;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.4), macos(14.4)) API_UNAVAILABLE(tvos, watchos)
@protocol ASAuthorizationWebBrowserSecurityKeyPublicKeyCredentialRegistrationRequest
@property (readonly, nonatomic, nullable) ASPublicKeyCredentialClientData *clientData __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
