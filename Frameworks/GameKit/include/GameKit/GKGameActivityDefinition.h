#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKGameActivityPlayStyle.h>
#import <GameKit/GKReleaseState.h>

#if TARGET_OS_OSX
@class NSImage;
#else
@class UIImage;
#endif
@class GKAchievementDescription;
@class GKLeaderboard;

#ifdef __cplusplus
extern "C" {
#endif

/// A kind of activity.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface GKGameActivityDefinition : NSObject
/// What tells it from others.
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
/// What several games of a developer share it by.
@property (readonly, copy, nonatomic, nullable) NSString *groupIdentifier;
/// The title.
@property (readonly, copy, nonatomic) NSString * _Nonnull title;
/// What it is about.
@property (readonly, copy, nonatomic, nullable) NSString *details;
/// What the game wants to know of it, at first.
@property (readonly, copy, nonatomic) NSDictionary<NSString *,NSString *> * _Nonnull defaultProperties;
/// Where to go if the game can't start it.
@property (readonly, nonatomic, strong, nullable) NSURL *fallbackURL;
/// Whether others can join with a code.
@property (readonly, assign, nonatomic) BOOL supportsPartyCode;
/// The most players, or nil.
@property (readonly, nonatomic, strong, nullable) NSNumber *maxPlayers __attribute__((swift_private));
/// The fewest players, or nil.
@property (readonly, nonatomic, strong, nullable) NSNumber *minPlayers __attribute__((swift_private));
/// Whether any number can play.
@property (readonly, assign, nonatomic) BOOL supportsUnlimitedPlayers;
/// Whether they play at the same time.
@property (readonly, assign, nonatomic) GKGameActivityPlayStyle playStyle;
/// Whether everyone can see it.
@property (readonly, nonatomic) GKReleaseState releaseState;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Fetches what there is to reach in it.
- (void)loadAchievementDescriptionsWithCompletionHandler:(nonnull void (^)(NSArray<GKAchievementDescription *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:achievementDescriptions()")));
/// Fetches its leaderboards.
- (void)loadLeaderboardsWithCompletionHandler:(nonnull void (^)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:leaderboards()")));
#if TARGET_OS_OSX
/// Fetches the image.
- (void)loadImageWithCompletionHandler:(nonnull void (^)(NSImage * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:image()")));
#else
/// Fetches the image.
- (void)loadImageWithCompletionHandler:(nonnull void (^)(UIImage * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:image()")));
#endif
@end

/// What there is.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface GKGameActivityDefinition(State)
/// Fetches all kinds.
+ (void)loadGameActivityDefinitionsWithCompletionHandler:(nonnull void (^)(NSArray<GKGameActivityDefinition *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:all()")));
/// Fetches some kinds.
+ (void)loadGameActivityDefinitionsWithIDs:(NSArray<NSString *> * _Nullable)activityDefinitionIDs completionHandler:(nonnull void (^)(NSArray<GKGameActivityDefinition *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("loadGameActivityDefinitions(IDs:completionHandler:)")));
@end

#ifdef __cplusplus
}
#endif
