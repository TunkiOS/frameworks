#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <TargetConditionals.h>
#import <GameKit/GKLeaderboard.h>
#import <GameKit/GKReleaseState.h>

#if TARGET_OS_OSX
@class NSImage;
#else
@class UIImage;
#endif

#ifdef __cplusplus
extern "C" {
#endif

/// A kind of challenge that friends can start.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0), watchos(26.0))
@interface GKChallengeDefinition : NSObject
/// What tells it from others.
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
/// What several games of a developer share it by.
@property (readonly, copy, nonatomic, nullable) NSString *groupIdentifier;
/// The title.
@property (readonly, copy, nonatomic) NSString * _Nonnull title;
/// What it is about.
@property (readonly, copy, nonatomic, nullable) NSString *details;
/// How long it can take.
@property (readonly, copy, nonatomic) NSArray<NSDateComponents *> * _Nonnull durationOptions;
/// Whether players can try more than once.
@property (readonly, nonatomic) BOOL isRepeatable;
/// The leaderboard that counts.
@property (readonly, nonatomic, strong, nullable) GKLeaderboard *leaderboard;
/// Whether everyone can see it.
@property (readonly, nonatomic) GKReleaseState releaseState;
#if TARGET_OS_OSX
/// Fetches the image.
- (void)loadImageWithCompletionHandler:(nonnull void (^)(NSImage * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:image()")));
#else
/// Fetches the image.
- (void)loadImageWithCompletionHandler:(nonnull void (^)(UIImage * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:image()")));
#endif
@end

/// What is going on.
API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface GKChallengeDefinition(State)
/// Fetches all kinds.
+ (void)loadChallengeDefinitionsWithCompletionHandler:(nonnull void (^)(NSArray<GKChallengeDefinition *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:all()")));
/// Finds whether the player is in one of this kind.
- (void)hasActiveChallengesWithCompletionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:hasActiveChallenges()")));
@end

#ifdef __cplusplus
}
#endif
