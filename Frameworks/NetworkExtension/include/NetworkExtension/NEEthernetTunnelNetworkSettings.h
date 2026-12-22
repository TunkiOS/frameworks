#pragma once
#include <os/availability.h>
#include <NetworkExtension/NEPacketTunnelNetworkSettings.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos)
@interface NEEthernetTunnelNetworkSettings : NEPacketTunnelNetworkSettings
- (nonnull instancetype)initWithTunnelRemoteAddress:(nonnull NSString *)address ethernetAddress:(nonnull NSString *)ethernetAddress mtu:(NSInteger)mtu API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos);
@property (readonly) NSString *ethernetAddress API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
