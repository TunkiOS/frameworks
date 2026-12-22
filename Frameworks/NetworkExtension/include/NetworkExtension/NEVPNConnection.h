#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class NEVPNManager;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEVPNStatus : NSInteger;
typedef enum NEVPNStatus NEVPNStatus;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEVPNStatus : NSInteger {
    NEVPNStatusInvalid = 0,
    NEVPNStatusDisconnected = 1,
    NEVPNStatusConnecting = 2,
    NEVPNStatusConnected = 3,
    NEVPNStatusReasserting = 4,
    NEVPNStatusDisconnecting = 5
};
#else
typedef NSInteger NEVPNStatus;

enum API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEVPNStatusInvalid = 0,
    NEVPNStatusDisconnected = 1,
    NEVPNStatusConnecting = 2,
    NEVPNStatusConnected = 3,
    NEVPNStatusReasserting = 4,
    NEVPNStatusDisconnecting = 5
};
#endif
#ifdef __OBJC__
extern NSString *const NEVPNStatusDidChangeNotification API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#else
extern int *const NEVPNStatusDidChangeNotification API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#endif
#ifdef __OBJC__
extern NSString *const NEVPNConnectionStartOptionUsername API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#else
extern int *const NEVPNConnectionStartOptionUsername API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#endif
#ifdef __OBJC__
extern NSString *const NEVPNConnectionStartOptionPassword API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#else
extern int *const NEVPNConnectionStartOptionPassword API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) NEVPNConnectionError : NSInteger;
typedef enum NEVPNConnectionError NEVPNConnectionError;

enum API_AVAILABLE(macos(13.0), ios(16.0), tvos(17.0)) API_UNAVAILABLE(watchos) NEVPNConnectionError : NSInteger {
    NEVPNConnectionErrorOverslept = 1,
    NEVPNConnectionErrorNoNetworkAvailable = 2,
    NEVPNConnectionErrorUnrecoverableNetworkChange = 3,
    NEVPNConnectionErrorConfigurationFailed = 4,
    NEVPNConnectionErrorServerAddressResolutionFailed = 5,
    NEVPNConnectionErrorServerNotResponding = 6,
    NEVPNConnectionErrorServerDead = 7,
    NEVPNConnectionErrorAuthenticationFailed = 8,
    NEVPNConnectionErrorClientCertificateInvalid = 9,
    NEVPNConnectionErrorClientCertificateNotYetValid = 10,
    NEVPNConnectionErrorClientCertificateExpired = 11,
    NEVPNConnectionErrorPluginFailed = 12,
    NEVPNConnectionErrorConfigurationNotFound = 13,
    NEVPNConnectionErrorPluginDisabled = 14,
    NEVPNConnectionErrorNegotiationFailed = 15,
    NEVPNConnectionErrorServerDisconnected = 16,
    NEVPNConnectionErrorServerCertificateInvalid = 17,
    NEVPNConnectionErrorServerCertificateNotYetValid = 18,
    NEVPNConnectionErrorServerCertificateExpired = 19
};
#else
typedef NSInteger NEVPNConnectionError;

enum API_AVAILABLE(macos(13.0), ios(16.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    NEVPNConnectionErrorOverslept = 1,
    NEVPNConnectionErrorNoNetworkAvailable = 2,
    NEVPNConnectionErrorUnrecoverableNetworkChange = 3,
    NEVPNConnectionErrorConfigurationFailed = 4,
    NEVPNConnectionErrorServerAddressResolutionFailed = 5,
    NEVPNConnectionErrorServerNotResponding = 6,
    NEVPNConnectionErrorServerDead = 7,
    NEVPNConnectionErrorAuthenticationFailed = 8,
    NEVPNConnectionErrorClientCertificateInvalid = 9,
    NEVPNConnectionErrorClientCertificateNotYetValid = 10,
    NEVPNConnectionErrorClientCertificateExpired = 11,
    NEVPNConnectionErrorPluginFailed = 12,
    NEVPNConnectionErrorConfigurationNotFound = 13,
    NEVPNConnectionErrorPluginDisabled = 14,
    NEVPNConnectionErrorNegotiationFailed = 15,
    NEVPNConnectionErrorServerDisconnected = 16,
    NEVPNConnectionErrorServerCertificateInvalid = 17,
    NEVPNConnectionErrorServerCertificateNotYetValid = 18,
    NEVPNConnectionErrorServerCertificateExpired = 19
};
#endif
#ifdef __OBJC__
extern NSString *const NEVPNConnectionErrorDomain API_AVAILABLE(macos(13.0), ios(16.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#else
extern int *const NEVPNConnectionErrorDomain API_AVAILABLE(macos(13.0), ios(16.0), tvos(17.0)) API_UNAVAILABLE(watchos);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEVPNConnection : NSObject
- (BOOL)startVPNTunnelAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (BOOL)startVPNTunnelWithOptions:(nullable NSDictionary<NSString *,NSObject *> *)options andReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)stopVPNTunnel API_AVAILABLE(macos(10.11), ios(8.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)fetchLastDisconnectErrorWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))handler API_AVAILABLE(macos(13.0), ios(16.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NEVPNStatus status API_AVAILABLE(ios(8.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly, nullable) NSDate *connectedDate API_AVAILABLE(ios(9.0), macos(10.11), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (readonly) NEVPNManager *manager API_AVAILABLE(ios(10.0), macos(10.12), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#else
int (BOOL);
#endif

#ifdef __cplusplus
}
#endif
