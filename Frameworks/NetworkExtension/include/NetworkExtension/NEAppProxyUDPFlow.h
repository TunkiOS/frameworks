#pragma once
#include <os/availability.h>
#include <Network/Network.h>
#include <NetworkExtension/NEAppProxyFlow.h>
#ifdef __OBJC__

typedef NSArray<nw_endpoint_t> NWEndpointArray;
@class NWEndpoint;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEAppProxyUDPFlow : NEAppProxyFlow
- (void)readDatagramsAndFlowEndpointsWithCompletionHandler:(nonnull void (^)(NSArray<NSData *> * _Nullable __strong, NWEndpointArray * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(none))) API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
- (void)readDatagramsWithCompletionHandler:(nonnull void (^)(NSArray<NSData *> * _Nullable __strong, NSArray<NWEndpoint *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(none))) API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos, tvos);
- (void)writeDatagrams:(nonnull NSArray<NSData *> *)datagrams sentByFlowEndpoints:(nonnull NWEndpointArray *)remoteEndpoints completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
- (void)writeDatagrams:(nonnull NSArray<NSData *> *)datagrams sentByEndpoints:(nonnull NSArray<NWEndpoint *> *)remoteEndpoints completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos, tvos);
@property (readonly, nullable) nw_endpoint_t localFlowEndpoint API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nullable) NWEndpoint *localEndpoint API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), visionos(1.0, 2.0)) API_UNAVAILABLE(tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
