#pragma once
#include <os/availability.h>

@class LAContext;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos)
@protocol ASAuthorizationWebBrowserExternallyAuthenticatableRequest <NSObject>
@property (nonatomic, nullable) LAContext *authenticatedContext;
@end

#ifdef __cplusplus
}
#endif
