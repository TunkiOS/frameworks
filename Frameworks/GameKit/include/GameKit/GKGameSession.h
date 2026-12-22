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

enum API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0), watchos(3.0)) GKConnectionState : NSInteger {
    GKConnectionStateNotConnected,
    GKConnectionStateConnected
};
enum __attribute__((enum_extensibility(open))) GKTransportType : NSInteger;
typedef enum GKTransportType GKTransportType;

enum API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0), watchos(3.0)) GKTransportType : NSInteger {
    GKTransportTypeUnreliable,
    GKTransportTypeReliable
};

API_DEPRECATED("No longer supported.", ios(10.0, 12.0), tvos(10.0, 12.0), macos(10.12, 10.14)) API_UNAVAILABLE(watchos)
@interface GKGameSession : NSObject
@property (readonly, nonatomic) NSString * _Nonnull identifier;
@property (readonly, nonatomic) NSString * _Nonnull title;
@property (readonly, nonatomic) GKCloudPlayer * _Nonnull owner;
@property (readonly, nonatomic) NSArray<GKCloudPlayer *> * _Nonnull players;
@property (readonly, nonatomic) NSDate * _Nonnull lastModifiedDate;
@property (readonly, nonatomic) GKCloudPlayer * _Nonnull lastModifiedPlayer;
@property (readonly, nonatomic) NSInteger maxNumberOfConnectedPlayers;
@property (readonly, nonatomic) NSArray<GKCloudPlayer *> * _Nonnull badgedPlayers;
+ (void)createSessionInContainer:(NSString * _Nullable)containerName withTitle:(nonnull NSString *)title maxConnectedPlayers:(NSInteger)maxPlayers completionHandler:(nonnull void (^)(GKGameSession * _Nullable __strong, NSError * _Nullable))completionHandler;
+ (void)loadSessionsInContainer:(NSString * _Nullable)containerName completionHandler:(nonnull void (^)(NSArray<GKGameSession *> * _Nullable __strong, NSError * _Nullable))completionHandler;
+ (void)loadSessionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(GKGameSession * _Nullable __strong, NSError * _Nullable))completionHandler;
+ (void)removeSessionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)getShareURLWithCompletionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)loadDataWithCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)saveData:(nonnull NSData *)data completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async(none)));
- (void)setConnectionState:(GKConnectionState)state completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (nonnull NSArray<GKCloudPlayer *> *)playersWithConnectionState:(GKConnectionState)state;
- (void)sendData:(nonnull NSData *)data withTransportType:(GKTransportType)transport completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)sendMessageWithLocalizedFormatKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments data:(NSData * _Nullable)data toPlayers:(nonnull NSArray<GKCloudPlayer *> *)players badgePlayers:(BOOL)badgePlayers completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
- (void)clearBadgeForPlayers:(nonnull NSArray<GKCloudPlayer *> *)players completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
