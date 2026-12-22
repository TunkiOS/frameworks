#pragma once
#include <os/availability.h>
#import <GameKit/GKPlayer.h>
#import <GameKit/GKLeaderboardScore.h>

@class GKMatchRequest;
@class GKTurnBasedMatch;
@class GKTurnBasedExchange;
@class GKTurnBasedExchangeReply;
@class GKScore;
@class GKAchievement;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKTurnBasedMatchStatus : NSInteger;
typedef enum GKTurnBasedMatchStatus GKTurnBasedMatchStatus;

/// How far a match is.
enum API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKTurnBasedMatchStatus : NSInteger {
    /// It isn't known.
    GKTurnBasedMatchStatusUnknown = 0,
    /// It is being played.
    GKTurnBasedMatchStatusOpen = 1,
    /// It has ended.
    GKTurnBasedMatchStatusEnded = 2,
    /// Players are missing.
    GKTurnBasedMatchStatusMatching = 3
};
enum __attribute__((enum_extensibility(open))) GKTurnBasedParticipantStatus : NSInteger;
typedef enum GKTurnBasedParticipantStatus GKTurnBasedParticipantStatus;

/// What a player of a match does.
enum API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKTurnBasedParticipantStatus : NSInteger {
    /// It isn't known.
    GKTurnBasedParticipantStatusUnknown = 0,
    /// They were invited.
    GKTurnBasedParticipantStatusInvited = 1,
    /// They said no.
    GKTurnBasedParticipantStatusDeclined = 2,
    /// They are still to be found.
    GKTurnBasedParticipantStatusMatching = 3,
    /// They play.
    GKTurnBasedParticipantStatusActive = 4,
    /// They no longer play.
    GKTurnBasedParticipantStatusDone = 5
};
enum __attribute__((enum_extensibility(open))) GKTurnBasedMatchOutcome : NSInteger;
typedef enum GKTurnBasedMatchOutcome GKTurnBasedMatchOutcome;

/// How a match has ended for a player.
enum API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKTurnBasedMatchOutcome : NSInteger {
    /// It hasn't.
    GKTurnBasedMatchOutcomeNone = 0,
    /// They left.
    GKTurnBasedMatchOutcomeQuit = 1,
    /// They won.
    GKTurnBasedMatchOutcomeWon = 2,
    /// They lost.
    GKTurnBasedMatchOutcomeLost = 3,
    /// Nobody won.
    GKTurnBasedMatchOutcomeTied = 4,
    /// They took too long.
    GKTurnBasedMatchOutcomeTimeExpired = 5,
    /// They came first.
    GKTurnBasedMatchOutcomeFirst = 6,
    /// They came second.
    GKTurnBasedMatchOutcomeSecond = 7,
    /// They came third.
    GKTurnBasedMatchOutcomeThird = 8,
    /// They came fourth.
    GKTurnBasedMatchOutcomeFourth = 9,
    /// The bits that a game can use for its own outcomes.
    GKTurnBasedMatchOutcomeCustomRange = 16711680
};

/// A player of a match with turns.
API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKTurnBasedParticipant : NSObject
/// The player, or nil if they are still to be found.
@property (readonly, atomic, strong, nullable) GKPlayer *player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
/// When they last had their turn.
@property (readonly, copy, atomic, nullable) NSDate *lastTurnDate;
/// What they do.
@property (readonly, atomic) GKTurnBasedParticipantStatus status;
/// How the match has ended for them.
@property (assign, atomic) GKTurnBasedMatchOutcome matchOutcome;
/// When their turn is over.
@property (readonly, copy, atomic, nullable) NSDate *timeoutDate API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
@end

/// Ways that are gone.
@interface GKTurnBasedParticipant(Obsoleted)
/// What tells a player from others, the older way.
@property (readonly, copy, atomic, nullable) NSString *playerID API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@end

