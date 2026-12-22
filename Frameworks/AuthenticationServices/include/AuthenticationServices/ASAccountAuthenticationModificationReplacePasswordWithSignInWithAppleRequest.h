#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAccountAuthenticationModificationRequest.h>

@class ASCredentialServiceIdentifier;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface ASAccountAuthenticationModificationReplacePasswordWithSignInWithAppleRequest : ASAccountAuthenticationModificationRequest
- (nonnull instancetype)initWithUser:(nonnull NSString *)user serviceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier userInfo:(nullable NSDictionary *)userInfo;
@property (readonly, nonatomic) NSString * _Nonnull user;
@property (readonly, nonatomic) ASCredentialServiceIdentifier * _Nonnull serviceIdentifier;
@property (readonly, nonatomic, nullable) NSDictionary *userInfo;
@end

#ifdef __cplusplus
}
#endif
