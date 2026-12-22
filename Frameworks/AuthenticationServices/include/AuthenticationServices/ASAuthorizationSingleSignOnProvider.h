#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <AuthenticationServices/ASAuthorizationProvider.h>
#import <AuthenticationServices/ASAuthorizationSingleSignOnRequest.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationSingleSignOnProvider : NSObject <ASAuthorizationProvider>
+ (nonnull instancetype)authorizationProviderWithIdentityProviderURL:(nonnull NSURL *)url __attribute__((swift_name("init(identityProvider:)")));
- (nonnull ASAuthorizationSingleSignOnRequest *)createRequest;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) NSURL * _Nonnull url;
@property (readonly, assign, nonatomic) BOOL canPerformAuthorization;
@end

#ifdef __cplusplus
}
#endif
