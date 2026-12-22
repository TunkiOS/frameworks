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

enum API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKTurnBasedMatchStatus : NSInteger {
    GKTurnBasedMatchStatusUnknown = 0,
    GKTurnBasedMatchStatusOpen = 1,
    GKTurnBasedMatchStatusEnded = 2,
    GKTurnBasedMatchStatusMatching = 3
};
enum __attribute__((enum_extensibility(open))) GKTurnBasedParticipantStatus : NSInteger;
typedef enum GKTurnBasedParticipantStatus GKTurnBasedParticipantStatus;

enum API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKTurnBasedParticipantStatus : NSInteger {
    GKTurnBasedParticipantStatusUnknown = 0,
    GKTurnBasedParticipantStatusInvited = 1,
    GKTurnBasedParticipantStatusDeclined = 2,
    GKTurnBasedParticipantStatusMatching = 3,
    GKTurnBasedParticipantStatusActive = 4,
    GKTurnBasedParticipantStatusDone = 5
};
enum __attribute__((enum_extensibility(open))) GKTurnBasedMatchOutcome : NSInteger;
typedef enum GKTurnBasedMatchOutcome GKTurnBasedMatchOutcome;

enum API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKTurnBasedMatchOutcome : NSInteger {
    GKTurnBasedMatchOutcomeNone = 0,
    GKTurnBasedMatchOutcomeQuit = 1,
    GKTurnBasedMatchOutcomeWon = 2,
    GKTurnBasedMatchOutcomeLost = 3,
    GKTurnBasedMatchOutcomeTied = 4,
    GKTurnBasedMatchOutcomeTimeExpired = 5,
    GKTurnBasedMatchOutcomeFirst = 6,
    GKTurnBasedMatchOutcomeSecond = 7,
    GKTurnBasedMatchOutcomeThird = 8,
    GKTurnBasedMatchOutcomeFourth = 9,
    GKTurnBasedMatchOutcomeCustomRange = 16711680
};

API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKTurnBasedParticipant : NSObject
@property (readonly, atomic, strong, nullable) GKPlayer *player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
@property (readonly, copy, atomic, nullable) NSDate *lastTurnDate;
@property (readonly, atomic) GKTurnBasedParticipantStatus status;
@property (assign, atomic) GKTurnBasedMatchOutcome matchOutcome;
@property (readonly, copy, atomic, nullable) NSDate *timeoutDate API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
@end

@interface GKTurnBasedParticipant(Obsoleted)
@property (readonly, copy, atomic, nullable) NSString *playerID API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@end

API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0))
@protocol GKTurnBasedEventListener
@optional
- (void)player:(nonnull GKPlayer *)player didRequestMatchWithOtherPlayers:(nonnull NSArray<GKPlayer *> *)playersToInvite API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)player:(nonnull GKPlayer *)player receivedTurnEventForMatch:(nonnull GKTurnBasedMatch *)match didBecomeActive:(BOOL)didBecomeActive API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)player:(nonnull GKPlayer *)player matchEnded:(nonnull GKTurnBasedMatch *)match;
- (void)player:(nonnull GKPlayer *)player receivedExchangeRequest:(nonnull GKTurnBasedExchange *)exchange forMatch:(nonnull GKTurnBasedMatch *)match API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)player:(nonnull GKPlayer *)player receivedExchangeCancellation:(nonnull GKTurnBasedExchange *)exchange forMatch:(nonnull GKTurnBasedMatch *)match API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)player:(nonnull GKPlayer *)player receivedExchangeReplies:(nonnull NSArray<GKTurnBasedExchangeReply *> *)replies forCompletedExchange:(nonnull GKTurnBasedExchange *)exchange forMatch:(nonnull GKTurnBasedMatch *)match API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)player:(nonnull GKPlayer *)player wantsToQuitMatch:(nonnull GKTurnBasedMatch *)match API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)player:(nonnull GKPlayer *)player didRequestMatchWithPlayers:(nonnull NSArray<NSString *> *)playerIDsToInvite API_DEPRECATED("No longer supported.", ios(7.0, 8.0), macos(10.9, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@end

__attribute__((visibility("default"))) extern NSTimeInterval GKTurnTimeoutDefault API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));
__attribute__((visibility("default"))) extern NSTimeInterval GKTurnTimeoutNone API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));

