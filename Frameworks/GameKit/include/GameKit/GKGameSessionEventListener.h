#pragma once
#include <os/availability.h>
#import <GameKit/GKGameSession.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.0, 12.0), macos(10.12, 10.14), tvos(10.0, 12.0)) API_UNAVAILABLE(watchos)
@protocol GKGameSessionEventListener <NSObject>
@optional
- (void)session:(nonnull GKGameSession *)session didAddPlayer:(nonnull GKCloudPlayer *)player;
- (void)session:(nonnull GKGameSession *)session didRemovePlayer:(nonnull GKCloudPlayer *)player;
- (void)session:(nonnull GKGameSession *)session player:(nonnull GKCloudPlayer *)player didChangeConnectionState:(GKConnectionState)newState;
- (void)session:(nonnull GKGameSession *)session player:(nonnull GKCloudPlayer *)player didSaveData:(nonnull NSData *)data;
- (void)session:(nonnull GKGameSession *)session didReceiveData:(nonnull NSData *)data fromPlayer:(nonnull GKCloudPlayer *)player;
- (void)session:(nonnull GKGameSession *)session didReceiveMessage:(nonnull NSString *)message withData:(nonnull NSData *)data fromPlayer:(nonnull GKCloudPlayer *)player;
@end

@interface GKGameSession(GKGameSessionEventListener)
+ (void)addEventListener:(nonnull NSObject<GKGameSessionEventListener> *)listener __attribute__((swift_name("add(listener:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 12.0), tvos(10.0, 12.0), macos(10.12, 10.14)) API_UNAVAILABLE(watchos);
+ (void)removeEventListener:(nonnull NSObject<GKGameSessionEventListener> *)listener __attribute__((swift_name("remove(listener:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 12.0), tvos(10.0, 12.0), macos(10.12, 10.14)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
