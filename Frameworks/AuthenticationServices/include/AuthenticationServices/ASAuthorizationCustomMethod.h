#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AuthenticationServices/ASFoundation.h>

typedef NSString *ASAuthorizationCustomMethod __attribute__((swift_wrapper(enum))) API_AVAILABLE(tvos(15.0)) API_UNAVAILABLE(ios, macos, watchos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const ASAuthorizationCustomMethod ASAuthorizationCustomMethodVideoSubscriberAccount API_AVAILABLE(tvos(15.0)) API_UNAVAILABLE(ios, macos, watchos);
__attribute__((visibility("default"))) extern const ASAuthorizationCustomMethod ASAuthorizationCustomMethodRestorePurchase API_AVAILABLE(tvos(15.0)) API_UNAVAILABLE(ios, macos, watchos);
__attribute__((visibility("default"))) extern const ASAuthorizationCustomMethod ASAuthorizationCustomMethodOther API_AVAILABLE(tvos(15.0)) API_UNAVAILABLE(ios, macos, watchos);

#ifdef __cplusplus
}
#endif
