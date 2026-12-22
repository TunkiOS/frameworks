#pragma once
#include <os/availability.h>
#import <Network/Network.h>
#import <NetworkExtension/NETunnelProvider.h>

@class NEAppProxyFlow;
@class NEAppProxyUDPFlow;
@class NWEndpoint;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEAppProxyProvider : NETunnelProvider
- (void)startProxyWithOptions:(nullable NSDictionary<NSString *,id> *)options completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
- (void)stopProxyWithReason:(NEProviderStopReason)reason completionHandler:(nonnull void (^)(void))completionHandler API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
- (void)cancelProxyWithError:(nullable NSError *)error API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
- (BOOL)handleNewFlow:(nonnull NEAppProxyFlow *)flow API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
- (BOOL)handleNewUDPFlow:(nonnull NEAppProxyUDPFlow *)flow initialRemoteFlowEndpoint:(nonnull nw_endpoint_t)remoteEndpoint API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
- (BOOL)handleNewUDPFlow:(nonnull NEAppProxyUDPFlow *)flow initialRemoteEndpoint:(nonnull NWEndpoint *)remoteEndpoint API_DEPRECATED("No longer supported.", macos(10.15, 15.0), ios(13.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
