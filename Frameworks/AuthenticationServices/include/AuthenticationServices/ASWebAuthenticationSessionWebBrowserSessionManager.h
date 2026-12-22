#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASWebAuthenticationSessionWebBrowserSessionHandling.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos)
@interface ASWebAuthenticationSessionWebBrowserSessionManager : NSObject
@property (readonly, nonatomic, class) ASWebAuthenticationSessionWebBrowserSessionManager * _Nonnull sharedManager;
@property (nonatomic) id<ASWebAuthenticationSessionWebBrowserSessionHandling> _Nonnull sessionHandler;
@property (readonly, nonatomic) BOOL wasLaunchedByAuthenticationServices;
@end

#ifdef __cplusplus
}
#endif
