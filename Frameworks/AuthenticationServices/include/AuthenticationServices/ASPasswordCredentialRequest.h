#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASCredentialRequest.h>

@class ASPasswordCredentialIdentity;

#ifdef __cplusplus
extern "C" {
#endif

/// Asks for a password.
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macCatalyst(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasswordCredentialRequest : NSObject <ASCredentialRequest>
- (nonnull instancetype)init __attribute__((unavailable));
/// A request for the password of an identity, which it copies.
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASPasswordCredentialIdentity *)credentialIdentity __attribute__((objc_designated_initializer));
/// Makes a request.
+ (nonnull instancetype)requestWithCredentialIdentity:(nonnull ASPasswordCredentialIdentity *)credentialIdentity;
@end

#ifdef __cplusplus
}
#endif
