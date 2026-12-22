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

enum API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) GKMatchSendDataMode : NSInteger {
    GKMatchSendDataReliable,
    GKMatchSendDataUnreliable
};
enum __attribute__((enum_extensibility(open))) GKPlayerConnectionState : NSInteger;
typedef enum GKPlayerConnectionState GKPlayerConnectionState;

enum API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKPlayerConnectionState : NSInteger {
    GKPlayerStateUnknown,
    GKPlayerStateConnected,
    GKPlayerStateDisconnected
};

API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface GKMatch : NSObject
@property (readonly, nonatomic) NSArray<GKPlayer *> *players API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic, weak, nullable) id<GKMatchDelegate> delegate;
@property (readonly, nonatomic) NSUInteger expectedPlayerCount;
@property (readonly, nonatomic, nullable) GKMatchProperties *properties API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NSDictionary<GKPlayer *,GKMatchProperties *> *playerProperties API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1)) API_UNAVAILABLE(watchos);
- (BOOL)sendData:(nonnull NSData *)data toPlayers:(nonnull NSArray<GKPlayer *> *)players dataMode:(GKMatchSendDataMode)mode error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)sendDataToAllPlayers:(nonnull NSData *)data withDataMode:(GKMatchSendDataMode)mode error:(NSError * _Nullable * _Nullable)error;
- (void)disconnect;
- (void)chooseBestHostingPlayerWithCompletionHandler:(nonnull void (^)(GKPlayer * _Nullable))completionHandler API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)rematchWithCompletionHandler:(void (^ _Nullable)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (nullable GKVoiceChat *)voiceChatWithName:(nonnull NSString *)name API_DEPRECATED("No longer supported.", ios(4.1, 18.0), macos(10.8, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol GKMatchDelegate <NSObject>
@optional
- (void)match:(nonnull GKMatch *)match didReceiveData:(nonnull NSData *)data fromRemotePlayer:(nonnull GKPlayer *)player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)match:(nonnull GKMatch *)match didReceiveData:(nonnull NSData *)data forRecipient:(nonnull GKPlayer *)recipient fromRemotePlayer:(nonnull GKPlayer *)player API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)match:(nonnull GKMatch *)match player:(nonnull GKPlayer *)player didChangeConnectionState:(GKPlayerConnectionState)state API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)match:(nonnull GKMatch *)match didFailWithError:(nullable NSError *)error API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)match:(nonnull GKMatch *)match shouldReinviteDisconnectedPlayer:(nonnull GKPlayer *)player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)match:(nonnull GKMatch *)match didReceiveData:(nonnull NSData *)data fromPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
- (void)match:(nonnull GKMatch *)match player:(nonnull NSString *)playerID didChangeState:(GKPlayerConnectionState)state API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.8), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
- (BOOL)match:(nonnull GKMatch *)match shouldReinvitePlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

API_UNAVAILABLE(tvos, watchos)
@interface GKMatch(Obsoleted)
- (void)chooseBestHostPlayerWithCompletionHandler:(nonnull void (^)(NSString * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.9, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
- (BOOL)sendData:(nonnull NSData *)data toPlayers:(nonnull NSArray<NSString *> *)playerIDs withDataMode:(GKMatchSendDataMode)mode error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, nullable) NSArray<NSString *> *playerIDs API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
