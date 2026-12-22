#pragma once
#include <os/availability.h>

@class NEDNSSettings;
@class NEProxySettings;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NETunnelNetworkSettings : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithTunnelRemoteAddress:(nonnull NSString *)address API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NSString *tunnelRemoteAddress API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NEDNSSettings *DNSSettings API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NEProxySettings *proxySettings API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
