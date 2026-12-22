#pragma once
#include <os/availability.h>
#import <NetworkExtension/NEAppProxyProvider.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos)
@interface NETransparentProxyProvider : NEAppProxyProvider
@end

#ifdef __cplusplus
}
#endif
