#pragma once
#include <os/availability.h>
#import <GameKit/GKGameSession.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Follows sessions in the cloud.
API_DEPRECATED("No longer supported.", ios(10.0, 12.0), macos(10.12, 10.14), tvos(10.0, 12.0)) API_UNAVAILABLE(watchos)
@protocol GKGameSessionEventListener <NSObject>
@optional
/// Someone has joined.
- (void)session:(nonnull GKGameSession *)session didAddPlayer:(nonnull GKCloudPlayer *)player;
/// Someone has left.
- (void)session:(nonnull GKGameSession *)session didRemovePlayer:(nonnull GKCloudPlayer *)player;
/// Someone is there, or no longer is.
- (void)session:(nonnull GKGameSession *)session player:(nonnull GKCloudPlayer *)player didChangeConnectionState:(GKConnectionState)newState;
/// Someone has saved.
- (void)session:(nonnull GKGameSession *)session player:(nonnull GKCloudPlayer *)player didSaveData:(nonnull NSData *)data;
/// Someone has sent data.
- (void)session:(nonnull GKGameSession *)session didReceiveData:(nonnull NSData *)data fromPlayer:(nonnull GKCloudPlayer *)player;
/// Someone has sent a message.
- (void)session:(nonnull GKGameSession *)session didReceiveMessage:(nonnull NSString *)message withData:(nonnull NSData *)data fromPlayer:(nonnull GKCloudPlayer *)player;
@end

/// Who follows sessions.
@interface GKGameSession(GKGameSessionEventListener)
/// Adds someone to be told.
+ (void)addEventListener:(nonnull NSObject<GKGameSessionEventListener> *)listener __attribute__((swift_name("add(listener:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 12.0), tvos(10.0, 12.0), macos(10.12, 10.14)) API_UNAVAILABLE(watchos);
/// Removes someone who is told.
+ (void)removeEventListener:(nonnull NSObject<GKGameSessionEventListener> *)listener __attribute__((swift_name("remove(listener:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 12.0), tvos(10.0, 12.0), macos(10.12, 10.14)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
