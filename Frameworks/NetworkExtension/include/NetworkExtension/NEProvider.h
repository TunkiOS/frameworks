#pragma once
#include <os/availability.h>
#import <Foundation/NSObjCRuntime.h>

@class NWTCPConnection;
@class NWTLSParameters;
@class NWUDPSession;
@class NWEndpoint;
@class NWHostEndpoint;
@class NWPath;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) NEProviderStopReason : NSInteger;
typedef enum NEProviderStopReason NEProviderStopReason;

enum API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEProviderStopReason : NSInteger {
    NEProviderStopReasonNone = 0,
    NEProviderStopReasonUserInitiated = 1,
    NEProviderStopReasonProviderFailed = 2,
    NEProviderStopReasonNoNetworkAvailable = 3,
    NEProviderStopReasonUnrecoverableNetworkChange = 4,
    NEProviderStopReasonProviderDisabled = 5,
    NEProviderStopReasonAuthenticationCanceled = 6,
    NEProviderStopReasonConfigurationFailed = 7,
    NEProviderStopReasonIdleTimeout = 8,
    NEProviderStopReasonConfigurationDisabled = 9,
    NEProviderStopReasonConfigurationRemoved = 10,
    NEProviderStopReasonSuperceded = 11,
    NEProviderStopReasonUserLogout = 12,
    NEProviderStopReasonUserSwitch = 13,
    NEProviderStopReasonConnectionFailed = 14,
    NEProviderStopReasonSleep API_AVAILABLE(macos(10.15), ios(13.0), tvos(17.0)) = 15,
    NEProviderStopReasonAppUpdate API_AVAILABLE(macos(10.15), ios(13.0), tvos(17.0)) = 16,
    NEProviderStopReasonInternalError API_AVAILABLE(macos(15.1), ios(18.1), tvos(18.1)) = 17
};

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEProvider : NSObject
- (void)sleepWithCompletionHandler:(nonnull void (^)(void))completionHandler API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)wake API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (nonnull NWTCPConnection *)createTCPConnectionToEndpoint:(nonnull NWEndpoint *)remoteEndpoint enableTLS:(BOOL)enableTLS TLSParameters:(nullable NWTLSParameters *)TLSParameters delegate:(nullable id)delegate API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (nonnull NWUDPSession *)createUDPSessionToEndpoint:(nonnull NWEndpoint *)remoteEndpoint fromEndpoint:(nullable NWHostEndpoint *)localEndpoint API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)displayMessage:(nonnull NSString *)message completionHandler:(nonnull void (^)(BOOL))completionHandler API_DEPRECATED("No longer supported.", macos(10.12, 10.14), ios(10.0, 12.0)) API_UNAVAILABLE(watchos, tvos);
+ (void)startSystemExtensionMode API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
@property (readonly, nullable) NWPath *defaultPath API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
