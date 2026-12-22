#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationAppleIDRequest.h>
#import <AuthenticationServices/ASAuthorizationProvider.h>
#import <AuthenticationServices/ASFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASAuthorizationAppleIDProviderCredentialState : NSInteger;
typedef enum ASAuthorizationAppleIDProviderCredentialState ASAuthorizationAppleIDProviderCredentialState;

enum __attribute__((swift_name("ASAuthorizationAppleIDProvider.CredentialState"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0)) ASAuthorizationAppleIDProviderCredentialState : NSInteger {
    ASAuthorizationAppleIDProviderCredentialRevoked,
    ASAuthorizationAppleIDProviderCredentialAuthorized,
    ASAuthorizationAppleIDProviderCredentialNotFound,
    ASAuthorizationAppleIDProviderCredentialTransferred
};
__attribute__((visibility("default"))) extern const NSNotificationName _Nonnull ASAuthorizationAppleIDProviderCredentialRevokedNotification API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface ASAuthorizationAppleIDProvider : NSObject <ASAuthorizationProvider>
- (nonnull ASAuthorizationAppleIDRequest *)createRequest;
- (void)getCredentialStateForUserID:(nonnull NSString *)userID completion:(nonnull void (^)(ASAuthorizationAppleIDProviderCredentialState, NSError * _Nullable))completion;
@end

#ifdef __cplusplus
}
#endif
