#pragma once
#include <os/availability.h>
#include <Network/Network.h>
#include <NetworkExtension/NEAppProxyFlow.h>
#ifdef __OBJC__

@class NWEndpoint;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEAppProxyTCPFlow : NEAppProxyFlow
- (void)readDataWithCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(none))) API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
- (void)writeData:(nonnull NSData *)data withCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
@property (readonly) nw_endpoint_t _Nonnull remoteFlowEndpoint API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) NWEndpoint * _Nonnull remoteEndpoint API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), visionos(1.0, 2.0)) API_UNAVAILABLE(tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
