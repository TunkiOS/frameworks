#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>

@class ASPublicKeyCredentialClientData;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.4), macCatalyst(16.6), macos(13.5)) API_UNAVAILABLE(tvos, watchos)
@protocol ASAuthorizationWebBrowserPlatformPublicKeyCredentialAssertionRequest
@property (readonly, nonatomic, nullable) ASPublicKeyCredentialClientData *clientData __attribute__((swift_private));
@property (nonatomic) BOOL shouldShowHybridTransport;
@end

#ifdef __cplusplus
}
#endif
