#pragma once
#include <os/availability.h>
#include <NetworkExtension/NETunnelNetworkSettings.h>
#ifdef __OBJC__

@class NEIPv4Settings;
@class NEIPv6Settings;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEPacketTunnelNetworkSettingsIPFamily : NSInteger;
typedef enum NEPacketTunnelNetworkSettingsIPFamily NEPacketTunnelNetworkSettingsIPFamily;

enum __attribute__((swift_name("NEPacketTunnelNetworkSettings.IPFamily"))) API_UNAVAILABLE(macos, ios, tvos, watchos) NEPacketTunnelNetworkSettingsIPFamily : NSInteger {
    NEPacketTunnelNetworkSettingsIPFamilyNone = 0,
    NEPacketTunnelNetworkSettingsIPFamilyAny = 1,
    NEPacketTunnelNetworkSettingsIPFamilyIPv4 = 2,
    NEPacketTunnelNetworkSettingsIPFamilyIPv6 = 3
};
#else
typedef NSInteger NEPacketTunnelNetworkSettingsIPFamily;

enum __attribute__((swift_name("NEPacketTunnelNetworkSettings.IPFamily"))) API_UNAVAILABLE(macos, ios, tvos, watchos) {
    NEPacketTunnelNetworkSettingsIPFamilyNone = 0,
    NEPacketTunnelNetworkSettingsIPFamilyAny = 1,
    NEPacketTunnelNetworkSettingsIPFamilyIPv4 = 2,
    NEPacketTunnelNetworkSettingsIPFamilyIPv6 = 3
};
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEPacketTunnelNetworkSettings : NETunnelNetworkSettings
@property (copy, nullable) NEIPv4Settings *IPv4Settings API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NEIPv6Settings *IPv6Settings API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSNumber *tunnelOverheadBytes API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (copy, nullable) NSNumber *MTU API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property NEPacketTunnelNetworkSettingsIPFamily includeAllNetworks API_UNAVAILABLE(ios, macos, tvos, watchos);
@property NEPacketTunnelNetworkSettingsIPFamily excludeLocalNetworks API_UNAVAILABLE(ios, macos, tvos, watchos);
@property BOOL excludeCellularServices API_UNAVAILABLE(ios, macos, tvos, watchos);
@property BOOL excludeAPNs API_UNAVAILABLE(ios, macos, tvos, watchos);
@property BOOL excludeDeviceCommunication API_UNAVAILABLE(ios, macos, tvos, watchos);
@property BOOL enforceRoutes API_UNAVAILABLE(ios, macos, tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
