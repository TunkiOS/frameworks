#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASExtensionErrors.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationAppleIDCredential;
@class ASPasswordCredential;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface ASAccountAuthenticationModificationExtensionContext : NSExtensionContext
- (void)getSignInWithAppleUpgradeAuthorizationWithState:(nullable NSString *)state nonce:(nullable NSString *)nonce completionHandler:(nonnull void (^)(ASAuthorizationAppleIDCredential * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("getSignInWithAppleUpgradeAuthorization(state:nonce:completionHandler:)"))) __attribute__((swift_async_name("requestSignInWithAppleUpgradeAuthorization(state:nonce:)")));
- (void)completeUpgradeToSignInWithAppleWithUserInfo:(nullable NSDictionary *)userInfo __attribute__((swift_name("completeUpgradeToSignInWithApple(userInfo:)")));
- (void)completeChangePasswordRequestWithUpdatedCredential:(nonnull ASPasswordCredential *)updatedCredential userInfo:(nullable NSDictionary *)userInfo __attribute__((swift_name("completeChangePasswordRequest(updatedCredential:userInfo:)")));
- (void)cancelRequestWithError:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif
