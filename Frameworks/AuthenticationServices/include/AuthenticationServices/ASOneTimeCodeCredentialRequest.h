#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASCredentialRequest.h>

@class ASOneTimeCodeCredentialIdentity;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASOneTimeCodeCredentialRequest : NSObject <ASCredentialRequest>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASOneTimeCodeCredentialIdentity *)credentialIdentity __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
