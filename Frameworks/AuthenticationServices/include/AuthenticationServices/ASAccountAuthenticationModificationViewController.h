#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAccountAuthenticationModificationExtensionContext.h>
#import <AuthenticationServices/ASCredentialServiceIdentifier.h>
#import <AuthenticationServices/ASFoundation.h>
#import <AuthenticationServices/ASPasswordCredential.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface ASAccountAuthenticationModificationViewController : NSViewController
@property (readonly, nonatomic, strong) ASAccountAuthenticationModificationExtensionContext * _Nonnull extensionContext;
- (void)convertAccountToSignInWithAppleWithoutUserInteractionForServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier existingCredential:(nonnull ASPasswordCredential *)existingCredential userInfo:(nullable NSDictionary *)userInfo __attribute__((swift_name("convertAccountToSignInWithAppleWithoutUserInteraction(for:existingCredential:userInfo:)")));
- (void)prepareInterfaceToConvertAccountToSignInWithAppleForServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier existingCredential:(nonnull ASPasswordCredential *)existingCredential userInfo:(nullable NSDictionary *)userInfo __attribute__((swift_name("prepareInterfaceToConvertAccountToSignInWithApple(for:existingCredential:userInfo:)")));
- (void)changePasswordWithoutUserInteractionForServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier existingCredential:(nonnull ASPasswordCredential *)existingCredential newPassword:(nonnull NSString *)newPassword userInfo:(nullable NSDictionary *)userInfo __attribute__((swift_name("changePasswordWithoutUserInteraction(for:existingCredential:newPassword:userInfo:)")));
- (void)prepareInterfaceToChangePasswordForServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier existingCredential:(nonnull ASPasswordCredential *)existingCredential newPassword:(nonnull NSString *)newPassword userInfo:(nullable NSDictionary *)userInfo __attribute__((swift_name("prepareInterfaceToChangePassword(for:existingCredential:newPassword:userInfo:)")));
- (void)cancelRequest;
@end

#ifdef __cplusplus
}
#endif
