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

/// What someone says to an invitation.
enum API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0)) GKInviteRecipientResponse : NSInteger {
    /// Yes.
    GKInviteRecipientResponseAccepted = 0,
    /// No.
    GKInviteRecipientResponseDeclined = 1,
    /// It couldn't be sent.
    GKInviteRecipientResponseFailed = 2,
    /// They have another version of the game.
    GKInviteRecipientResponseIncompatible = 3,
    /// They can't be reached.
    GKInviteRecipientResponseUnableToConnect = 4,
    /// Nothing.
    GKInviteRecipientResponseNoAnswer = 5,
    /// The older name for yes.
    GKInviteeResponseAccepted API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseAccepted,
    /// The older name for no.
    GKInviteeResponseDeclined API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseDeclined,
    /// The older name for one that couldn't be sent.
    GKInviteeResponseFailed API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseFailed,
    /// The older name for another version of the game.
    GKInviteeResponseIncompatible API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseIncompatible,
    /// The older name for someone who can't be reached.
    GKInviteeResponseUnableToConnect API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseUnableToConnect,
    /// The older name for no answer.
    GKInviteeResponseNoAnswer API_DEPRECATED("No longer supported.", ios(6.0, 18.4), macos(10.8, 15.4), tvos(9.0, 18.4), watchos(3.0, 11.4), visionos(1.0, 2.4)) = GKInviteRecipientResponseNoAnswer
};
/// The older name for what someone says to an invitation.
typedef GKInviteRecipientResponse GKInviteeResponse API_DEPRECATED("No longer supported.", ios(6.0, 17.0), macos(10.8, 14.0), tvos(9.0, 17.0), watchos(3.0, 10.0), visionos(1.0, 1.0));
@class GKMatchRequest;
enum __attribute__((enum_extensibility(open))) GKMatchType : NSUInteger;
typedef enum GKMatchType GKMatchType;

/// How a match works.
enum API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKMatchType : NSUInteger {
    /// The players send data to each other.
    GKMatchTypePeerToPeer,
    /// The game has its own server.
    GKMatchTypeHosted,
    /// The players take turns.
    GKMatchTypeTurnBased
};

/// Who to find for a match.
API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKMatchRequest : NSObject
/// The fewest players, with the one on this device.
@property (assign) NSUInteger minPlayers;
/// The most players, with the one on this device.
@property (assign) NSUInteger maxPlayers;
/// Only players with the same number are found.
@property (assign) NSUInteger playerGroup;
/// What parts this player can play, as bits. All bits have to be there in a match.
@property (assign) uint32_t playerAttributes;
/// Who to invite.
@property (retain, nullable) NSArray<GKPlayer *> *recipients API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
/// What to say to them.
@property (copy, nullable) NSString *inviteMessage API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
/// How many players the view shows at first.
@property (assign) NSUInteger defaultNumberOfPlayers API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
/// Whether to find only strangers.
@property (assign) BOOL restrictToAutomatch API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
/// Called with what each says.
@property (copy, nullable) void (^recipientResponseHandler)(GKPlayer * _Nonnull __strong, GKInviteRecipientResponse) API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
/// Called with what each says, by their identifiers.
@property (copy, nullable) void (^inviteeResponseHandler)(NSString * _Nonnull __strong, GKInviteeResponse) API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.9, 10.10)) API_UNAVAILABLE(tvos);
/// How many players a match can have.
+ (NSUInteger)maxPlayersAllowedForMatchOfType:(GKMatchType)matchType API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));
/// Who to invite, by their identifiers.
@property (retain, nullable) NSArray<NSString *> *playersToInvite API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
/// The queue whose rules find players.
@property (copy, nullable) NSString *queueName API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), watchos(10.2), visionos(1.1));
/// What those rules know of this player.
@property (copy, nullable) GKMatchProperties *properties API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), watchos(10.2), visionos(1.1));
/// What those rules know of those who are invited.
@property (copy, nullable) NSDictionary<GKPlayer *,GKMatchProperties *> *recipientProperties API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), watchos(10.2), visionos(1.1));
@end

/// Someone invites the player.
API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface GKInvite : NSObject
/// Who it is.
@property (readonly, retain, atomic) GKPlayer *sender API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether the game has its own server.
@property (readonly, getter=isHosted, atomic) BOOL hosted;
/// The number of the match's group.
@property (readonly, atomic) NSUInteger playerGroup API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What part the player is to play.
@property (readonly, atomic) uint32_t playerAttributes API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Who it is, by their identifier.
@property (readonly, retain, atomic) NSString * _Nonnull inviter API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

