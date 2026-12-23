#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>

@class GKVoiceChat;
@class GKPlayer;
@class GKLocalPlayer;
@class GKThreadsafeDictionary;
@protocol GKMatchDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKMatchSendDataMode : NSInteger;
typedef enum GKMatchSendDataMode GKMatchSendDataMode;

/// How sure it is that data arrives.
enum API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) GKMatchSendDataMode : NSInteger {
    /// It arrives, and in order.
    GKMatchSendDataReliable,
    /// It can be lost, but is fast.
    GKMatchSendDataUnreliable
};
enum __attribute__((enum_extensibility(open))) GKPlayerConnectionState : NSInteger;
typedef enum GKPlayerConnectionState GKPlayerConnectionState;

/// Whether a player is there.
enum API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKPlayerConnectionState : NSInteger {
    /// It isn't known.
    GKPlayerStateUnknown,
    /// They are.
    GKPlayerStateConnected,
    /// They aren't.
    GKPlayerStateDisconnected
};

/// Players who play at the same time.
API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface GKMatch : NSObject
/// The others.
@property (readonly, nonatomic) NSArray<GKPlayer *> *players API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Follows the match.
@property (nonatomic, weak, nullable) id<GKMatchDelegate> delegate;
/// How many are still to come.
@property (readonly, nonatomic) NSUInteger expectedPlayerCount;
/// What the player was found by.
@property (readonly, nonatomic, nullable) GKMatchProperties *properties API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1)) API_UNAVAILABLE(watchos);
/// What the others were found by.
@property (readonly, nonatomic, nullable) NSDictionary<GKPlayer *,GKMatchProperties *> *playerProperties API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Sends data to some players, and returns whether it is on its way.
- (BOOL)sendData:(nonnull NSData *)data toPlayers:(nonnull NSArray<GKPlayer *> *)players dataMode:(GKMatchSendDataMode)mode error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Sends data to all players, and returns whether it is on its way.
- (BOOL)sendDataToAllPlayers:(nonnull NSData *)data withDataMode:(GKMatchSendDataMode)mode error:(NSError * _Nullable * _Nullable)error;
/// Leaves the match.
- (void)disconnect;
/// Finds who has the best connection, or gives nil.
- (void)chooseBestHostingPlayerWithCompletionHandler:(nonnull void (^)(GKPlayer * _Nullable))completionHandler API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Makes a new match with the same players.
- (void)rematchWithCompletionHandler:(void (^ _Nullable)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Makes a voice chat with those who use the same name, or returns nil.
- (nullable GKVoiceChat *)voiceChatWithName:(nonnull NSString *)name API_DEPRECATED("No longer supported.", ios(4.1, 18.0), macos(10.8, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@end

/// Follows a match.
API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol GKMatchDelegate <NSObject>
@optional
/// Someone has sent data.
- (void)match:(nonnull GKMatch *)match didReceiveData:(nonnull NSData *)data fromRemotePlayer:(nonnull GKPlayer *)player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Someone has sent data to a player.
- (void)match:(nonnull GKMatch *)match didReceiveData:(nonnull NSData *)data forRecipient:(nonnull GKPlayer *)recipient fromRemotePlayer:(nonnull GKPlayer *)player API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Someone is there, or no longer is.
- (void)match:(nonnull GKMatch *)match player:(nonnull GKPlayer *)player didChangeConnectionState:(GKPlayerConnectionState)state API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// There is no connection to anyone.
- (void)match:(nonnull GKMatch *)match didFailWithError:(nullable NSError *)error API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether to ask someone who is gone to come back.
- (BOOL)match:(nonnull GKMatch *)match shouldReinviteDisconnectedPlayer:(nonnull GKPlayer *)player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Someone has sent data, by their identifier.
- (void)match:(nonnull GKMatch *)match didReceiveData:(nonnull NSData *)data fromPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
/// Someone is there, or no longer is, by their identifier.
- (void)match:(nonnull GKMatch *)match player:(nonnull NSString *)playerID didChangeState:(GKPlayerConnectionState)state API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.8), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether to ask someone who is gone to come back, by their identifier.
- (BOOL)match:(nonnull GKMatch *)match shouldReinvitePlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// Ways that are gone.
API_UNAVAILABLE(tvos, watchos)
@interface GKMatch(Obsoleted)
/// Finds who has the best connection, by their identifier.
- (void)chooseBestHostPlayerWithCompletionHandler:(nonnull void (^)(NSString * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.9, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
/// Sends data to some players by their identifiers.
- (BOOL)sendData:(nonnull NSData *)data toPlayers:(nonnull NSArray<NSString *> *)playerIDs withDataMode:(GKMatchSendDataMode)mode error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
/// What tells players from others, the older way.
@property (readonly, nonatomic, nullable) NSArray<NSString *> *playerIDs API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
