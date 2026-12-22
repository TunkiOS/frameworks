#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialRegistrationRequest.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialLargeBlobRegistrationInput.h>
#import <AuthenticationServices/ASAuthorizationRequest.h>
#import <AuthenticationServices/ASAuthorizationWebBrowserPlatformPublicKeyCredentialRegistrationRequest.h>
#import <AuthenticationServices/ASFoundation.h>

@class ASAuthorizationPublicKeyCredentialPRFRegistrationInput;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyle : NSInteger;
typedef enum ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyle ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyle;

enum __attribute__((swift_name("ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest.RequestStyle"))) API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos) ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyle : NSInteger {
    ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyleStandard,
    ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyleConditional
};

API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest : ASAuthorizationRequest <ASAuthorizationPublicKeyCredentialRegistrationRequest>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (nonatomic, nullable) ASAuthorizationPublicKeyCredentialLargeBlobRegistrationInput *largeBlob __attribute__((swift_private)) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, nullable) ASAuthorizationPublicKeyCredentialPRFRegistrationInput *prf __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic) ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyle requestStyle API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(17.4), macCatalyst(16.6), macos(13.5)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest() <ASAuthorizationWebBrowserPlatformPublicKeyCredentialRegistrationRequest>
@end

#ifdef __cplusplus
}
#endif
