#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASWebAuthenticationSessionWebBrowserSessionHandling.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What a web browser gets the sessions of other programs from. There never are any.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos)
@interface ASWebAuthenticationSessionWebBrowserSessionManager : NSObject
/// The one manager.
@property (readonly, nonatomic, class) ASWebAuthenticationSessionWebBrowserSessionManager * _Nonnull sharedManager;
/// What sessions are given to.
@property (nonatomic) id<ASWebAuthenticationSessionWebBrowserSessionHandling> _Nonnull sessionHandler;
/// Always false.
@property (readonly, nonatomic) BOOL wasLaunchedByAuthenticationServices;
@end

#ifdef __cplusplus
}
#endif
