// Placeholder bodies for what GameKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <GameKit/GameKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Contacts\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"GameController\"");
__asm__(".linker_option \"-framework\", \"GameplayKit\"");
__asm__(".linker_option \"-framework\", \"Metal\"");
__asm__(".linker_option \"-framework\", \"MetalKit\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");
__asm__(".linker_option \"-framework\", \"SceneKit\"");
__asm__(".linker_option \"-framework\", \"SpriteKit\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "GameKit: %s is not implemented\n", name);
    abort();
}


@implementation GKAccessPoint
+ (GKAccessPoint *)shared { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
- (void)setActive:(BOOL)value { Stop(__func__); }
- (BOOL)isVisible { Stop(__func__); }
- (BOOL)isPresentingGameCenter { Stop(__func__); }
- (BOOL)showHighlights { Stop(__func__); }
- (void)setShowHighlights:(BOOL)value { Stop(__func__); }
- (GKAccessPointLocation)location { Stop(__func__); }
- (void)setLocation:(GKAccessPointLocation)value { Stop(__func__); }
- (NSRect)frameInScreenCoordinates { Stop(__func__); }
- (NSWindow *)parentWindow { Stop(__func__); }
- (void)setParentWindow:(NSWindow *)value { Stop(__func__); }
- (void)triggerAccessPointWithHandler:(nonnull void (^)(void))handler { Stop(__func__); }
- (void)triggerAccessPointWithState:(GKGameCenterViewControllerState)state handler:(nonnull void (^)(void))handler { Stop(__func__); }
- (void)triggerAccessPointWithAchievementID:(nonnull NSString *)achievementID handler:(void (^ _Nullable)(void))handler { Stop(__func__); }
- (void)triggerAccessPointWithLeaderboardSetID:(nonnull NSString *)leaderboardSetID handler:(void (^ _Nullable)(void))handler { Stop(__func__); }
- (void)triggerAccessPointWithLeaderboardID:(nonnull NSString *)leaderboardID playerScope:(GKLeaderboardPlayerScope)playerScope timeScope:(GKLeaderboardTimeScope)timeScope handler:(void (^ _Nullable)(void))handler { Stop(__func__); }
- (void)triggerAccessPointWithPlayer:(nonnull GKPlayer *)player handler:(void (^ _Nullable)(void))handler { Stop(__func__); }
- (void)triggerAccessPointForPlayTogetherWithHandler:(void (^ _Nullable)(void))handler { Stop(__func__); }
- (void)triggerAccessPointForChallengesWithHandler:(void (^ _Nullable)(void))handler { Stop(__func__); }
- (void)triggerAccessPointWithChallengeDefinitionID:(nonnull NSString *)challengeDefinitionID handler:(void (^ _Nullable)(void))handler { Stop(__func__); }
- (void)triggerAccessPointWithGameActivityDefinitionID:(nonnull NSString *)gameActivityDefinitionID handler:(void (^ _Nullable)(void))handler { Stop(__func__); }
- (void)triggerAccessPointWithGameActivity:(nonnull GKGameActivity *)gameActivity handler:(void (^ _Nullable)(void))handler { Stop(__func__); }
- (void)triggerAccessPointForFriendingWithHandler:(void (^ _Nullable)(void))handler { Stop(__func__); }
- (void)triggerAccessPointForArcadeWithHandler:(void (^ _Nullable)(void))handler { Stop(__func__); }
@end

@implementation GKAchievement
+ (void)loadAchievementsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKAchievement *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)resetAchievementsWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier player:(nonnull GKPlayer *)player { Stop(__func__); }
+ (void)reportAchievements:(nonnull NSArray<GKAchievement *> *)achievements withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (void)setIdentifier:(NSString *)value { Stop(__func__); }
- (double)percentComplete { Stop(__func__); }
- (void)setPercentComplete:(double)value { Stop(__func__); }
- (BOOL)isCompleted { Stop(__func__); }
- (NSDate *)lastReportedDate { Stop(__func__); }
- (BOOL)showsCompletionBanner { Stop(__func__); }
- (void)setShowsCompletionBanner:(BOOL)value { Stop(__func__); }
- (GKPlayer *)player { Stop(__func__); }
- (void)reportAchievementWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)isHidden { Stop(__func__); }
- (nullable instancetype)initWithIdentifier:(nullable NSString *)identifier forPlayer:(nonnull NSString *)playerID { Stop(__func__); }
- (NSString *)playerID { Stop(__func__); }
- (void)selectChallengeablePlayers:(nonnull NSArray<GKPlayer *> *)players withCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)reportAchievements:(nonnull NSArray<GKAchievement *> *)achievements withEligibleChallenges:(nonnull NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)issueChallengeToPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message { Stop(__func__); }
- (void)selectChallengeablePlayerIDs:(nullable NSArray<NSString *> *)playerIDs withCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nonnull NSArray<GKPlayer *> *)players completionHandler:(GKChallengeComposeCompletionBlock _Nullable)completionHandler { Stop(__func__); }
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nonnull NSArray<GKPlayer *> *)players completion:(GKChallengeComposeHandler _Nullable)completionHandler { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKAchievementChallenge
- (GKAchievement *)achievement { Stop(__func__); }
@end

@implementation GKAchievementDescription
+ (void)loadAchievementDescriptionsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKAchievementDescription *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)groupIdentifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSString *)achievedDescription { Stop(__func__); }
- (NSString *)unachievedDescription { Stop(__func__); }
- (NSInteger)maximumPoints { Stop(__func__); }
- (BOOL)isHidden { Stop(__func__); }
- (BOOL)isReplayable { Stop(__func__); }
- (NSNumber *)rarityPercent { Stop(__func__); }
- (GKReleaseState)releaseState { Stop(__func__); }
- (NSString *)activityIdentifier { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)activityProperties { Stop(__func__); }
- (NSImage *)image { Stop(__func__); }
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (nonnull NSImage *)incompleteAchievementImage { Stop(__func__); }
+ (nonnull NSImage *)placeholderCompletedAchievementImage { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKAchievementViewController
- (id<GKAchievementViewControllerDelegate>)achievementDelegate { Stop(__func__); }
- (void)setAchievementDelegate:(id<GKAchievementViewControllerDelegate>)value { Stop(__func__); }
@end

@implementation GKBasePlayer
- (NSString *)playerID { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation GKChallenge
+ (void)loadReceivedChallengesWithCompletionHandler:(void (^ _Nullable)(NSArray<GKChallenge *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)decline { Stop(__func__); }
- (GKPlayer *)issuingPlayer { Stop(__func__); }
- (GKPlayer *)receivingPlayer { Stop(__func__); }
- (GKChallengeState)state { Stop(__func__); }
- (NSDate *)issueDate { Stop(__func__); }
- (NSDate *)completionDate { Stop(__func__); }
- (NSString *)message { Stop(__func__); }
- (NSString *)issuingPlayerID { Stop(__func__); }
- (NSString *)receivingPlayerID { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKChallengeDefinition
- (NSString *)identifier { Stop(__func__); }
- (NSString *)groupIdentifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSString *)details { Stop(__func__); }
- (NSArray<NSDateComponents *> *)durationOptions { Stop(__func__); }
- (BOOL)isRepeatable { Stop(__func__); }
- (GKLeaderboard *)leaderboard { Stop(__func__); }
- (GKReleaseState)releaseState { Stop(__func__); }
- (void)loadImageWithCompletionHandler:(nonnull void (^)(NSImage * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)loadChallengeDefinitionsWithCompletionHandler:(nonnull void (^)(NSArray<GKChallengeDefinition *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)hasActiveChallengesWithCompletionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation GKChallengeEventHandler
+ (GKChallengeEventHandler *)challengeEventHandler { Stop(__func__); }
- (id<GKChallengeEventHandlerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<GKChallengeEventHandlerDelegate>)value { Stop(__func__); }
@end

@implementation GKChallengesViewController
- (id<GKChallengesViewControllerDelegate>)challengeDelegate { Stop(__func__); }
- (void)setChallengeDelegate:(id<GKChallengesViewControllerDelegate>)value { Stop(__func__); }
@end

@implementation GKCloudPlayer
+ (void)getCurrentSignedInPlayerForContainer:(NSString * _Nullable)containerName completionHandler:(nonnull void (^)(GKCloudPlayer * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
@end

@implementation GKDialogController
- (NSWindow *)parentWindow { Stop(__func__); }
- (void)setParentWindow:(NSWindow *)value { Stop(__func__); }
- (BOOL)presentViewController:(nonnull NSViewController<GKViewController> *)viewController { Stop(__func__); }
- (void)dismiss:(nonnull id)sender { Stop(__func__); }
+ (nonnull GKDialogController *)sharedDialogController { Stop(__func__); }
@end

@implementation GKFriendRequestComposeViewController
+ (NSUInteger)maxNumberOfRecipients { Stop(__func__); }
- (void)setMessage:(nullable NSString *)message { Stop(__func__); }
- (void)addRecipientPlayers:(nonnull NSArray<GKPlayer *> *)players { Stop(__func__); }
- (void)addRecipientsWithPlayerIDs:(nonnull NSArray<NSString *> *)playerIDs { Stop(__func__); }
- (void)addRecipientsWithEmailAddresses:(nonnull NSArray<NSString *> *)emailAddresses { Stop(__func__); }
- (id<GKFriendRequestComposeViewControllerDelegate>)composeViewDelegate { Stop(__func__); }
- (void)setComposeViewDelegate:(id<GKFriendRequestComposeViewControllerDelegate>)value { Stop(__func__); }
@end

@implementation GKGameActivity
- (NSString *)identifier { Stop(__func__); }
- (GKGameActivityDefinition *)activityDefinition { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)properties { Stop(__func__); }
- (void)setProperties:(NSDictionary<NSString *,NSString *> *)value { Stop(__func__); }
- (GKGameActivityState)state { Stop(__func__); }
- (NSString *)partyCode { Stop(__func__); }
- (NSURL *)partyURL { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)lastResumeDate { Stop(__func__); }
- (NSDate *)endDate { Stop(__func__); }
- (NSTimeInterval)duration { Stop(__func__); }
- (NSSet<GKAchievement *> *)achievements { Stop(__func__); }
- (NSSet<GKLeaderboardScore *> *)leaderboardScores { Stop(__func__); }
+ (NSArray<NSString *> *)validPartyCodeAlphabet { Stop(__func__); }
+ (GKGameActivity * _Nullable)startWithDefinition:(nonnull GKGameActivityDefinition *)activityDefinition partyCode:(nonnull NSString *)partyCode error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (GKGameActivity * _Nullable)startWithDefinition:(nonnull GKGameActivityDefinition *)activityDefinition error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (BOOL)isValidPartyCode:(nonnull NSString *)partyCode { Stop(__func__); }
- (nonnull instancetype)initWithDefinition:(nonnull GKGameActivityDefinition *)activityDefinition { Stop(__func__); }
- (void)start { Stop(__func__); }
- (void)pause { Stop(__func__); }
- (void)resume { Stop(__func__); }
- (void)end { Stop(__func__); }
- (void)setScoreOnLeaderboard:(nonnull GKLeaderboard *)leaderboard toScore:(NSInteger)score context:(NSUInteger)context { Stop(__func__); }
- (void)setScoreOnLeaderboard:(nonnull GKLeaderboard *)leaderboard toScore:(NSInteger)score { Stop(__func__); }
- (GKLeaderboardScore * _Nullable)getScoreOnLeaderboard:(nonnull GKLeaderboard *)leaderboard { Stop(__func__); }
- (void)removeScoresFromLeaderboards:(nonnull NSArray<GKLeaderboard *> *)leaderboards { Stop(__func__); }
- (void)setProgressOnAchievement:(nonnull GKAchievement *)achievement toPercentComplete:(double)percentComplete { Stop(__func__); }
- (void)setAchievementCompleted:(nonnull GKAchievement *)achievement { Stop(__func__); }
- (double)getProgressOnAchievement:(nonnull GKAchievement *)achievement { Stop(__func__); }
- (void)removeAchievements:(nonnull NSArray<GKAchievement *> *)achievements { Stop(__func__); }
- (GKMatchRequest * _Nullable)makeMatchRequest { Stop(__func__); }
- (void)findMatchWithCompletionHandler:(nonnull void (^)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)findPlayersForHostedMatchWithCompletionHandler:(nonnull void (^)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)checkPendingGameActivityExistenceWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler { Stop(__func__); }
@end

@implementation GKGameActivityDefinition
- (NSString *)identifier { Stop(__func__); }
- (NSString *)groupIdentifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSString *)details { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)defaultProperties { Stop(__func__); }
- (NSURL *)fallbackURL { Stop(__func__); }
- (BOOL)supportsPartyCode { Stop(__func__); }
- (NSNumber *)maxPlayers { Stop(__func__); }
- (NSNumber *)minPlayers { Stop(__func__); }
- (BOOL)supportsUnlimitedPlayers { Stop(__func__); }
- (GKGameActivityPlayStyle)playStyle { Stop(__func__); }
- (GKReleaseState)releaseState { Stop(__func__); }
- (void)loadAchievementDescriptionsWithCompletionHandler:(nonnull void (^)(NSArray<GKAchievementDescription *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadLeaderboardsWithCompletionHandler:(nonnull void (^)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadImageWithCompletionHandler:(nonnull void (^)(NSImage * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)loadGameActivityDefinitionsWithCompletionHandler:(nonnull void (^)(NSArray<GKGameActivityDefinition *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)loadGameActivityDefinitionsWithIDs:(NSArray<NSString *> * _Nullable)activityDefinitionIDs completionHandler:(nonnull void (^)(NSArray<GKGameActivityDefinition *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation GKGameCenterViewController
- (id<GKGameCenterControllerDelegate>)gameCenterDelegate { Stop(__func__); }
- (void)setGameCenterDelegate:(id<GKGameCenterControllerDelegate>)value { Stop(__func__); }
- (nonnull instancetype)initWithState:(GKGameCenterViewControllerState)state { Stop(__func__); }
- (nonnull instancetype)initWithLeaderboardID:(nonnull NSString *)leaderboardID playerScope:(GKLeaderboardPlayerScope)playerScope timeScope:(GKLeaderboardTimeScope)timeScope { Stop(__func__); }
- (nonnull instancetype)initWithLeaderboard:(nonnull GKLeaderboard *)leaderboard playerScope:(GKLeaderboardPlayerScope)playerScope { Stop(__func__); }
- (nonnull instancetype)initWithLeaderboardSetID:(nonnull NSString *)leaderboardSetID { Stop(__func__); }
- (nonnull instancetype)initWithAchievementID:(nonnull NSString *)achievementID { Stop(__func__); }
- (nonnull instancetype)initWithPlayer:(nonnull GKPlayer *)player { Stop(__func__); }
- (GKGameCenterViewControllerState)viewState { Stop(__func__); }
- (void)setViewState:(GKGameCenterViewControllerState)value { Stop(__func__); }
- (GKLeaderboardTimeScope)leaderboardTimeScope { Stop(__func__); }
- (void)setLeaderboardTimeScope:(GKLeaderboardTimeScope)value { Stop(__func__); }
- (NSString *)leaderboardIdentifier { Stop(__func__); }
- (void)setLeaderboardIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)leaderboardCategory { Stop(__func__); }
- (void)setLeaderboardCategory:(NSString *)value { Stop(__func__); }
@end

@implementation GKGameSession
- (NSString *)identifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (GKCloudPlayer *)owner { Stop(__func__); }
- (NSArray<GKCloudPlayer *> *)players { Stop(__func__); }
- (NSDate *)lastModifiedDate { Stop(__func__); }
- (GKCloudPlayer *)lastModifiedPlayer { Stop(__func__); }
- (NSInteger)maxNumberOfConnectedPlayers { Stop(__func__); }
- (NSArray<GKCloudPlayer *> *)badgedPlayers { Stop(__func__); }
+ (void)createSessionInContainer:(NSString * _Nullable)containerName withTitle:(nonnull NSString *)title maxConnectedPlayers:(NSInteger)maxPlayers completionHandler:(nonnull void (^)(GKGameSession * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)loadSessionsInContainer:(NSString * _Nullable)containerName completionHandler:(nonnull void (^)(NSArray<GKGameSession *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)loadSessionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(GKGameSession * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)removeSessionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)getShareURLWithCompletionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadDataWithCompletionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveData:(nonnull NSData *)data completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)setConnectionState:(GKConnectionState)state completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSArray<GKCloudPlayer *> *)playersWithConnectionState:(GKConnectionState)state { Stop(__func__); }
- (void)sendData:(nonnull NSData *)data withTransportType:(GKTransportType)transport completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)sendMessageWithLocalizedFormatKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments data:(NSData * _Nullable)data toPlayers:(nonnull NSArray<GKCloudPlayer *> *)players badgePlayers:(BOOL)badgePlayers completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)clearBadgeForPlayers:(nonnull NSArray<GKCloudPlayer *> *)players completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)addEventListener:(nonnull NSObject<GKGameSessionEventListener> *)listener { Stop(__func__); }
+ (void)removeEventListener:(nonnull NSObject<GKGameSessionEventListener> *)listener { Stop(__func__); }
@end

@implementation GKInvite
- (GKPlayer *)sender { Stop(__func__); }
- (BOOL)isHosted { Stop(__func__); }
- (NSUInteger)playerGroup { Stop(__func__); }
- (uint32_t)playerAttributes { Stop(__func__); }
- (NSString *)inviter { Stop(__func__); }
@end

@implementation GKLeaderboard
- (NSString *)title { Stop(__func__); }
- (NSString *)groupIdentifier { Stop(__func__); }
- (NSString *)baseLeaderboardID { Stop(__func__); }
- (GKLeaderboardType)type { Stop(__func__); }
- (NSDate *)startDate { Stop(__func__); }
- (NSDate *)nextStartDate { Stop(__func__); }
- (NSTimeInterval)duration { Stop(__func__); }
- (NSString *)leaderboardDescription { Stop(__func__); }
- (GKReleaseState)releaseState { Stop(__func__); }
- (NSString *)activityIdentifier { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)activityProperties { Stop(__func__); }
- (BOOL)isHidden { Stop(__func__); }
+ (void)loadLeaderboardsWithIDs:(NSArray<NSString *> * _Nullable)leaderboardIDs completionHandler:(nonnull void (^)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadPreviousOccurrenceWithCompletionHandler:(nonnull void (^)(GKLeaderboard * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)submitScore:(NSInteger)score context:(NSUInteger)context player:(nonnull GKPlayer *)player leaderboardIDs:(nonnull NSArray<NSString *> *)leaderboardIDs completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)submitScore:(NSInteger)score context:(NSUInteger)context player:(nonnull GKPlayer *)player completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadEntriesForPlayerScope:(GKLeaderboardPlayerScope)playerScope timeScope:(GKLeaderboardTimeScope)timeScope range:(NSRange)range completionHandler:(nonnull void (^)(GKLeaderboardEntry * _Nullable_result __strong, NSArray<GKLeaderboardEntry *> * _Nullable __strong, NSInteger, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadEntriesForPlayers:(nonnull NSArray<GKPlayer *> *)players timeScope:(GKLeaderboardTimeScope)timeScope completionHandler:(nonnull void (^)(GKLeaderboardEntry * _Nullable_result __strong, NSArray<GKLeaderboardEntry *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSString *)category { Stop(__func__); }
- (void)setCategory:(NSString *)value { Stop(__func__); }
- (nullable instancetype)initWithPlayerIDs:(nullable NSArray<NSString *> *)playerIDs { Stop(__func__); }
+ (void)loadCategoriesWithCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)setDefaultLeaderboard:(nullable NSString *)leaderboardIdentifier withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (GKLeaderboardTimeScope)timeScope { Stop(__func__); }
- (void)setTimeScope:(GKLeaderboardTimeScope)value { Stop(__func__); }
- (GKLeaderboardPlayerScope)playerScope { Stop(__func__); }
- (void)setPlayerScope:(GKLeaderboardPlayerScope)value { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (void)setIdentifier:(NSString *)value { Stop(__func__); }
- (NSRange)range { Stop(__func__); }
- (void)setRange:(NSRange)value { Stop(__func__); }
- (NSArray<GKScore *> *)scores { Stop(__func__); }
- (NSUInteger)maxRange { Stop(__func__); }
- (GKScore *)localPlayerScore { Stop(__func__); }
- (BOOL)isLoading { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithPlayers:(nonnull NSArray<GKPlayer *> *)players { Stop(__func__); }
- (void)loadScoresWithCompletionHandler:(void (^ _Nullable)(NSArray<GKScore *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)loadLeaderboardsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation GKLeaderboardEntry
- (GKPlayer *)player { Stop(__func__); }
- (NSInteger)rank { Stop(__func__); }
- (NSInteger)score { Stop(__func__); }
- (NSString *)formattedScore { Stop(__func__); }
- (NSUInteger)context { Stop(__func__); }
- (NSDate *)date { Stop(__func__); }
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler { Stop(__func__); }
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completion:(nullable GKChallengeComposeHandler)completionHandler { Stop(__func__); }
@end

@implementation GKLeaderboardScore
- (GKPlayer *)player { Stop(__func__); }
- (void)setPlayer:(GKPlayer *)value { Stop(__func__); }
- (NSInteger)value { Stop(__func__); }
- (void)setValue:(NSInteger)value { Stop(__func__); }
- (NSUInteger)context { Stop(__func__); }
- (void)setContext:(NSUInteger)value { Stop(__func__); }
- (NSString *)leaderboardID { Stop(__func__); }
- (void)setLeaderboardID:(NSString *)value { Stop(__func__); }
@end

@implementation GKLeaderboardSet
- (NSString *)title { Stop(__func__); }
- (NSString *)groupIdentifier { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (void)setIdentifier:(NSString *)value { Stop(__func__); }
+ (void)loadLeaderboardSetsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKLeaderboardSet *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadLeaderboardsWithHandler:(nonnull void (^)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (void)loadLeaderboardsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKLeaderboardViewController
- (GKLeaderboardTimeScope)timeScope { Stop(__func__); }
- (void)setTimeScope:(GKLeaderboardTimeScope)value { Stop(__func__); }
- (NSString *)category { Stop(__func__); }
- (void)setCategory:(NSString *)value { Stop(__func__); }
- (id<GKLeaderboardViewControllerDelegate>)leaderboardDelegate { Stop(__func__); }
- (void)setLeaderboardDelegate:(id<GKLeaderboardViewControllerDelegate>)value { Stop(__func__); }
@end

@implementation GKLocalPlayer
+ (GKLocalPlayer *)local { Stop(__func__); }
+ (GKLocalPlayer *)localPlayer { Stop(__func__); }
- (BOOL)isAuthenticated { Stop(__func__); }
- (BOOL)isUnderage { Stop(__func__); }
- (BOOL)isMultiplayerGamingRestricted { Stop(__func__); }
- (BOOL)isPersonalizedCommunicationRestricted { Stop(__func__); }
- (void)loadRecentPlayersWithCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadChallengableFriendsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)fetchItemsForIdentityVerificationSignature:(void (^ _Nullable)(NSURL * _Nullable __strong, NSData * _Nullable __strong, NSData * _Nullable __strong, uint64_t, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)registerListener:(nonnull id<GKLocalPlayerListener>)listener { Stop(__func__); }
- (void)unregisterListener:(nonnull id<GKLocalPlayerListener>)listener { Stop(__func__); }
- (void)unregisterAllListeners { Stop(__func__); }
- (void)setDefaultLeaderboardCategoryID:(nullable NSString *)categoryID completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadDefaultLeaderboardCategoryIDWithCompletionHandler:(void (^ _Nullable)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)authenticateWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadFriendPlayersWithCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)generateIdentityVerificationSignatureWithCompletionHandler:(void (^ _Nullable)(NSURL * _Nullable __strong, NSData * _Nullable __strong, NSData * _Nullable __strong, uint64_t, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadDefaultLeaderboardIdentifierWithCompletionHandler:(void (^ _Nullable)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)setDefaultLeaderboardIdentifier:(nonnull NSString *)leaderboardIdentifier completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadFriendsWithCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (NSArray<NSString *> *)friends { Stop(__func__); }
- (void)loadFriendsAuthorizationStatus:(nonnull void (^)(GKFriendsAuthorizationStatus, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadFriends:(nonnull void (^)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadFriendsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers completionHandler:(nonnull void (^)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void (^)(NSViewController * _Nullable __strong, NSError * _Nullable))authenticateHandler { Stop(__func__); }
- (void)setAuthenticateHandler:(void (^)(NSViewController * _Nullable __strong, NSError * _Nullable))value { Stop(__func__); }
- (BOOL)isPresentingFriendRequestViewController { Stop(__func__); }
- (BOOL)presentFriendRequestCreatorFromWindow:(nullable NSWindow *)window error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)fetchSavedGamesWithCompletionHandler:(void (^ _Nullable)(NSArray<GKSavedGame *> * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (void)saveGameData:(nonnull NSData *)data withName:(nonnull NSString *)name completionHandler:(void (^ _Nullable)(GKSavedGame * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (void)deleteSavedGamesWithName:(nonnull NSString *)name completionHandler:(void (^ _Nullable)(NSError * _Nullable))handler { Stop(__func__); }
- (void)resolveConflictingSavedGames:(nonnull NSArray<GKSavedGame *> *)conflictingSavedGames withData:(nonnull NSData *)data completionHandler:(void (^ _Nullable)(NSArray<GKSavedGame *> * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
@end

@implementation GKMatch
- (NSArray<GKPlayer *> *)players { Stop(__func__); }
- (id<GKMatchDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<GKMatchDelegate>)value { Stop(__func__); }
- (NSUInteger)expectedPlayerCount { Stop(__func__); }
- (GKMatchProperties *)properties { Stop(__func__); }
- (NSDictionary<GKPlayer *,GKMatchProperties *> *)playerProperties { Stop(__func__); }
- (BOOL)sendData:(nonnull NSData *)data toPlayers:(nonnull NSArray<GKPlayer *> *)players dataMode:(GKMatchSendDataMode)mode error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)sendDataToAllPlayers:(nonnull NSData *)data withDataMode:(GKMatchSendDataMode)mode error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)disconnect { Stop(__func__); }
- (void)chooseBestHostingPlayerWithCompletionHandler:(nonnull void (^)(GKPlayer * _Nullable))completionHandler { Stop(__func__); }
- (void)rematchWithCompletionHandler:(void (^ _Nullable)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nullable GKVoiceChat *)voiceChatWithName:(nonnull NSString *)name { Stop(__func__); }
- (void)chooseBestHostPlayerWithCompletionHandler:(nonnull void (^)(NSString * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)sendData:(nonnull NSData *)data toPlayers:(nonnull NSArray<NSString *> *)playerIDs withDataMode:(GKMatchSendDataMode)mode error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSArray<NSString *> *)playerIDs { Stop(__func__); }
@end

@implementation GKMatchRequest
- (NSUInteger)minPlayers { Stop(__func__); }
- (void)setMinPlayers:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)maxPlayers { Stop(__func__); }
- (void)setMaxPlayers:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)playerGroup { Stop(__func__); }
- (void)setPlayerGroup:(NSUInteger)value { Stop(__func__); }
- (uint32_t)playerAttributes { Stop(__func__); }
- (void)setPlayerAttributes:(uint32_t)value { Stop(__func__); }
- (NSArray<GKPlayer *> *)recipients { Stop(__func__); }
- (void)setRecipients:(NSArray<GKPlayer *> *)value { Stop(__func__); }
- (NSString *)inviteMessage { Stop(__func__); }
- (void)setInviteMessage:(NSString *)value { Stop(__func__); }
- (NSUInteger)defaultNumberOfPlayers { Stop(__func__); }
- (void)setDefaultNumberOfPlayers:(NSUInteger)value { Stop(__func__); }
- (BOOL)restrictToAutomatch { Stop(__func__); }
- (void)setRestrictToAutomatch:(BOOL)value { Stop(__func__); }
- (void (^)(GKPlayer * _Nonnull __strong, GKInviteRecipientResponse))recipientResponseHandler { Stop(__func__); }
- (void)setRecipientResponseHandler:(void (^)(GKPlayer * _Nonnull __strong, GKInviteRecipientResponse))value { Stop(__func__); }
- (void (^)(NSString * _Nonnull __strong, GKInviteeResponse))inviteeResponseHandler { Stop(__func__); }
- (void)setInviteeResponseHandler:(void (^)(NSString * _Nonnull __strong, GKInviteeResponse))value { Stop(__func__); }
+ (NSUInteger)maxPlayersAllowedForMatchOfType:(GKMatchType)matchType { Stop(__func__); }
- (NSArray<NSString *> *)playersToInvite { Stop(__func__); }
- (void)setPlayersToInvite:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSString *)queueName { Stop(__func__); }
- (void)setQueueName:(NSString *)value { Stop(__func__); }
- (GKMatchProperties *)properties { Stop(__func__); }
- (void)setProperties:(GKMatchProperties *)value { Stop(__func__); }
- (NSDictionary<GKPlayer *,GKMatchProperties *> *)recipientProperties { Stop(__func__); }
- (void)setRecipientProperties:(NSDictionary<GKPlayer *,GKMatchProperties *> *)value { Stop(__func__); }
@end

@implementation GKMatchedPlayers
- (GKMatchProperties *)properties { Stop(__func__); }
- (NSArray<GKPlayer *> *)players { Stop(__func__); }
- (NSDictionary<GKPlayer *,GKMatchProperties *> *)playerProperties { Stop(__func__); }
@end

@implementation GKMatchmaker
+ (nonnull GKMatchmaker *)sharedMatchmaker { Stop(__func__); }
- (void)matchForInvite:(nonnull GKInvite *)invite completionHandler:(void (^ _Nullable)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)findMatchForRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(void (^ _Nullable)(GKMatch * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)findPlayersForHostedRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)findMatchedPlayers:(nonnull GKMatchRequest *)request withCompletionHandler:(nonnull void (^)(GKMatchedPlayers * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)addPlayersToMatch:(nonnull GKMatch *)match matchRequest:(nonnull GKMatchRequest *)matchRequest completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (void)cancelPendingInviteToPlayer:(nonnull GKPlayer *)player { Stop(__func__); }
- (void)finishMatchmakingForMatch:(nonnull GKMatch *)match { Stop(__func__); }
- (void)queryPlayerGroupActivity:(NSUInteger)playerGroup withCompletionHandler:(void (^ _Nullable)(NSInteger, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)queryActivityWithCompletionHandler:(void (^ _Nullable)(NSInteger, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)queryQueueActivity:(nonnull NSString *)queueName withCompletionHandler:(void (^ _Nullable)(NSInteger, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)startBrowsingForNearbyPlayersWithHandler:(void (^ _Nullable)(GKPlayer * _Nonnull __strong, BOOL))reachableHandler { Stop(__func__); }
- (void)stopBrowsingForNearbyPlayers { Stop(__func__); }
- (void)startGroupActivityWithPlayerHandler:(nonnull void (^)(GKPlayer * _Nonnull))handler { Stop(__func__); }
- (void)stopGroupActivity { Stop(__func__); }
- (void (^)(GKInvite * _Nonnull __strong, NSArray * _Nullable))inviteHandler { Stop(__func__); }
- (void)setInviteHandler:(void (^)(GKInvite * _Nonnull __strong, NSArray * _Nullable))value { Stop(__func__); }
- (void)startBrowsingForNearbyPlayersWithReachableHandler:(void (^ _Nullable)(NSString * _Nonnull __strong, BOOL))reachableHandler { Stop(__func__); }
- (void)cancelInviteToPlayer:(nonnull NSString *)playerID { Stop(__func__); }
- (void)findPlayersForHostedMatchRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation GKMatchmakerViewController
- (id<GKMatchmakerViewControllerDelegate>)matchmakerDelegate { Stop(__func__); }
- (void)setMatchmakerDelegate:(id<GKMatchmakerViewControllerDelegate>)value { Stop(__func__); }
- (GKMatchRequest *)matchRequest { Stop(__func__); }
- (BOOL)isHosted { Stop(__func__); }
- (void)setHosted:(BOOL)value { Stop(__func__); }
- (GKMatchmakingMode)matchmakingMode { Stop(__func__); }
- (void)setMatchmakingMode:(GKMatchmakingMode)value { Stop(__func__); }
- (BOOL)canStartWithMinimumPlayers { Stop(__func__); }
- (void)setCanStartWithMinimumPlayers:(BOOL)value { Stop(__func__); }
- (nullable id)initWithMatchRequest:(nonnull GKMatchRequest *)request { Stop(__func__); }
- (nullable id)initWithInvite:(nonnull GKInvite *)invite { Stop(__func__); }
- (void)addPlayersToMatch:(nonnull GKMatch *)match { Stop(__func__); }
- (void)setHostedPlayer:(nonnull GKPlayer *)player didConnect:(BOOL)connected { Stop(__func__); }
- (NSString *)defaultInvitationMessage { Stop(__func__); }
- (void)setDefaultInvitationMessage:(NSString *)value { Stop(__func__); }
- (void)setHostedPlayer:(nonnull NSString *)playerID connected:(BOOL)connected { Stop(__func__); }
@end

@implementation GKNotificationBanner
+ (void)showBannerWithTitle:(nullable NSString *)title message:(nullable NSString *)message completionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
+ (void)showBannerWithTitle:(nullable NSString *)title message:(nullable NSString *)message duration:(NSTimeInterval)duration completionHandler:(void (^ _Nullable)(void))completionHandler { Stop(__func__); }
@end

@implementation GKPlayer
- (BOOL)scopedIDsArePersistent { Stop(__func__); }
- (NSString *)gamePlayerID { Stop(__func__); }
- (NSString *)teamPlayerID { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (NSString *)alias { Stop(__func__); }
+ (nonnull instancetype)anonymousGuestPlayerWithIdentifier:(nonnull NSString *)guestIdentifier { Stop(__func__); }
- (NSString *)guestIdentifier { Stop(__func__); }
- (BOOL)isInvitable { Stop(__func__); }
- (void)loadPhotoForSize:(GKPhotoSize)size withCompletionHandler:(void (^ _Nullable)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)isFriend { Stop(__func__); }
- (NSString *)playerID { Stop(__func__); }
+ (void)loadPlayersForIdentifiers:(nonnull NSArray<NSString *> *)identifiers withCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation GKSavedGame
- (NSString *)name { Stop(__func__); }
- (NSString *)deviceName { Stop(__func__); }
- (NSDate *)modificationDate { Stop(__func__); }
- (void)loadDataWithCompletionHandler:(void (^ _Nullable)(NSData * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation GKScore
- (nonnull instancetype)initWithLeaderboardIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithLeaderboardIdentifier:(nonnull NSString *)identifier player:(nonnull GKPlayer *)player { Stop(__func__); }
- (int64_t)value { Stop(__func__); }
- (void)setValue:(int64_t)value { Stop(__func__); }
- (NSString *)formattedValue { Stop(__func__); }
- (NSString *)leaderboardIdentifier { Stop(__func__); }
- (void)setLeaderboardIdentifier:(NSString *)value { Stop(__func__); }
- (uint64_t)context { Stop(__func__); }
- (void)setContext:(uint64_t)value { Stop(__func__); }
- (NSDate *)date { Stop(__func__); }
- (GKPlayer *)player { Stop(__func__); }
- (NSInteger)rank { Stop(__func__); }
- (BOOL)shouldSetDefaultLeaderboard { Stop(__func__); }
- (void)setShouldSetDefaultLeaderboard:(BOOL)value { Stop(__func__); }
+ (void)reportScores:(nonnull NSArray<GKScore *> *)scores withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)reportScores:(nonnull NSArray<GKScore *> *)scores withEligibleChallenges:(nonnull NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)reportLeaderboardScores:(nonnull NSArray<GKLeaderboardScore *> *)scores withEligibleChallenges:(nonnull NSArray<GKChallenge *> *)challenges withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)issueChallengeToPlayers:(nullable NSArray<NSString *> *)playerIDs message:(nullable NSString *)message { Stop(__func__); }
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completionHandler:(nullable GKChallengeComposeCompletionBlock)completionHandler { Stop(__func__); }
- (nonnull NSViewController *)challengeComposeControllerWithMessage:(nullable NSString *)message players:(nullable NSArray<GKPlayer *> *)players completion:(nullable GKChallengeComposeHandler)completionHandler { Stop(__func__); }
- (void)reportScoreWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithCategory:(nullable NSString *)category { Stop(__func__); }
- (NSString *)category { Stop(__func__); }
- (void)setCategory:(NSString *)value { Stop(__func__); }
- (nullable instancetype)initWithLeaderboardIdentifier:(nonnull NSString *)identifier forPlayer:(nonnull NSString *)playerID { Stop(__func__); }
- (NSString *)playerID { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation GKScoreChallenge
- (GKScore *)score { Stop(__func__); }
- (GKLeaderboardEntry *)leaderboardEntry { Stop(__func__); }
@end

@implementation GKSession
- (id)initWithSessionID:(NSString *)sessionID displayName:(NSString *)name sessionMode:(GKSessionMode)mode { Stop(__func__); }
- (id<GKSessionDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<GKSessionDelegate>)value { Stop(__func__); }
- (NSString *)sessionID { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (GKSessionMode)sessionMode { Stop(__func__); }
- (NSString *)peerID { Stop(__func__); }
- (BOOL)isAvailable { Stop(__func__); }
- (void)setAvailable:(BOOL)value { Stop(__func__); }
- (NSTimeInterval)disconnectTimeout { Stop(__func__); }
- (void)setDisconnectTimeout:(NSTimeInterval)value { Stop(__func__); }
- (NSString *)displayNameForPeer:(NSString *)peerID { Stop(__func__); }
- (BOOL)sendData:(NSData *)data toPeers:(NSArray *)peers withDataMode:(GKSendDataMode)mode error:(NSError * *)error { Stop(__func__); }
- (BOOL)sendDataToAllPeers:(NSData *)data withDataMode:(GKSendDataMode)mode error:(NSError * *)error { Stop(__func__); }
- (void)setDataReceiveHandler:(id)handler withContext:(void *)context { Stop(__func__); }
- (void)connectToPeer:(NSString *)peerID withTimeout:(NSTimeInterval)timeout { Stop(__func__); }
- (void)cancelConnectToPeer:(NSString *)peerID { Stop(__func__); }
- (BOOL)acceptConnectionFromPeer:(NSString *)peerID error:(NSError * *)error { Stop(__func__); }
- (void)denyConnectionFromPeer:(NSString *)peerID { Stop(__func__); }
- (void)disconnectPeerFromAllPeers:(NSString *)peerID { Stop(__func__); }
- (void)disconnectFromAllPeers { Stop(__func__); }
- (NSArray *)peersWithConnectionState:(GKPeerConnectionState)state { Stop(__func__); }
@end

@implementation GKTurnBasedEventHandler
+ (nonnull GKTurnBasedEventHandler *)sharedTurnBasedEventHandler { Stop(__func__); }
- (NSObject<GKTurnBasedEventHandlerDelegate> *)delegate { Stop(__func__); }
- (void)setDelegate:(NSObject<GKTurnBasedEventHandlerDelegate> *)value { Stop(__func__); }
@end

@implementation GKTurnBasedExchange
- (NSString *)exchangeID { Stop(__func__); }
- (GKTurnBasedParticipant *)sender { Stop(__func__); }
- (NSArray<GKTurnBasedParticipant *> *)recipients { Stop(__func__); }
- (GKTurnBasedExchangeStatus)status { Stop(__func__); }
- (NSString *)message { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (NSDate *)sendDate { Stop(__func__); }
- (NSDate *)timeoutDate { Stop(__func__); }
- (NSDate *)completionDate { Stop(__func__); }
- (NSArray<GKTurnBasedExchangeReply *> *)replies { Stop(__func__); }
- (void)cancelWithLocalizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)replyWithLocalizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments data:(nonnull NSData *)data completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation GKTurnBasedExchangeReply
- (GKTurnBasedParticipant *)recipient { Stop(__func__); }
- (NSString *)message { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (NSDate *)replyDate { Stop(__func__); }
@end

@implementation GKTurnBasedMatch
- (NSString *)matchID { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
- (NSArray<GKTurnBasedParticipant *> *)participants { Stop(__func__); }
- (GKTurnBasedMatchStatus)status { Stop(__func__); }
- (GKTurnBasedParticipant *)currentParticipant { Stop(__func__); }
- (NSData *)matchData { Stop(__func__); }
- (void)setLocalizableMessageWithKey:(nonnull NSString *)key arguments:(nullable NSArray<NSString *> *)arguments { Stop(__func__); }
- (NSString *)message { Stop(__func__); }
- (void)setMessage:(NSString *)value { Stop(__func__); }
- (NSUInteger)matchDataMaximumSize { Stop(__func__); }
- (NSArray<GKTurnBasedExchange *> *)exchanges { Stop(__func__); }
- (NSArray<GKTurnBasedExchange *> *)activeExchanges { Stop(__func__); }
- (NSArray<GKTurnBasedExchange *> *)completedExchanges { Stop(__func__); }
- (NSUInteger)exchangeDataMaximumSize { Stop(__func__); }
- (NSUInteger)exchangeMaxInitiatedExchangesPerPlayer { Stop(__func__); }
+ (void)findMatchForRequest:(nonnull GKMatchRequest *)request withCompletionHandler:(nonnull void (^)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)loadMatchesWithCompletionHandler:(void (^ _Nullable)(NSArray<GKTurnBasedMatch *> * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)loadMatchWithID:(nonnull NSString *)matchID withCompletionHandler:(void (^ _Nullable)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)rematchWithCompletionHandler:(void (^ _Nullable)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)acceptInviteWithCompletionHandler:(void (^ _Nullable)(GKTurnBasedMatch * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)declineInviteWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)removeWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)loadMatchDataWithCompletionHandler:(void (^ _Nullable)(NSData * _Nullable_result __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)endTurnWithNextParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)nextParticipants turnTimeout:(NSTimeInterval)timeout matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)participantQuitInTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome nextParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)nextParticipants turnTimeout:(NSTimeInterval)timeout matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)participantQuitOutOfTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)endMatchInTurnWithMatchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)endMatchInTurnWithMatchData:(nonnull NSData *)matchData scores:(nullable NSArray<GKScore *> *)scores achievements:(nullable NSArray<GKAchievement *> *)achievements completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)endMatchInTurnWithMatchData:(nonnull NSData *)matchData leaderboardScores:(nonnull NSArray<GKLeaderboardScore *> *)scores achievements:(nonnull NSArray *)achievements completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveCurrentTurnWithMatchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveMergedMatchData:(nonnull NSData *)matchData withResolvedExchanges:(nonnull NSArray<GKTurnBasedExchange *> *)exchanges completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)sendExchangeToParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)participants data:(nonnull NSData *)data localizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments timeout:(NSTimeInterval)timeout completionHandler:(void (^ _Nullable)(GKTurnBasedExchange * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)sendReminderToParticipants:(nonnull NSArray<GKTurnBasedParticipant *> *)participants localizableMessageKey:(nonnull NSString *)key arguments:(nonnull NSArray<NSString *> *)arguments completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)endTurnWithNextParticipant:(nonnull GKTurnBasedParticipant *)nextParticipant matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)participantQuitInTurnWithOutcome:(GKTurnBasedMatchOutcome)matchOutcome nextParticipant:(nonnull GKTurnBasedParticipant *)nextParticipant matchData:(nonnull NSData *)matchData completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation GKTurnBasedMatchmakerViewController
- (id<GKTurnBasedMatchmakerViewControllerDelegate>)turnBasedMatchmakerDelegate { Stop(__func__); }
- (void)setTurnBasedMatchmakerDelegate:(id<GKTurnBasedMatchmakerViewControllerDelegate>)value { Stop(__func__); }
- (BOOL)showExistingMatches { Stop(__func__); }
- (void)setShowExistingMatches:(BOOL)value { Stop(__func__); }
- (GKMatchmakingMode)matchmakingMode { Stop(__func__); }
- (void)setMatchmakingMode:(GKMatchmakingMode)value { Stop(__func__); }
- (nonnull id)initWithMatchRequest:(nonnull GKMatchRequest *)request { Stop(__func__); }
@end

@implementation GKTurnBasedParticipant
- (GKPlayer *)player { Stop(__func__); }
- (NSDate *)lastTurnDate { Stop(__func__); }
- (GKTurnBasedParticipantStatus)status { Stop(__func__); }
- (GKTurnBasedMatchOutcome)matchOutcome { Stop(__func__); }
- (void)setMatchOutcome:(GKTurnBasedMatchOutcome)value { Stop(__func__); }
- (NSDate *)timeoutDate { Stop(__func__); }
- (NSString *)playerID { Stop(__func__); }
@end

@implementation GKVoiceChat
- (void)start { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (void)setPlayer:(nonnull GKPlayer *)player muted:(BOOL)isMuted { Stop(__func__); }
- (void (^)(GKPlayer * _Nonnull __strong, GKVoiceChatPlayerState))playerVoiceChatStateDidChangeHandler { Stop(__func__); }
- (void)setPlayerVoiceChatStateDidChangeHandler:(void (^)(GKPlayer * _Nonnull __strong, GKVoiceChatPlayerState))value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
- (void)setActive:(BOOL)value { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
- (NSArray<GKPlayer *> *)players { Stop(__func__); }
+ (BOOL)isVoIPAllowed { Stop(__func__); }
- (void (^)(NSString * _Nonnull __strong, GKVoiceChatPlayerState))playerStateUpdateHandler { Stop(__func__); }
- (void)setPlayerStateUpdateHandler:(void (^)(NSString * _Nonnull __strong, GKVoiceChatPlayerState))value { Stop(__func__); }
- (NSArray<NSString *> *)playerIDs { Stop(__func__); }
- (void)setMute:(BOOL)isMuted forPlayer:(nonnull NSString *)playerID { Stop(__func__); }
@end
