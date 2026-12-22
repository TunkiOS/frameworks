#pragma once
#include <os/availability.h>
#import <NetworkExtension/NEProvider.h>

@class NEVPNProtocol;
@class NETunnelNetworkSettings;
@class NEAppRule;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) NETunnelProviderError : NSInteger;
typedef enum NETunnelProviderError NETunnelProviderError;

enum API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos) NETunnelProviderError : NSInteger {
    NETunnelProviderErrorNetworkSettingsInvalid = 1,
    NETunnelProviderErrorNetworkSettingsCanceled = 2,
    NETunnelProviderErrorNetworkSettingsFailed = 3
};
enum __attribute__((enum_extensibility(open))) NETunnelProviderRoutingMethod : NSInteger;
typedef enum NETunnelProviderRoutingMethod NETunnelProviderRoutingMethod;

enum API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos) NETunnelProviderRoutingMethod : NSInteger {
    NETunnelProviderRoutingMethodDestinationIP = 1,
    NETunnelProviderRoutingMethodSourceApplication = 2,
    NETunnelProviderRoutingMethodNetworkRule API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos) = 3
};
extern NSString *const NETunnelProviderErrorDomain API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NETunnelProvider : NEProvider
- (void)handleAppMessage:(nonnull NSData *)messageData completionHandler:(nullable void (^)(NSData * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)setTunnelNetworkSettings:(nullable NETunnelNetworkSettings *)tunnelNetworkSettings completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NEVPNProtocol *protocolConfiguration API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly, nullable) NSArray<NEAppRule *> *appRules API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) NETunnelProviderRoutingMethod routingMethod API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property BOOL reasserting API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
