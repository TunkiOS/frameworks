#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>

@class ASAuthorizationPlatformPublicKeyCredentialDescriptor;
@class ASPublicKeyCredentialClientData;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.4), macCatalyst(16.6), macos(13.5)) API_UNAVAILABLE(tvos, watchos)
@protocol ASAuthorizationWebBrowserPlatformPublicKeyCredentialRegistrationRequest
@property (readonly, nonatomic, nullable) ASPublicKeyCredentialClientData *clientData __attribute__((swift_private));
@property (copy, nonatomic, nullable) NSArray<ASAuthorizationPlatformPublicKeyCredentialDescriptor *> *excludedCredentials;
@property (nonatomic) BOOL shouldShowHybridTransport API_AVAILABLE(macCatalyst(16.6), macos(13.5)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
