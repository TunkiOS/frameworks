#pragma once
#include <os/availability.h>
#import <GameKit/GKPlayer.h>
#import <GameKit/GKReleaseState.h>
#import <TargetConditionals.h>
#import <Contacts/Contacts.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKLeaderboardTimeScope : NSInteger;
typedef enum GKLeaderboardTimeScope GKLeaderboardTimeScope;

/// From when scores are.
enum API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKLeaderboardTimeScope : NSInteger {
    /// From the last day.
    GKLeaderboardTimeScopeToday = 0,
    /// From the last week.
    GKLeaderboardTimeScopeWeek,
    /// From any time.
    GKLeaderboardTimeScopeAllTime
};
enum __attribute__((enum_extensibility(open))) GKLeaderboardPlayerScope : NSInteger;
typedef enum GKLeaderboardPlayerScope GKLeaderboardPlayerScope;

/// Whose scores are meant.
enum API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKLeaderboardPlayerScope : NSInteger {
    /// Everyone's.
    GKLeaderboardPlayerScopeGlobal = 0,
    /// Those of friends.
    GKLeaderboardPlayerScopeFriendsOnly
};
enum __attribute__((enum_extensibility(open))) GKLeaderboardType : NSInteger;
typedef enum GKLeaderboardType GKLeaderboardType;

/// Whether a leaderboard starts over.
enum API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0), watchos(7.0)) GKLeaderboardType : NSInteger {
    /// It doesn't.
    GKLeaderboardTypeClassic,
    /// It does, again and again.
    GKLeaderboardTypeRecurring
};
@class GKScore;
@class UIImage;
@class GKLeaderboardEntry;

/// Scores in order.
API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKLeaderboard : NSObject
/// The title.
@property (readonly, copy, atomic, nullable) NSString *title;
/// What several games of a developer share it by.
@property (readonly, nonatomic, strong, nullable) NSString *groupIdentifier API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), watchos(3.0), visionos(1.0));
/// What tells it from others.
@property (readonly, nonatomic, strong) NSString * _Nonnull baseLeaderboardID API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// Whether it starts over.
@property (readonly, nonatomic) GKLeaderboardType type API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// When it has started, if it starts over.
@property (readonly, nonatomic, strong, nullable) NSDate *startDate API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// When it starts next, if it starts over.
@property (readonly, nonatomic, strong, nullable) NSDate *nextStartDate API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// How many seconds it goes on, if it starts over.
@property (readonly, nonatomic) NSTimeInterval duration API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// What it is about.
@property (readonly, copy, nonatomic) NSString * _Nonnull leaderboardDescription API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Whether everyone can see it.
@property (readonly, assign, nonatomic) GKReleaseState releaseState API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The activity that belongs to it.
@property (readonly, copy, nonatomic) NSString * _Nonnull activityIdentifier API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What to start that activity with.
@property (readonly, nonatomic, strong) NSDictionary<NSString *,NSString *> * _Nonnull activityProperties API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Whether players can't see it.
@property (readonly, nonatomic) BOOL isHidden API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Fetches some leaderboards, or all with nil.
+ (void)loadLeaderboardsWithIDs:(NSArray<NSString *> * _Nullable)leaderboardIDs completionHandler:(nonnull void (^)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("loadLeaderboards(IDs:completionHandler:)"))) API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// Fetches the one before, if it starts over.
- (void)loadPreviousOccurrenceWithCompletionHandler:(nonnull void (^)(GKLeaderboard * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// Sends a score to several leaderboards.
+ (void)submitScore:(NSInteger)score context:(NSUInteger)context player:(nonnull GKPlayer *)player leaderboardIDs:(nonnull NSArray<NSString *> *)leaderboardIDs completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// Sends a score.
- (void)submitScore:(NSInteger)score context:(NSUInteger)context player:(nonnull GKPlayer *)player completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// Fetches some scores, the player's own, and how many there are.
- (void)loadEntriesForPlayerScope:(GKLeaderboardPlayerScope)playerScope timeScope:(GKLeaderboardTimeScope)timeScope range:(NSRange)range completionHandler:(nonnull void (^)(GKLeaderboardEntry * _Nullable_result __strong, NSArray<GKLeaderboardEntry *> * _Nullable __strong, NSInteger, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// Fetches the scores of some players, and the player's own.
- (void)loadEntriesForPlayers:(nonnull NSArray<GKPlayer *> *)players timeScope:(GKLeaderboardTimeScope)timeScope completionHandler:(nonnull void (^)(GKLeaderboardEntry * _Nullable_result __strong, NSArray<GKLeaderboardEntry *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@end

/// Older ways.
@interface GKLeaderboard(Deprecated)
/// Which leaderboard it is, by its oldest name.
@property (copy, atomic, nullable) NSString *category API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
/// Makes one for some players by their identifiers.
- (nullable instancetype)initWithPlayerIDs:(nullable NSArray<NSString *> *)playerIDs API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
/// Fetches the names and titles of all.
+ (void)loadCategoriesWithCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 6.0), macos(10.8, 10.9)) API_UNAVAILABLE(tvos);
/// Says which one to show first.
+ (void)setDefaultLeaderboard:(nullable NSString *)leaderboardIdentifier withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
/// From when the scores are.
@property (assign, atomic) GKLeaderboardTimeScope timeScope API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
/// Whose scores to fetch.
@property (assign, atomic) GKLeaderboardPlayerScope playerScope API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
/// Which leaderboard it is.
@property (copy, atomic, nullable) NSString *identifier API_DEPRECATED("No longer supported.", ios(7.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
/// Which places to fetch, from 1.
@property (assign, atomic) NSRange range API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
/// The scores, once they were fetched.
@property (readonly, atomic, strong, nullable) NSArray<GKScore *> *scores API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
/// How many scores there are.
@property (readonly, assign, atomic) NSUInteger maxRange API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
/// The player's own score.
@property (readonly, atomic, strong, nullable) GKScore *localPlayerScore API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
/// Whether it is fetching.
@property (readonly, getter=isLoading) BOOL loading API_DEPRECATED("No longer supported.", ios(4.1, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
/// Makes one for all players.
- (nonnull instancetype)init API_DEPRECATED("No longer supported.", ios(4.0, 14.0), tvos(9.0, 14.0), macos(10.8, 11.0), watchos(3.0, 7.0));
/// Makes one for some players.
- (nonnull instancetype)initWithPlayers:(nonnull NSArray<GKPlayer *> *)players API_DEPRECATED("No longer supported.", ios(8.0, 14.0), tvos(9.0, 14.0), macos(10.10, 11.0), watchos(3.0, 7.0));
/// Fetches the scores.
- (void)loadScoresWithCompletionHandler:(void (^ _Nullable)(NSArray<GKScore *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.0, 14.0), tvos(9.0, 14.0), macos(10.8, 11.0), watchos(3.0, 7.0)) __attribute__((swift_async(none)));
/// Fetches all leaderboards.
+ (void)loadLeaderboardsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 14.0), tvos(9.0, 14.0), macos(10.8, 11.0), watchos(3.0, 7.0));
@end

/// Images of leaderboards.
@interface GKLeaderboard(UI)
#if TARGET_OS_OSX
/// Fetches the image.
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.8), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
#else
/// Fetches the image.
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(UIImage * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.8), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
#endif
@end

#ifdef __cplusplus
}
#endif
