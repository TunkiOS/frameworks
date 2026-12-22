#pragma once
#include <os/availability.h>
#include <Network/Network.h>
#ifdef __OBJC__

@class NWHostEndpoint;
@class NEFlowMetaData;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEAppProxyFlowError : NSInteger;
typedef enum NEAppProxyFlowError NEAppProxyFlowError;

enum API_AVAILABLE(macos(10.11), ios(9.0)) NEAppProxyFlowError : NSInteger {
    NEAppProxyFlowErrorNotConnected = 1,
    NEAppProxyFlowErrorPeerReset = 2,
    NEAppProxyFlowErrorHostUnreachable = 3,
    NEAppProxyFlowErrorInvalidArgument = 4,
    NEAppProxyFlowErrorAborted = 5,
    NEAppProxyFlowErrorRefused = 6,
    NEAppProxyFlowErrorTimedOut = 7,
    NEAppProxyFlowErrorInternal = 8,
    NEAppProxyFlowErrorDatagramTooLarge API_AVAILABLE(macos(10.11), ios(9.3)) API_UNAVAILABLE(watchos, tvos) = 9,
    NEAppProxyFlowErrorReadAlreadyPending API_AVAILABLE(macos(10.11), ios(9.3)) API_UNAVAILABLE(watchos, tvos) = 10
};
#else
typedef NSInteger NEAppProxyFlowError;

enum API_AVAILABLE(macos(10.11), ios(9.0)) {
    NEAppProxyFlowErrorNotConnected = 1,
    NEAppProxyFlowErrorPeerReset = 2,
    NEAppProxyFlowErrorHostUnreachable = 3,
    NEAppProxyFlowErrorInvalidArgument = 4,
    NEAppProxyFlowErrorAborted = 5,
    NEAppProxyFlowErrorRefused = 6,
    NEAppProxyFlowErrorTimedOut = 7,
    NEAppProxyFlowErrorInternal = 8,
    NEAppProxyFlowErrorDatagramTooLarge API_AVAILABLE(macos(10.11), ios(9.3)) API_UNAVAILABLE(watchos, tvos) = 9,
    NEAppProxyFlowErrorReadAlreadyPending API_AVAILABLE(macos(10.11), ios(9.3)) API_UNAVAILABLE(watchos, tvos) = 10
};
#endif
#ifdef __OBJC__
extern NSString *const _Nonnull NEAppProxyErrorDomain API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
#else
extern int *const _Nonnull NEAppProxyErrorDomain API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEAppProxyFlow : NSObject
- (void)openWithLocalFlowEndpoint:(nullable nw_endpoint_t)localEndpoint completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
- (void)openWithLocalEndpoint:(nullable NWHostEndpoint *)localEndpoint completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos, tvos);
- (void)closeReadWithError:(nullable NSError *)error API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
- (void)closeWriteWithError:(nullable NSError *)error API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos);
- (void)setMetadata:(nonnull nw_parameters_t)parameters API_AVAILABLE(macos(10.15.4)) API_UNAVAILABLE(ios, watchos, tvos);
@property (readonly) NEFlowMetaData * _Nonnull metaData API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) nw_interface_t networkInterface API_AVAILABLE(ios(13.4), macos(10.15.4)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nullable) NSString *remoteHostname API_AVAILABLE(ios(14.2), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) BOOL isBound API_AVAILABLE(ios(14.3), macos(11.1)) API_UNAVAILABLE(tvos, watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
