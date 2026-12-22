#pragma once
#include <os/availability.h>
#import <Network/Network.h>
#import <NetworkExtension/NEFilterProvider.h>
#import <NetworkExtension/NENetworkRule.h>

@class NEFilterPacketSet;
@class NEPacket;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos)
@interface NEFilterPacketContext : NSObject
@end

enum __attribute__((enum_extensibility(open))) NEFilterPacketProviderVerdict : NSInteger;
typedef enum NEFilterPacketProviderVerdict NEFilterPacketProviderVerdict;

enum __attribute__((swift_name("NEFilterPacketProvider.Verdict"))) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) NEFilterPacketProviderVerdict : NSInteger {
    NEFilterPacketProviderVerdictAllow = 0,
    NEFilterPacketProviderVerdictDrop = 1,
    NEFilterPacketProviderVerdictDelay = 2
};
typedef NEFilterPacketProviderVerdict (^NEFilterPacketHandler)(NEFilterPacketContext * _Nonnull __strong, nw_interface_t _Nonnull __strong, NETrafficDirection, const void * _Nonnull, const size_t) API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);

API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos)
@interface NEFilterPacketProvider : NEFilterProvider
@property (strong, nullable) NEFilterPacketHandler packetHandler API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
- (nonnull NEPacket *)delayCurrentPacket:(nonnull NEFilterPacketContext *)context API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
- (void)allowPacket:(nonnull NEPacket *)packet API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
