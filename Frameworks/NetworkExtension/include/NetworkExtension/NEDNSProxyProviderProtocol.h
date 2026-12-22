#pragma once
#include <os/availability.h>
#include <NetworkExtension/NEVPNProtocol.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.13), ios(11.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEDNSProxyProviderProtocol : NEVPNProtocol
@property (copy, nullable) NSDictionary<NSString *,id> *providerConfiguration API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSString *providerBundleIdentifier API_AVAILABLE(ios(11.0), macos(10.13)) API_UNAVAILABLE(tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