/// Is told of matches with turns.
API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0))
@protocol GKTurnBasedEventListener
@optional
/// The player wants to play with some others.
- (void)player:(nonnull GKPlayer *)player didRequestMatchWithOtherPlayers:(nonnull NSArray<GKPlayer *> *)playersToInvite API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Something in a match has changed, such as whose turn it is.
- (void)player:(nonnull GKPlayer *)player receivedTurnEventForMatch:(nonnull GKTurnBasedMatch *)match didBecomeActive:(BOOL)didBecomeActive API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// A match has ended.
- (void)player:(nonnull GKPlayer *)player matchEnded:(nonnull GKTurnBasedMatch *)match;
/// Someone wants something of the player.
- (void)player:(nonnull GKPlayer *)player receivedExchangeRequest:(nonnull GKTurnBasedExchange *)exchange forMatch:(nonnull GKTurnBasedMatch *)match API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// Someone no longer wants it.
- (void)player:(nonnull GKPlayer *)player receivedExchangeCancellation:(nonnull GKTurnBasedExchange *)exchange forMatch:(nonnull GKTurnBasedMatch *)match API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// All have answered, or took too long.
- (void)player:(nonnull GKPlayer *)player receivedExchangeReplies:(nonnull NSArray<GKTurnBasedExchangeReply *> *)replies forCompletedExchange:(nonnull GKTurnBasedExchange *)exchange forMatch:(nonnull GKTurnBasedMatch *)match API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// The player wants to leave a match.
- (void)player:(nonnull GKPlayer *)player wantsToQuitMatch:(nonnull GKTurnBasedMatch *)match API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0), watchos(3.0));
/// The player wants to play with some others, by their identifiers.
- (void)player:(nonnull GKPlayer *)player didRequestMatchWithPlayers:(nonnull NSArray<NSString *> *)playerIDsToInvite API_DEPRECATED("No longer supported.", ios(7.0, 8.0), macos(10.9, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@end

/// How many seconds a turn takes at most, if nothing else is said.
__attribute__((visibility("default"))) extern NSTimeInterval GKTurnTimeoutDefault API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));
/// Stands for a turn that can take forever.
__attribute__((visibility("default"))) extern NSTimeInterval GKTurnTimeoutNone API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));

/// A match whose players take turns.
API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKTurnBasedMatch : NSObject
/// What tells it from others.
@property (readonly, atomic, strong, nullable) NSString *matchID;
/// When it was made.
@property (readonly, atomic, strong, nullable) NSDate *creationDate;
/// Its players.
@property (readonly, atomic, strong, nullable) NSArray<GKTurnBasedParticipant *> *participants;
/// How far it is.
@property (readonly, atomic) GKTurnBasedMatchStatus status;
/// Whose turn it is.
@property (readonly, atomic, strong, nullable) GKTurnBasedParticipant *currentParticipant;
/// What the game has saved, once it was fetched.
@property (readonly, atomic, strong, nullable) NSData *matchData;
/// Sets the message by its key in the program's strings.
- (void)setLocalizableMessageWithKey:(nonnull NSString *)key arguments:(nullable NSArray<NSString *> *)arguments API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// What to show of the match.
@property (readwrite, copy, atomic, nullable) NSString *message;
/// How many bytes the game can save.
@property (readonly, atomic) NSUInteger matchDataMaximumSize API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
/// All that players want of each other.
@property (readonly, atomic, strong, nullable) NSArray<GKTurnBasedExchange *> *exchanges API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
/// Those that have no answer yet.
@property (readonly, atomic, strong, nullable) NSArray<GKTurnBasedExchange *> *activeExchanges API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
/// Those that have their answers but aren't in the data yet.
@property (readonly, atomic, strong, nullable) NSArray<GKTurnBasedExchange *> *completedExchanges API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
/// How many bytes one can have.
@property (readonly, atomic) NSUInteger exchangeDataMaximumSize API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
/// How many a player can start.
@property (readonly, atomic) NSUInteger exchangeMaxInitiatedExchangesPerPlayer API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
/// Finds a match, or makes one.
+ (void)findMatchForRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(nonnull void (^)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Fetches the player's matches.
+ (void)loadMatchesWithCompletionHandler:(void (^ _Nullable)(NSArray<GKTurnBasedMatch *> * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Fetches a match.
+ (void)loadMatchWithID:(nonnull NSString *)matchID withCompletionHandler:(void (^ _Nullable)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
/// Makes a new match with the same players.
- (void)rematchWithCompletionHandler:(void (^ _Nullable)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));
/// Says yes to the match.
- (void)acceptInviteWithCompletionHandler:(void (^ _Nullable)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
/// Says no to the match.
- (void)declineInviteWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
/// Takes the match off the player's list.
- (void)removeWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
/// Fetches what the game has saved.
- (void)loadMatchDataWithCompletionHandler:(void (^ _Nullable)(NSData * _Nullable_result __strong, NSError * _Nullable))completionHandler;
/// Ends the turn. The first of the others who doesn't take too long is next.
- (void)endTurnWithNextParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)nextParticipants turnTimeout:(NSTimeInterval)timeout matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));
/// Leaves the match in the player's turn.
- (void)participantQuitInTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome nextParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)nextParticipants turnTimeout:(NSTimeInterval)timeout matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));
/// Leaves the match in another's turn.
- (void)participantQuitOutOfTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
/// Ends the match.
- (void)endMatchInTurnWithMatchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
/// Ends the match, and sends scores the older way.
- (void)endMatchInTurnWithMatchData:(nonnull NSData *)matchData scores:(nullable NSArray<GKScore *> *)scores achievements:(nullable NSArray<GKAchievement *> *)achievements completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0), visionos(1.0, 1.0), watchos(3.0, 7.0));
/// Ends the match, and sends scores.
- (void)endMatchInTurnWithMatchData:(nonnull NSData *)matchData leaderboardScores:(nonnull NSArray<GKLeaderboardScore *> *)scores achievements:(nonnull NSArray *)achievements completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0), watchos(7.0));
/// Saves without ending the turn.
- (void)saveCurrentTurnWithMatchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
/// Saves data that has what became of some exchanges in it.
- (void)saveMergedMatchData:(nonnull NSData *)matchData withResolvedExchanges:(nonnull NSArray<GKTurnBasedExchange *> *)exchanges completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// Wants something of other players.
- (void)sendExchangeToParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)participants data:(nonnull NSData *)data localizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments timeout:(NSTimeInterval)timeout completionHandler:(void (^ _Nullable)(GKTurnBasedExchange * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// Reminds other players.
- (void)sendReminderToParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)participants localizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// Ends the turn, the older way.
- (void)endTurnWithNextParticipant:(nonnull GKTurnBasedParticipant *)nextParticipant matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(5.0, 6.0), macos(10.8, 10.9), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
/// Leaves the match in the player's turn, the older way.
- (void)participantQuitInTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome nextParticipant:(nonnull GKTurnBasedParticipant *)nextParticipant matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(5.0, 6.0), macos(10.8, 10.9), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@end

enum __attribute__((enum_extensibility(open))) GKTurnBasedExchangeStatus : int8_t;
typedef enum GKTurnBasedExchangeStatus GKTurnBasedExchangeStatus;

/// How far an exchange is.
enum API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0)) GKTurnBasedExchangeStatus : int8_t {
    /// It isn't known.
    GKTurnBasedExchangeStatusUnknown = 0,
    /// Answers are missing.
    GKTurnBasedExchangeStatusActive = 1,
    /// All have answered, or took too long.
    GKTurnBasedExchangeStatusComplete = 2,
    /// It is in the match's data.
    GKTurnBasedExchangeStatusResolved = 3,
    /// It was cancelled.
    GKTurnBasedExchangeStatusCanceled = 4
};
/// How many seconds an exchange takes at most, if nothing else is said.
__attribute__((visibility("default"))) extern NSTimeInterval GKExchangeTimeoutDefault API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// Stands for an exchange that can take forever.
__attribute__((visibility("default"))) extern NSTimeInterval GKExchangeTimeoutNone API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));

