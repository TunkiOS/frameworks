#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorization.h>
#import <AuthenticationServices/ASAuthorizationRequest.h>

typedef NSString *ASAuthorizationOpenIDOperation API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0)) __attribute__((swift_name("ASAuthorization.OpenIDOperation"))) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const ASAuthorizationOpenIDOperation _Nonnull ASAuthorizationOperationImplicit API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const ASAuthorizationOpenIDOperation _Nonnull ASAuthorizationOperationLogin API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const ASAuthorizationOpenIDOperation _Nonnull ASAuthorizationOperationRefresh API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const ASAuthorizationOpenIDOperation _Nonnull ASAuthorizationOperationLogout API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface ASAuthorizationOpenIDRequest : ASAuthorizationRequest
@property (copy, nonatomic, nullable) NSArray<ASAuthorizationScope> *requestedScopes;
@property (copy, nonatomic, nullable) NSString *state;
@property (copy, nonatomic, nullable) NSString *nonce;
@property (copy, nonatomic) ASAuthorizationOpenIDOperation _Nonnull requestedOperation;
@end

#ifdef __cplusplus
}
#endif
