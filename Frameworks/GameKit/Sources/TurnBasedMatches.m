#import "Values.h"

// A match comes from Game Center only. What a program makes by itself has the limits, and no players.

@implementation GKTurnBasedParticipant
- (NSString *)playerID { return GKPlayerIDNoLongerAvailable; }
@end

@implementation GKTurnBasedMatch
- (NSUInteger)matchDataMaximumSize { return 65536; }
- (NSUInteger)exchangeDataMaximumSize { return 1024; }
- (NSUInteger)exchangeMaxInitiatedExchangesPerPlayer { return 30; }
- (void)setLocalizableMessageWithKey:(NSString *)key arguments:(NSArray<NSString *> *)arguments {
    self.message = [NSBundle.mainBundle localizedStringForKey:key value:nil table:nil];
}
+ (void)findMatchForRequest:(GKMatchRequest *)request withCompletionHandler:(void (^)(GKTurnBasedMatch *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
+ (void)loadMatchesWithCompletionHandler:(void (^)(NSArray<GKTurnBasedMatch *> *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
+ (void)loadMatchWithID:(NSString *)matchID withCompletionHandler:(void (^)(GKTurnBasedMatch *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)rematchWithCompletionHandler:(void (^)(GKTurnBasedMatch *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)acceptInviteWithCompletionHandler:(void (^)(GKTurnBasedMatch *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)declineInviteWithCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)removeWithCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)loadMatchDataWithCompletionHandler:(void (^)(NSData *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)endTurnWithNextParticipants:(NSArray<GKTurnBasedParticipant *> *)nextParticipants turnTimeout:(NSTimeInterval)timeout matchData:(NSData *)matchData completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)participantQuitInTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome nextParticipants:(NSArray<GKTurnBasedParticipant *> *)nextParticipants turnTimeout:(NSTimeInterval)timeout matchData:(NSData *)matchData completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)participantQuitOutOfTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome withCompletionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)endMatchInTurnWithMatchData:(NSData *)matchData completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)endMatchInTurnWithMatchData:(NSData *)matchData scores:(NSArray<GKScore *> *)scores achievements:(NSArray<GKAchievement *> *)achievements completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)endMatchInTurnWithMatchData:(NSData *)matchData leaderboardScores:(NSArray<GKLeaderboardScore *> *)scores achievements:(NSArray *)achievements completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)saveCurrentTurnWithMatchData:(NSData *)matchData completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)saveMergedMatchData:(NSData *)matchData withResolvedExchanges:(NSArray<GKTurnBasedExchange *> *)exchanges completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)sendExchangeToParticipants:(NSArray<GKTurnBasedParticipant *> *)participants data:(NSData *)data localizableMessageKey:(NSString *)key arguments:(NSArray<NSString *> *)arguments timeout:(NSTimeInterval)timeout completionHandler:(void (^)(GKTurnBasedExchange *, NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(nil, GKUnauthenticated()); });
}
- (void)sendReminderToParticipants:(NSArray<GKTurnBasedParticipant *> *)participants localizableMessageKey:(NSString *)key arguments:(NSArray<NSString *> *)arguments completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)endTurnWithNextParticipant:(GKTurnBasedParticipant *)nextParticipant matchData:(NSData *)matchData completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)participantQuitInTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome nextParticipant:(GKTurnBasedParticipant *)nextParticipant matchData:(NSData *)matchData completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
@end

@implementation GKTurnBasedExchange
- (void)cancelWithLocalizableMessageKey:(NSString *)key arguments:(NSArray<NSString *> *)arguments completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
- (void)replyWithLocalizableMessageKey:(NSString *)key arguments:(NSArray<NSString *> *)arguments data:(NSData *)data completionHandler:(void (^)(NSError *))completionHandler {
    if (completionHandler) GKLater(^{ completionHandler(GKUnauthenticated()); });
}
@end

@implementation GKTurnBasedExchangeReply
@end

@implementation GKTurnBasedEventHandler
+ (GKTurnBasedEventHandler *)sharedTurnBasedEventHandler {
    static GKTurnBasedEventHandler *handler;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ handler = [GKTurnBasedEventHandler new]; });
    return handler;
}
@end
