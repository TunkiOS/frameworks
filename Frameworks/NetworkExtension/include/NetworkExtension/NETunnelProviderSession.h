#pragma once
#include <os/availability.h>
#include <NetworkExtension/NEVPNConnection.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NETunnelProviderSession : NEVPNConnection
- (BOOL)startTunnelWithOptions:(nullable NSDictionary<NSString *,id> *)options andReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)stopTunnel API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (BOOL)sendProviderMessage:(nonnull NSData *)messageData returnError:(NSError * _Nullable * _Nullable)error responseHandler:(nullable void (^)(NSData * _Nullable))responseHandler API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#else
int (BOOL);
#endif

#ifdef __cplusplus
}
#endif
