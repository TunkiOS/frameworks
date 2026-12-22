#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationRequest.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(15.0), watchos(6.0))
@interface ASAuthorizationPasswordRequest : ASAuthorizationRequest
@end

#ifdef __cplusplus
}
#endif
