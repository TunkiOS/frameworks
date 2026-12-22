#pragma once
#include <os/availability.h>
#ifdef __OBJC__

@class NEPacket;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface NEPacketTunnelFlow : NSObject
- (void)readPacketsWithCompletionHandler:(nonnull void (^)(NSArray<NSData *> * _Nonnull __strong, NSArray<NSNumber *> * _Nonnull))completionHandler API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (BOOL)writePackets:(nonnull NSArray<NSData *> *)packets withProtocols:(nonnull NSArray<NSNumber *> *)protocols API_AVAILABLE(macos(10.11), ios(9.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (void)readPacketObjectsWithCompletionHandler:(nonnull void (^)(NSArray<NEPacket *> * _Nonnull))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), tvos(17.0)) API_UNAVAILABLE(watchos);
- (BOOL)writePacketObjects:(nonnull NSArray<NEPacket *> *)packets API_AVAILABLE(macos(10.12), ios(10.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@end

#else
int (BOOL);
int (BOOL);
#endif

#ifdef __cplusplus
}
#endif
