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

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface GKGameActivityDefinition : NSObject
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@property (readonly, copy, nonatomic, nullable) NSString *groupIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull title;
@property (readonly, copy, nonatomic, nullable) NSString *details;
@property (readonly, copy, nonatomic) NSDictionary<NSString *,NSString *> * _Nonnull defaultProperties;
@property (readonly, nonatomic, strong, nullable) NSURL *fallbackURL;
@property (readonly, assign, nonatomic) BOOL supportsPartyCode;
@property (readonly, nonatomic, strong, nullable) NSNumber *maxPlayers __attribute__((swift_private));
@property (readonly, nonatomic, strong, nullable) NSNumber *minPlayers __attribute__((swift_private));
@property (readonly, assign, nonatomic) BOOL supportsUnlimitedPlayers;
@property (readonly, assign, nonatomic) GKGameActivityPlayStyle playStyle;
@property (readonly, nonatomic) GKReleaseState releaseState;
- (nonnull instancetype)init __attribute__((unavailable));
- (void)loadAchievementDescriptionsWithCompletionHandler:(nonnull void (^)(NSArray<GKAchievementDescription *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:achievementDescriptions()")));
- (void)loadLeaderboardsWithCompletionHandler:(nonnull void (^)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:leaderboards()")));
#if TARGET_OS_OSX
- (void)loadImageWithCompletionHandler:(nonnull void (^)(NSImage * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:image()")));
#else
- (void)loadImageWithCompletionHandler:(nonnull void (^)(UIImage * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:image()")));
#endif
@end

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface GKGameActivityDefinition(State)
+ (void)loadGameActivityDefinitionsWithCompletionHandler:(nonnull void (^)(NSArray<GKGameActivityDefinition *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:all()")));
+ (void)loadGameActivityDefinitionsWithIDs:(NSArray<NSString *> * _Nullable)activityDefinitionIDs completionHandler:(nonnull void (^)(NSArray<GKGameActivityDefinition *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("loadGameActivityDefinitions(IDs:completionHandler:)")));
@end

#ifdef __cplusplus
}
#endif