/// A player wants something of others, whoever's turn it is.
API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKTurnBasedExchange : NSObject
/// What tells it from others.
@property (readonly, atomic, nullable) NSString *exchangeID;
/// Who wants something.
@property (readonly, atomic, nullable) GKTurnBasedParticipant *sender;
/// Of whom.
@property (readonly, atomic, nullable) NSArray<GKTurnBasedParticipant *> *recipients;
/// How far it is.
@property (readonly, assign, atomic) GKTurnBasedExchangeStatus status;
/// What to show of it.
@property (readonly, atomic, nullable) NSString *message;
/// What the game needs to know.
@property (readonly, atomic, nullable) NSData *data;
/// When it was sent.
@property (readonly, atomic, nullable) NSDate *sendDate;
/// When it is over.
@property (readonly, atomic, nullable) NSDate *timeoutDate;
/// When all have answered.
@property (readonly, atomic, nullable) NSDate *completionDate;
/// The answers.
@property (readonly, atomic, nullable) NSArray<GKTurnBasedExchangeReply *> *replies;
/// Takes it back.
- (void)cancelWithLocalizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// Answers.
- (void)replyWithLocalizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments data:(nonnull NSData *)data completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
@end

/// A player's answer.
API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKTurnBasedExchangeReply : NSObject
/// Who answers.
@property (readonly, atomic, nullable) GKTurnBasedParticipant *recipient;
/// What to show of it.
@property (readonly, atomic, nullable) NSString *message;
/// What the game needs to know.
@property (readonly, atomic, nullable) NSData *data;
/// When they answered.
@property (readonly, atomic, nullable) NSDate *replyDate API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
@end

/// Follows matches with turns, the older way.
API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos)
@protocol GKTurnBasedEventHandlerDelegate
/// The player wants to play with some others, by their identifiers.
- (void)handleInviteFromGameCenter:(nonnull NSArray<NSString *> *)playersToInvite API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
/// Something in a match has changed.
- (void)handleTurnEventForMatch:(nonnull GKTurnBasedMatch *)match didBecomeActive:(BOOL)didBecomeActive API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.9, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@optional
/// Something in a match has changed.
- (void)handleTurnEventForMatch:(nonnull GKTurnBasedMatch *)match API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.9), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
/// A match has ended.
- (void)handleMatchEnded:(nonnull GKTurnBasedMatch *)match API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@end

/// Tells of matches with turns, the older way.
API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos)
@interface GKTurnBasedEventHandler : NSObject
/// The program's handler.
+ (nonnull GKTurnBasedEventHandler *)sharedTurnBasedEventHandler API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
/// Is told of matches.
@property (atomic, weak) NSObject<GKTurnBasedEventHandlerDelegate> *delegate API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
