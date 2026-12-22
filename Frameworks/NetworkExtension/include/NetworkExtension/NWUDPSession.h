#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) NWUDPSessionState : NSInteger;
typedef enum NWUDPSessionState NWUDPSessionState;

enum API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos) NWUDPSessionState : NSInteger {
    NWUDPSessionStateInvalid = 0,
    NWUDPSessionStateWaiting = 1,
    NWUDPSessionStatePreparing = 2,
    NWUDPSessionStateReady = 3,
    NWUDPSessionStateFailed = 4,
    NWUDPSessionStateCancelled = 5
};
#else

enum API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos) {
    NWUDPSessionStateInvalid = 0,
    NWUDPSessionStateWaiting = 1,
    NWUDPSessionStatePreparing = 2,
    NWUDPSessionStateReady = 3,
    NWUDPSessionStateFailed = 4,
    NWUDPSessionStateCancelled = 5
};
#endif
#ifdef __OBJC__

API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos)
@interface NWUDPSession : NSObject
- (nonnull instancetype)initWithUpgradeForSession:(nonnull NWUDPSession *)session API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NWUDPSessionState state API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, atomic) NWEndpoint *endpoint API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NWEndpoint *resolvedEndpoint API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, getter=isViable, nonatomic) BOOL viable API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) BOOL hasBetterPath API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NWPath *currentPath API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)tryNextResolvedEndpoint API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) NSUInteger maximumDatagramLength API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)setReadHandler:(nonnull void (^)(NSArray<NSData *> * _Nullable __strong, NSError * _Nullable))handler maxDatagrams:(NSUInteger)maxDatagrams API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)writeMultipleDatagrams:(nonnull NSArray<NSData *> *)datagramArray completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async(none))) API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)writeDatagram:(nonnull NSData *)datagram completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async(none))) API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)cancel API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@end

#endif

#ifdef __cplusplus
}
#endif
