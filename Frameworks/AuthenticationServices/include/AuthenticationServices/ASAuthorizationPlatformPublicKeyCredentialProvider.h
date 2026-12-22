#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest.h>
#import <AuthenticationServices/ASAuthorizationProvider.h>
#import <AuthenticationServices/ASAuthorizationWebBrowserPlatformPublicKeyCredentialProvider.h>
#import <AuthenticationServices/ASFoundation.h>

@class ASAuthorizationPlatformPublicKeyCredentialAssertionRequest;
@class ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface ASAuthorizationPlatformPublicKeyCredentialProvider : NSObject <ASAuthorizationProvider>
- (nonnull instancetype)initWithRelyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier __attribute__((objc_designated_initializer));
- (nonnull ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithChallenge:(nonnull NSData *)challenge name:(nonnull NSString *)name userID:(nonnull NSData *)userID __attribute__((swift_name("createCredentialRegistrationRequest(challenge:name:userID:)")));
- (nonnull ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithChallenge:(nonnull NSData *)challenge name:(nonnull NSString *)name userID:(nonnull NSData *)userID requestStyle:(ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyle)requestStyle __attribute__((swift_name("createCredentialRegistrationRequest(challenge:name:userID:requestStyle:)"))) API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
- (nonnull ASAuthorizationPlatformPublicKeyCredentialAssertionRequest *)createCredentialAssertionRequestWithChallenge:(nonnull NSData *)challenge __attribute__((swift_name("createCredentialAssertionRequest(challenge:)")));
@property (readonly, copy, nonatomic) NSString * _Nonnull relyingPartyIdentifier;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(ios(17.4), macCatalyst(16.6), macos(13.5)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationPlatformPublicKeyCredentialProvider() <ASAuthorizationWebBrowserPlatformPublicKeyCredentialProvider>
@end

#ifdef __cplusplus
}
#endif
