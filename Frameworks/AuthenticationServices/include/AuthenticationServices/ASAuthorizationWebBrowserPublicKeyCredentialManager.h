#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationWebBrowserPlatformPublicKeyCredential;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASAuthorizationWebBrowserPublicKeyCredentialManagerAuthorizationState : NSInteger;
typedef enum ASAuthorizationWebBrowserPublicKeyCredentialManagerAuthorizationState ASAuthorizationWebBrowserPublicKeyCredentialManagerAuthorizationState API_AVAILABLE(macos(13.3), macCatalyst(16.4), ios(17.4)) API_UNAVAILABLE(tvos, watchos);

enum __attribute__((swift_name("ASAuthorizationWebBrowserPublicKeyCredentialManager.AuthorizationState"))) ASAuthorizationWebBrowserPublicKeyCredentialManagerAuthorizationState : NSInteger {
    ASAuthorizationWebBrowserPublicKeyCredentialManagerAuthorizationStateAuthorized,
    ASAuthorizationWebBrowserPublicKeyCredentialManagerAuthorizationStateDenied,
    ASAuthorizationWebBrowserPublicKeyCredentialManagerAuthorizationStateNotDetermined
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.3), macCatalyst(16.4), ios(17.4)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationWebBrowserPublicKeyCredentialManager : NSObject
@property (readonly, nonatomic, class) BOOL isDeviceConfiguredForPasskeys API_AVAILABLE(ios(26.2), macos(26.2));
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (void)requestAuthorizationForPublicKeyCredentials:(nonnull void (^)(ASAuthorizationWebBrowserPublicKeyCredentialManagerAuthorizationState))completionHandler __attribute__((swift_name("requestAuthorizationForPublicKeyCredentials(_:)")));
- (void)platformCredentialsForRelyingParty:(nonnull NSString *)relyingParty completionHandler:(nonnull void (^)(NSArray<ASAuthorizationWebBrowserPlatformPublicKeyCredential *> * _Nonnull))completionHandler __attribute__((swift_private));
@property (readonly, nonatomic) ASAuthorizationWebBrowserPublicKeyCredentialManagerAuthorizationState authorizationStateForPlatformCredentials;
@end

#ifdef __cplusplus
}
#endif
