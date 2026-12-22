#pragma once
#include <os/availability.h>
#include <NetworkExtension/NEProxySettings.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEVPNProtocol : NSObject <NSCopying, NSSecureCoding>
@property (copy, nullable) NSString *serverAddress API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *username API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSData *passwordReference API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSData *identityReference API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSData *identityData API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *identityDataPassword API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL disconnectOnSleep API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NEProxySettings *proxySettings API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property BOOL includeAllNetworks API_AVAILABLE(ios(14.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property BOOL excludeLocalNetworks API_AVAILABLE(ios(14.2), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property BOOL excludeCellularServices API_AVAILABLE(ios(16.4), macos(13.3)) API_UNAVAILABLE(tvos, watchos);
@property BOOL excludeAPNs API_AVAILABLE(ios(16.4), macos(13.3)) API_UNAVAILABLE(tvos, watchos);
@property BOOL excludeDeviceCommunication API_AVAILABLE(ios(17.4), macos(14.4)) API_UNAVAILABLE(tvos, watchos);
@property BOOL enforceRoutes API_AVAILABLE(ios(14.2), macos(11.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSString *sliceUUID API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
