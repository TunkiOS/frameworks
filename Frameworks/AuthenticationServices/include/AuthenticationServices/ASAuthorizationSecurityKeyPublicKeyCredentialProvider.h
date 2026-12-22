#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationProvider.h>
#import <AuthenticationServices/ASAuthorizationWebBrowserSecurityKeyPublicKeyCredentialProvider.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationSecurityKeyPublicKeyCredentialAssertionRequest;
@class ASAuthorizationSecurityKeyPublicKeyCredentialRegistrationRequest;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos)
@interface ASAuthorizationSecurityKeyPublicKeyCredentialProvider : NSObject <ASAuthorizationProvider>
- (nonnull instancetype)initWithRelyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier __attribute__((objc_designated_initializer));
- (nonnull ASAuthorizationSecurityKeyPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithChallenge:(nonnull NSData *)challenge displayName:(nonnull NSString *)displayName name:(nonnull NSString *)name userID:(nonnull NSData *)userID __attribute__((swift_name("createCredentialRegistrationRequest(challenge:displayName:name:userID:)")));
- (nonnull ASAuthorizationSecurityKeyPublicKeyCredentialAssertionRequest *)createCredentialAssertionRequestWithChallenge:(nonnull NSData *)challenge __attribute__((swift_name("createCredentialAssertionRequest(challenge:)")));
@property (readonly, copy, nonatomic) NSString * _Nonnull relyingPartyIdentifier;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(17.4), macos(14.4)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationSecurityKeyPublicKeyCredentialProvider() <ASAuthorizationWebBrowserSecurityKeyPublicKeyCredentialProvider>
@end

#ifdef __cplusplus
}
#endif
