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

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0), watchos(26.0))
@interface GKChallengeDefinition : NSObject
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@property (readonly, copy, nonatomic, nullable) NSString *groupIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull title;
@property (readonly, copy, nonatomic, nullable) NSString *details;
@property (readonly, copy, nonatomic) NSArray<NSDateComponents *> * _Nonnull durationOptions;
@property (readonly, nonatomic) BOOL isRepeatable;
@property (readonly, nonatomic, strong, nullable) GKLeaderboard *leaderboard;
@property (readonly, nonatomic) GKReleaseState releaseState;
#if TARGET_OS_OSX
- (void)loadImageWithCompletionHandler:(nonnull void (^)(NSImage * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:image()")));
#else
- (void)loadImageWithCompletionHandler:(nonnull void (^)(UIImage * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:image()")));
#endif
@end

API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0))
@interface GKChallengeDefinition(State)
+ (void)loadChallengeDefinitionsWithCompletionHandler:(nonnull void (^)(NSArray<GKChallengeDefinition *> * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:all()")));
- (void)hasActiveChallengesWithCompletionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:hasActiveChallenges()")));
@end

#ifdef __cplusplus
}
#endif
