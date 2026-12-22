#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <GameKit/GKDefines.h>

@class GKLeaderboard;
@class UIImage;

#ifdef __cplusplus
extern "C" {
#endif

/// Leaderboards that belong together.
API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKLeaderboardSet : NSObject <NSCoding, NSSecureCoding>
/// The title.
@property (readonly, copy, atomic) NSString * _Nonnull title;
/// What several games of a developer share it by.
@property (readonly, nonatomic, strong, nullable) NSString *groupIdentifier;
/// What tells it from others.
@property (copy, atomic, nullable) NSString *identifier;
/// Fetches all sets.
+ (void)loadLeaderboardSetsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKLeaderboardSet *> * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Fetches its leaderboards.
- (void)loadLeaderboardsWithHandler:(nonnull void (^)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@end

/// Older ways.
@interface GKLeaderboardSet(Deprecated)
/// Fetches its leaderboards.
- (void)loadLeaderboardsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKLeaderboard *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(7.0, 14.0), tvos(9.0, 14.0), macos(10.10, 11.0), watchos(3.0, 7.0));
@end

/// Images of sets.
@interface GKLeaderboardSet(UI)
#if TARGET_OS_OSX
/// Fetches the image.
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(NSImage * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
#else
/// Fetches the image.
- (void)loadImageWithCompletionHandler:(void (^ _Nullable)(UIImage * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(7.0), macos(10.10), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
#endif
@end

#ifdef __cplusplus
}
#endif