/// Is told of invitations.
API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0))
@protocol GKInviteEventListener
@optional
/// The player has said yes.
- (void)player:(nonnull GKPlayer *)player didAcceptInvite:(nonnull GKInvite *)invite API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The player wants to play with some others.
- (void)player:(nonnull GKPlayer *)player didRequestMatchWithRecipients:(nonnull NSArray<GKPlayer *> *)recipientPlayers API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The player wants to play with some others, by their identifiers.
- (void)player:(nonnull GKPlayer *)player didRequestMatchWithPlayers:(nonnull NSArray<NSString *> *)playerIDsToInvite API_DEPRECATED("No longer supported.", ios(7.0, 8.0), macos(10.9, 10.10)) API_UNAVAILABLE(tvos);
@end

/// Who was found.
API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1)) API_UNAVAILABLE(watchos)
@interface GKMatchedPlayers : NSObject
/// What the player was found by.
@property (readonly, nonatomic, nullable) GKMatchProperties *properties;
/// The others.
@property (readonly, nonatomic) NSArray<GKPlayer *> * _Nonnull players;
/// What the others were found by.
@property (readonly, nonatomic, nullable) NSDictionary<GKPlayer *,GKMatchProperties *> *playerProperties;
@end

/// Finds players for a match.
API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface GKMatchmaker : NSObject
/// The program's matchmaker.
+ (nonnull GKMatchmaker *)sharedMatchmaker;
/// Makes the match of an invitation.
- (void)matchForInvite:(nonnull GKInvite *)invite completionHandler:(void (^ _Nullable)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Finds players, and makes a match.
- (void)findMatchForRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(void (^ _Nullable)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Finds players for a match on the game's own server.
- (void)findPlayersForHostedRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Finds players for a match on the game's own server, by the rules of a queue.
- (void)findMatchedPlayers:(nonnull GKMatchRequest *)request withCompletionHandler:(nonnull void (^)(GKMatchedPlayers * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Finds more players for a match.
- (void)addPlayersToMatch:(nonnull GKMatch *)match matchRequest:(nonnull GKMatchRequest *)matchRequest completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
/// Stops looking.
- (void)cancel;
/// Takes back an invitation.
- (void)cancelPendingInviteToPlayer:(nonnull GKPlayer *)player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Says that a match has all its players.
- (void)finishMatchmakingForMatch:(nonnull GKMatch *)match API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Finds how many look for a match in a group.
- (void)queryPlayerGroupActivity:(NSUInteger)playerGroup withCompletionHandler:(void (^ _Nullable)(NSInteger, NSError * _Nullable))completionHandler;
/// Finds how many look for a match.
- (void)queryActivityWithCompletionHandler:(void (^ _Nullable)(NSInteger, NSError * _Nullable))completionHandler;
/// Finds how many look for a match in a queue.
- (void)queryQueueActivity:(nonnull NSString *)queueName withCompletionHandler:(void (^ _Nullable)(NSInteger, NSError * _Nullable))completionHandler API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Starts to look for players nearby.
- (void)startBrowsingForNearbyPlayersWithHandler:(void (^ _Nullable)(GKPlayer * _Nonnull __strong, BOOL))reachableHandler API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Stops looking for players nearby.
- (void)stopBrowsingForNearbyPlayers API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Starts SharePlay, and calls a handler for each who joins.
- (void)startGroupActivityWithPlayerHandler:(nonnull void (^)(GKPlayer * _Nonnull))handler API_AVAILABLE(ios(16.2), macos(13.1), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_async(none)));
/// Stops SharePlay.
- (void)stopGroupActivity API_AVAILABLE(ios(16.2), macos(13.1), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// Older ways.
@interface GKMatchmaker(GKDeprecated)
/// Called when the player was invited or wants to invite others.
@property (copy, nonatomic, nullable) void (^inviteHandler)(GKInvite * _Nonnull __strong, NSArray * _Nullable) API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// Ways that are gone.
@interface GKMatchmaker(Obsoleted)
/// Starts to look for players nearby, by their identifiers.
- (void)startBrowsingForNearbyPlayersWithReachableHandler:(void (^ _Nullable)(NSString * _Nonnull __strong, BOOL))reachableHandler API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.9, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
/// Takes back an invitation, by the player's identifier.
- (void)cancelInviteToPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(6.0, 8.0), macos(10.9, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
/// Finds players by their identifiers, for a match on the game's own server.
- (void)findPlayersForHostedMatchRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
