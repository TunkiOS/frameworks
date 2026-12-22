#pragma once
#include <os/availability.h>
#import <NetworkExtension/NEPacketTunnelProvider.h>
#import <Network/Network.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos)
@interface NEEthernetTunnelProvider : NEPacketTunnelProvider
@end

#ifdef __cplusplus
}
#endif
