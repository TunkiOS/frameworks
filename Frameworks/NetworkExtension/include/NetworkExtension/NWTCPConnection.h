#pragma once
#include <os/availability.h>
#include <Security/Security.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) NWTCPConnectionState : NSInteger;
typedef enum NWTCPConnectionState NWTCPConnectionState;

enum API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos) NWTCPConnectionState : NSInteger {
    NWTCPConnectionStateInvalid = 0,
    NWTCPConnectionStateConnecting = 1,
    NWTCPConnectionStateWaiting = 2,
    NWTCPConnectionStateConnected = 3,
    NWTCPConnectionStateDisconnected = 4,
    NWTCPConnectionStateCancelled = 5
};
#else

enum API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos) {
    NWTCPConnectionStateInvalid = 0,
    NWTCPConnectionStateConnecting = 1,
    NWTCPConnectionStateWaiting = 2,
    NWTCPConnectionStateConnected = 3,
    NWTCPConnectionStateDisconnected = 4,
    NWTCPConnectionStateCancelled = 5
};
#endif
#ifdef __OBJC__

API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos)
@interface NWTCPConnection : NSObject
- (nonnull instancetype)initWithUpgradeForConnection:(nonnull NWTCPConnection *)connection API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NWTCPConnectionState state API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, getter=isViable, nonatomic) BOOL viable API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) BOOL hasBetterPath API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NWEndpoint *endpoint API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NWPath *connectedPath API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NWEndpoint *localAddress API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NWEndpoint *remoteAddress API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NSData *txtRecord API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NSError *error API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)cancel API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)readLength:(NSUInteger)length completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_async(none))) API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)readMinimumLength:(NSUInteger)minimum maximumLength:(NSUInteger)maximum completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_async(none))) API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)write:(nonnull NSData *)data completionHandler:(nonnull void (^)(NSError * _Nullable))completion __attribute__((swift_async(none))) API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)writeClose API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@end

API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos)
@protocol NWTCPConnectionAuthenticationDelegate <NSObject>
@optional
- (BOOL)shouldProvideIdentityForConnection:(nonnull NWTCPConnection *)connection API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)provideIdentityForConnection:(nonnull NWTCPConnection *)connection completionHandler:(nonnull void (^)(SecIdentityRef _Nonnull, NSArray<id> * _Nonnull))completion __attribute__((swift_async(none))) API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (BOOL)shouldEvaluateTrustForConnection:(nonnull NWTCPConnection *)connection API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)evaluateTrustForConnection:(nonnull NWTCPConnection *)connection peerCertificateChain:(nonnull NSArray<id> *)peerCertificateChain completionHandler:(nonnull void (^)(SecTrustRef _Nonnull))completion __attribute__((swift_async(none))) API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@end

#else
int (BOOL);
#endif

#ifdef __cplusplus
}
#endif
