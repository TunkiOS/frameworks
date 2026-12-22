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

enum API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKLeaderboardTimeScope : NSInteger {
    GKLeaderboardTimeScopeToday = 0,
    GKLeaderboardTimeScopeWeek,
    GKLeaderboardTimeScopeAllTime
};
enum __attribute__((enum_extensibility(open))) GKLeaderboardPlayerScope : NSInteger;
typedef enum GKLeaderboardPlayerScope GKLeaderboardPlayerScope;

enum API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKLeaderboardPlayerScope : NSInteger {
    GKLeaderboardPlayerScopeGlobal = 0,
    GKLeaderboardPlayerScopeFriendsOnly
};
enum __attribute__((enum_extensibility(open))) GKLeaderboardType : NSInteger;
typedef enum GKLeaderboardType GKLeaderboardType;

enum API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0), watchos(7.0)) GKLeaderboardType : NSInteger {
    GKLeaderboardTypeClassic,
    GKLeaderboardTypeRecurring
};
@class GKScore;
@class UIImage;
@class GKLeaderboardEntry;

API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKLeaderboard : NSObject
@property (readonly, copy, atomic, nullable) NSString *title;
@property (readonly, nonatomic, strong, nullable) NSString *groupIdentifier API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), watchos(3.0), visionos(1.0));
@property (readonly, nonatomic, strong) NSString * _Nonnull baseLeaderboardID API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@property (readonly, nonatomic) GKLeaderboardType type API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@property (readonly, nonatomic, strong, nullable) NSDate *startDate API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@property (readonly, nonatomic, strong, nullable) NSDate *nextStartDate API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@property (readonly, nonatomic) NSTimeInterval duration API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@property (readonly, copy, nonatomic) NSString * _Nonnull leaderboardDescription API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly, assign, nonatomic) GKReleaseState releaseState API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly, copy, nonatomic) NSString * _Nonnull activityIdentifier API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly, nonatomic, strong) NSDictionary<NSString *,NSString *> * _Nonnull activityProperties API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly, nonatomic) BOOL isHidden API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
+ (void)loadLeaderboardsWithIDs:(NSArray<NSString *> * _Nullable)leaderboardIDs completionHandler:(nonnull void (^)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("loadLeaderboards(IDs:completionHandler:)"))) API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
- (void)loadPreviousOccurrenceWithCompletionHandler:(nonnull void (^)(GKLeaderboard * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
+ (void)submitScore:(NSInteger)score context:(NSUInteger)context player:(nonnull GKPlayer *)player leaderboardIDs:(nonnull NSArray<NSString *> *)leaderboardIDs completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
- (void)submitScore:(NSInteger)score context:(NSUInteger)context player:(nonnull GKPlayer *)player completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
- (void)loadEntriesForPlayerScope:(GKLeaderboardPlayerScope)playerScope timeScope:(GKLeaderboardTimeScope)timeScope range:(NSRange)range completionHandler:(nonnull void (^)(GKLeaderboardEntry * _Nullable_result __strong, NSArray<GKLeaderboardEntry *> * _Nullable __strong, NSInteger, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
- (void)loadEntriesForPlayers:(nonnull NSArray<GKPlayer *> *)players timeScope:(GKLeaderboardTimeScope)timeScope completionHandler:(nonnull void (^)(GKLeaderboardEntry * _Nullable_result __strong, NSArray<GKLeaderboardEntry *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@end

@interface GKLeaderboard(Deprecated)
@property (copy, atomic, nullable) NSString *category API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
- (nullable instancetype)initWithPlayerIDs:(nullable NSArray<NSString *> *)playerIDs API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
+ (void)loadCategoriesWithCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 6.0), macos(10.8, 10.9)) API_UNAVAILABLE(tvos);
+ (void)setDefaultLeaderboard:(nullable NSString *)leaderboardIdentifier withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
@property (assign, atomic) GKLeaderboardTimeScope timeScope API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
@property (assign, atomic) GKLeaderboardPlayerScope playerScope API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
@property (copy, atomic, nullable) NSString *identifier API_DEPRECATED("No longer supported.", ios(7.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
@property (assign, atomic) NSRange range API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
@property (readonly, atomic, strong, nullable) NSArray<GKScore *> *scores API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
@property (readonly, assign, atomic) NSUInteger maxRange API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
@property (readonly, atomic, strong, nullable) GKScore *localPlayerScore API_DEPRECATED("No longer supported.", ios(4.0, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
@property (readonly, getter=isLoading) BOOL loading API_DEPRECATED("No longer supported.", ios(4.1, 14.0), macos(10.8, 11.0), tvos(9.0, 14.0), watchos(3.0, 7.0));
- (nonnull instancetype)init API_DEPRECATED("No longer supported.", ios(4.0, 14.0), tvos(9.0, 14.0), macos(10.8, 11.0), watchos(3.0, 7.0));
- (nonnull instancetype)initWithPlayers:(nonnull NSArray<GKPlayer *> *)players API_DEPRECATED("No longer supported.", ios(8.0, 14.0), tvos(9.0, 14.0), macos(10.10, 11.0), watchos(3.0, 7.0));
- (void)loadScoresWithCompletionHandler:(void (^ _Nullable)(NSArray<GKScore *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.0, 14.0), tvos(9.0, 14.0), macos(10.8, 11.0), watchos(3.0, 7.0)) __attribute__((swift_async(none)));
+ (void)loadLeaderboardsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 14.0), tvos(9.0, 14.0), macos(10.8, 11.0), watchos(3.0, 7.0));
@end

@interface GKLeaderboard(UI)
#if TARGET_OS_OSX
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.8), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
#else
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(UIImage * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.8), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
#endif
@end

#ifdef __cplusplus
}
#endif
