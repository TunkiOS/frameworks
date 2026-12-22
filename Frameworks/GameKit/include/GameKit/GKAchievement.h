#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>

@class GKPlayer;

#ifdef __cplusplus
extern "C" {
#endif

/// How far a player is with something to reach.
API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKAchievement : NSObject <NSCoding, NSSecureCoding>
/// Fetches how far the player is with everything they have begun.
+ (void)loadAchievementsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKAchievement *> * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Makes the player start over with everything.
+ (void)resetAchievementsWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
/// Makes one for the player on this device.
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier;
/// Makes one for a player.
- (nonnull instancetype)initWithIdentifier:(nullable NSString *)identifier player:(nonnull GKPlayer *)player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// Sends how far players are.
+ (void)reportAchievements:(nonnull NSArray<GKAchievement *> *)achievements withCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
/// What is to be reached.
@property (copy, atomic, nullable) NSString *identifier;
/// How far they are, from 0 to 100.
@property (assign, atomic) double percentComplete;
/// Whether they have reached it.
@property (readonly, getter=isCompleted, atomic) BOOL completed;
/// When it was last sent.
@property (readonly, copy, atomic) NSDate * _Nonnull lastReportedDate;
/// Whether to show a banner when it is reached.
@property (assign, atomic) BOOL showsCompletionBanner API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(3.0), visionos(1.0));
/// The player.
@property (readonly, atomic, strong, nullable) GKPlayer *player API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(3.0), visionos(1.0));
@end

/// Older ways.
@interface GKAchievement(Deprecated)
/// Sends how far the player is.
- (void)reportAchievementWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
/// Whether others can't see it yet.
@property (readonly, getter=isHidden, assign, atomic) BOOL hidden API_DEPRECATED("No longer supported.", ios(4.1, 6.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
@end

/// Ways that are gone.
@interface GKAchievement(Obsoleted)
/// Makes one for a player by their identifier.
- (nullable instancetype)initWithIdentifier:(nullable NSString *)identifier forPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(7.0, 8.0), macos(10.9, 10.10)) API_UNAVAILABLE(tvos);
/// What tells a player from others, the older way.
@property (readonly, copy, atomic, nullable) NSString *playerID API_DEPRECATED("No longer supported.", ios(7.0, 8.0), macos(10.9, 10.10)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
