#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>

@class GKMatch;
@class GKPlayer;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKInviteRecipientResponse : NSInteger;
typedef enum GKInviteRecipientResponse GKInviteRecipientResponse;

enum API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0)) GKInviteRecipientResponse : NSInteger {
    GKInviteRecipientResponseAccepted = 0,
    GKInviteRecipientResponseDeclined = 1,
    GKInviteRecipientResponseFailed = 2,
    GKInviteRecipientResponseIncompatible = 3,
    GKInviteRecipientResponseUnableToConnect = 4,
    GKInviteRecipientResponseNoAnswer = 5,
    GKInviteeResponseAccepted API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseAccepted,
    GKInviteeResponseDeclined API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseDeclined,
    GKInviteeResponseFailed API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseFailed,
    GKInviteeResponseIncompatible API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseIncompatible,
    GKInviteeResponseUnableToConnect API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseUnableToConnect,
    GKInviteeResponseNoAnswer API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseNoAnswer
};
typedef GKInviteRecipientResponse GKInviteeResponse API_DEPRECATED("No longer supported.", ios(6.0, 17.0), macos(10.8, 14.0), tvos(9.0, 17.0), watchos(3.0, 10.0), visionos(1.0, 1.0));
@class GKMatchRequest;
enum __attribute__((enum_extensibility(open))) GKMatchType : NSUInteger;
typedef enum GKMatchType GKMatchType;

enum API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKMatchType : NSUInteger {
    GKMatchTypePeerToPeer,
    GKMatchTypeHosted,
    GKMatchTypeTurnBased
};

API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKMatchRequest : NSObject
@property (assign) NSUInteger minPlayers;
@property (assign) NSUInteger maxPlayers;
@property (assign) NSUInteger playerGroup;
@property (assign) uint32_t playerAttributes;
@property (retain, nullable) NSArray<GKPlayer *> *recipients API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
@property (copy, nullable) NSString *inviteMessage API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
@property (assign) NSUInteger defaultNumberOfPlayers API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
@property (assign) BOOL restrictToAutomatch API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (copy, nullable) void (^recipientResponseHandler)(GKPlayer * _Nonnull __strong, GKInviteRecipientResponse) API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
@property (copy, nullable) void (^inviteeResponseHandler)(NSString * _Nonnull __strong, GKInviteeResponse) API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.9, 10.10)) API_UNAVAILABLE(tvos);
+ (NSUInteger)maxPlayersAllowedForMatchOfType:(GKMatchType)matchType API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));
@property (retain, nullable) NSArray<NSString *> *playersToInvite API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
@property (copy, nullable) NSString *queueName API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), watchos(10.2), visionos(1.1));
@property (copy, nullable) GKMatchProperties *properties API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), watchos(10.2), visionos(1.1));
@property (copy, nullable) NSDictionary<GKPlayer *,GKMatchProperties *> *recipientProperties API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), watchos(10.2), visionos(1.1));
@end

API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface GKInvite : NSObject
@property (readonly, retain, atomic) GKPlayer *sender API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, getter=isHosted, atomic) BOOL hosted;
@property (readonly, atomic) NSUInteger playerGroup API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, atomic) uint32_t playerAttributes API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, retain, atomic) NSString * _Nonnull inviter API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0))
@protocol GKInviteEventListener
@optional
- (void)player:(nonnull GKPlayer *)player didAcceptInvite:(nonnull GKInvite *)invite API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)player:(nonnull GKPlayer *)player didRequestMatchWithRecipients:(nonnull NSArray<GKPlayer *> *)recipientPlayers API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)player:(nonnull GKPlayer *)player didRequestMatchWithPlayers:(nonnull NSArray<NSString *> *)playerIDsToInvite API_DEPRECATED("No longer supported.", ios(7.0, 8.0), macos(10.9, 10.10)) API_UNAVAILABLE(tvos);
@end

API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1)) API_UNAVAILABLE(watchos)
@interface GKMatchedPlayers : NSObject
@property (readonly, nonatomic, nullable) GKMatchProperties *properties;
@property (readonly, nonatomic) NSArray<GKPlayer *> * _Nonnull players;
@property (readonly, nonatomic, nullable) NSDictionary<GKPlayer *,GKMatchProperties *> *playerProperties;
@end

API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface GKMatchmaker : NSObject
+ (nonnull GKMatchmaker *)sharedMatchmaker;
- (void)matchForInvite:(nonnull GKInvite *)invite completionHandler:(void (^ _Nullable)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)findMatchForRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(void (^ _Nullable)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)findPlayersForHostedRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)findMatchedPlayers:(nonnull GKMatchRequest *)request withCompletionHandler:(nonnull void (^)(GKMatchedPlayers * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1)) API_UNAVAILABLE(watchos);
- (void)addPlayersToMatch:(nonnull GKMatch *)match matchRequest:(nonnull GKMatchRequest *)matchRequest completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
- (void)cancel;
- (void)cancelPendingInviteToPlayer:(nonnull GKPlayer *)player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)finishMatchmakingForMatch:(nonnull GKMatch *)match API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)queryPlayerGroupActivity:(NSUInteger)playerGroup withCompletionHandler:(void (^ _Nullable)(NSInteger, NSError * _Nullable))completionHandler;
- (void)queryActivityWithCompletionHandler:(void (^ _Nullable)(NSInteger, NSError * _Nullable))completionHandler;
- (void)queryQueueActivity:(nonnull NSString *)queueName withCompletionHandler:(void (^ _Nullable)(NSInteger, NSError * _Nullable))completionHandler API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1)) API_UNAVAILABLE(watchos);
- (void)startBrowsingForNearbyPlayersWithHandler:(void (^ _Nullable)(GKPlayer * _Nonnull __strong, BOOL))reachableHandler API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)stopBrowsingForNearbyPlayers API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)startGroupActivityWithPlayerHandler:(nonnull void (^)(GKPlayer * _Nonnull))handler API_AVAILABLE(ios(16.2), macos(13.1), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_async(none)));
- (void)stopGroupActivity API_AVAILABLE(ios(16.2), macos(13.1), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@end

@interface GKMatchmaker(GKDeprecated)
@property (copy, nonatomic, nullable) void (^inviteHandler)(GKInvite * _Nonnull __strong, NSArray * _Nullable) API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

@interface GKMatchmaker(Obsoleted)
- (void)startBrowsingForNearbyPlayersWithReachableHandler:(void (^ _Nullable)(NSString * _Nonnull __strong, BOOL))reachableHandler API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.9, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
- (void)cancelInviteToPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.9, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
- (void)findPlayersForHostedMatchRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
