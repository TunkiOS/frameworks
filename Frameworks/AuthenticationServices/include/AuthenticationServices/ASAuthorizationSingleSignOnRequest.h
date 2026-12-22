#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationOpenIDRequest.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), macCatalyst(13.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationSingleSignOnRequest : ASAuthorizationOpenIDRequest
@property (copy, nonatomic) NSArray<NSURLQueryItem *> * _Nonnull authorizationOptions;
@property (getter=isUserInterfaceEnabled, nonatomic) BOOL userInterfaceEnabled API_AVAILABLE(ios(15.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
