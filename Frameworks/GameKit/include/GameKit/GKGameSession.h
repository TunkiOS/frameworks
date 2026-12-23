#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>

@class GKCloudPlayer;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKConnectionState : NSInteger;
typedef enum GKConnectionState GKConnectionState;

/// Whether someone is there.
enum API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0), watchos(3.0)) GKConnectionState : NSInteger {
    /// They aren't.
    GKConnectionStateNotConnected,
    /// They are.
    GKConnectionStateConnected
};
enum __attribute__((enum_extensibility(open))) GKTransportType : NSInteger;
typedef enum GKTransportType GKTransportType;

/// How sure it is that data arrives.
enum API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0), watchos(3.0)) GKTransportType : NSInteger {
    /// It can be lost, but is fast.
    GKTransportTypeUnreliable,
    /// It arrives, and in order.
    GKTransportTypeReliable
};

/// A game that players share in the cloud, the older way.
API_DEPRECATED("No longer supported.", ios(10.0, 12.0), tvos(10.0, 12.0), macos(10.12, 10.14)) API_UNAVAILABLE(watchos)
@interface GKGameSession : NSObject
/// What tells it from others.
@property (readonly, nonatomic) NSString * _Nonnull identifier;
/// The title.
@property (readonly, nonatomic) NSString * _Nonnull title;
/// Who has made it.
@property (readonly, nonatomic) GKCloudPlayer * _Nonnull owner;
/// Who is in it.
@property (readonly, nonatomic) NSArray<GKCloudPlayer *> * _Nonnull players;
/// When its data was last changed.
@property (readonly, nonatomic) NSDate * _Nonnull lastModifiedDate;
/// Who last changed its data.
@property (readonly, nonatomic) GKCloudPlayer * _Nonnull lastModifiedPlayer;
/// How many can be there at once.
@property (readonly, nonatomic) NSInteger maxNumberOfConnectedPlayers;
/// Whose programs have a number on their icon because of it.
@property (readonly, nonatomic) NSArray<GKCloudPlayer *> * _Nonnull badgedPlayers;
/// Makes one.
+ (void)createSessionInContainer:(NSString * _Nullable)containerName withTitle:(nonnull NSString *)title maxConnectedPlayers:(NSInteger)maxPlayers completionHandler:(nonnull void (^)(GKGameSession * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Fetches all of the player's.
+ (void)loadSessionsInContainer:(NSString * _Nullable)containerName completionHandler:(nonnull void (^)(NSArray<GKGameSession *> * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Fetches one.
+ (void)loadSessionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(GKGameSession * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Deletes one.
+ (void)removeSessionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
/// Fetches a link that others can join with.
- (void)getShareURLWithCompletionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Fetches its data.
- (void)loadDataWithCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Saves its data.
- (void)saveData:(nonnull NSData *)data completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(none)));
/// Says whether the player is there.
- (void)setConnectionState:(GKConnectionState)state completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
/// Who is there, or who isn't.
- (nonnull NSArray<GKCloudPlayer *> *)playersWithConnectionState:(GKConnectionState)state;
/// Sends data to those who are there.
- (void)sendData:(nonnull NSData *)data withTransportType:(GKTransportType)transport completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
/// Sends players a notification.
- (void)sendMessageWithLocalizedFormatKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments data:(NSData * _Nullable)data toPlayers:(nonnull NSArray<GKCloudPlayer *> *)players badgePlayers:(BOOL)badgePlayers completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
/// Takes the number off the icon for some players.
- (void)clearBadgeForPlayers:(nonnull NSArray<GKCloudPlayer *> *)players completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