API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKTurnBasedMatch : NSObject
@property (readonly, atomic, strong, nullable) NSString *matchID;
@property (readonly, atomic, strong, nullable) NSDate *creationDate;
@property (readonly, atomic, strong, nullable) NSArray<GKTurnBasedParticipant *> *participants;
@property (readonly, atomic) GKTurnBasedMatchStatus status;
@property (readonly, atomic, strong, nullable) GKTurnBasedParticipant *currentParticipant;
@property (readonly, atomic, strong, nullable) NSData *matchData;
- (void)setLocalizableMessageWithKey:(nonnull NSString *)key arguments:(nullable NSArray<NSString *> *)arguments API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
@property (readwrite, copy, atomic, nullable) NSString *message;
@property (readonly, atomic) NSUInteger matchDataMaximumSize API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
@property (readonly, atomic, strong, nullable) NSArray<GKTurnBasedExchange *> *exchanges API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
@property (readonly, atomic, strong, nullable) NSArray<GKTurnBasedExchange *> *activeExchanges API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
@property (readonly, atomic, strong, nullable) NSArray<GKTurnBasedExchange *> *completedExchanges API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
@property (readonly, atomic) NSUInteger exchangeDataMaximumSize API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
@property (readonly, atomic) NSUInteger exchangeMaxInitiatedExchangesPerPlayer API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
+ (void)findMatchForRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(nonnull void (^)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler;
+ (void)loadMatchesWithCompletionHandler:(void (^ _Nullable)(NSArray<GKTurnBasedMatch *> * _Nullable __strong, NSError * _Nullable))completionHandler;
+ (void)loadMatchWithID:(nonnull NSString *)matchID withCompletionHandler:(void (^ _Nullable)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)rematchWithCompletionHandler:(void (^ _Nullable)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)acceptInviteWithCompletionHandler:(void (^ _Nullable)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)declineInviteWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)removeWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
- (void)loadMatchDataWithCompletionHandler:(void (^ _Nullable)(NSData * _Nullable_result __strong, NSError * _Nullable))completionHandler;
- (void)endTurnWithNextParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)nextParticipants turnTimeout:(NSTimeInterval)timeout matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)participantQuitInTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome nextParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)nextParticipants turnTimeout:(NSTimeInterval)timeout matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)participantQuitOutOfTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
- (void)endMatchInTurnWithMatchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
- (void)endMatchInTurnWithMatchData:(nonnull NSData *)matchData scores:(nullable NSArray<GKScore *> *)scores achievements:(nullable NSArray<GKAchievement *> *)achievements completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0), visionos(1.0, 1.0), watchos(3.0, 7.0));
- (void)endMatchInTurnWithMatchData:(nonnull NSData *)matchData leaderboardScores:(nonnull NSArray<GKLeaderboardScore *> *)scores achievements:(nonnull NSArray *)achievements completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0), watchos(7.0));
- (void)saveCurrentTurnWithMatchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)saveMergedMatchData:(nonnull NSData *)matchData withResolvedExchanges:(nonnull NSArray<GKTurnBasedExchange *> *)exchanges completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)sendExchangeToParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)participants data:(nonnull NSData *)data localizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments timeout:(NSTimeInterval)timeout completionHandler:(void (^ _Nullable)(GKTurnBasedExchange * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)sendReminderToParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)participants localizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)endTurnWithNextParticipant:(nonnull GKTurnBasedParticipant *)nextParticipant matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(5.0, 6.0), macos(10.8, 10.9), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
- (void)participantQuitInTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome nextParticipant:(nonnull GKTurnBasedParticipant *)nextParticipant matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(5.0, 6.0), macos(10.8, 10.9), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@end

enum __attribute__((enum_extensibility(open))) GKTurnBasedExchangeStatus : int8_t;
typedef enum GKTurnBasedExchangeStatus GKTurnBasedExchangeStatus;

enum API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0)) GKTurnBasedExchangeStatus : int8_t {
    GKTurnBasedExchangeStatusUnknown = 0,
    GKTurnBasedExchangeStatusActive = 1,
    GKTurnBasedExchangeStatusComplete = 2,
    GKTurnBasedExchangeStatusResolved = 3,
    GKTurnBasedExchangeStatusCanceled = 4
};
__attribute__((visibility("default"))) extern NSTimeInterval GKExchangeTimeoutDefault API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
__attribute__((visibility("default"))) extern NSTimeInterval GKExchangeTimeoutNone API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));

API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKTurnBasedExchange : NSObject
@property (readonly, atomic, nullable) NSString *exchangeID;
@property (readonly, atomic, nullable) GKTurnBasedParticipant *sender;
@property (readonly, atomic, nullable) NSArray<GKTurnBasedParticipant *> *recipients;
@property (readonly, assign, atomic) GKTurnBasedExchangeStatus status;
@property (readonly, atomic, nullable) NSString *message;
@property (readonly, atomic, nullable) NSData *data;
@property (readonly, atomic, nullable) NSDate *sendDate;
@property (readonly, atomic, nullable) NSDate *timeoutDate;
@property (readonly, atomic, nullable) NSDate *completionDate;
@property (readonly, atomic, nullable) NSArray<GKTurnBasedExchangeReply *> *replies;
- (void)cancelWithLocalizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)replyWithLocalizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments data:(nonnull NSData *)data completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
@end

API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKTurnBasedExchangeReply : NSObject
@property (readonly, atomic, nullable) GKTurnBasedParticipant *recipient;
@property (readonly, atomic, nullable) NSString *message;
@property (readonly, atomic, nullable) NSData *data;
@property (readonly, atomic, nullable) NSDate *replyDate API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
@end

API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos)
@protocol GKTurnBasedEventHandlerDelegate
- (void)handleInviteFromGameCenter:(nonnull NSArray<NSString *> *)playersToInvite API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
- (void)handleTurnEventForMatch:(nonnull GKTurnBasedMatch *)match didBecomeActive:(BOOL)didBecomeActive API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.9, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@optional
- (void)handleTurnEventForMatch:(nonnull GKTurnBasedMatch *)match API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.9), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
- (void)handleMatchEnded:(nonnull GKTurnBasedMatch *)match API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@end

API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos)
@interface GKTurnBasedEventHandler : NSObject
+ (nonnull GKTurnBasedEventHandler *)sharedTurnBasedEventHandler API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos);
@property (atomic, weak) NSObject<GKTurnBasedEventHandlerDelegate> *delegate API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
