#pragma once
#include <os/availability.h>
#include <NetworkExtension/NEVPNProtocol.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NETunnelProviderProtocol : NEVPNProtocol
@property (copy, nullable) NSDictionary<NSString *,id> *providerConfiguration API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *providerBundleIdentifier API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
