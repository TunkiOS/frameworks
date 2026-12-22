#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPasswordRequest.h>
#import <AuthenticationServices/ASAuthorizationProvider.h>
#import <AuthenticationServices/ASFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(15.0), watchos(6.0))
@interface ASAuthorizationPasswordProvider : NSObject <ASAuthorizationProvider>
- (nonnull ASAuthorizationPasswordRequest *)createRequest;
@end

#ifdef __cplusplus
}
#endif
