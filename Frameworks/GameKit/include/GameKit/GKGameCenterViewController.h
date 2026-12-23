#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <GameKit/GKLeaderboard.h>
#import <GameKit/GKAchievement.h>

@protocol GKGameCenterControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) API_UNAVAILABLE(watchos) GKGameCenterViewControllerState : NSInteger;
typedef enum GKGameCenterViewControllerState GKGameCenterViewControllerState API_UNAVAILABLE(watchos);

/// Which part of Game Center to show.
enum API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) GKGameCenterViewControllerState : NSInteger {
    /// The usual one.
    GKGameCenterViewControllerStateDefault API_UNAVAILABLE(watchos) = -1,
    /// The leaderboards.
    GKGameCenterViewControllerStateLeaderboards API_UNAVAILABLE(watchos),
    /// What there is to reach.
    GKGameCenterViewControllerStateAchievements API_UNAVAILABLE(watchos),
    /// The challenges.
    GKGameCenterViewControllerStateChallenges API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos),
    /// The player's profile.
    GKGameCenterViewControllerStateLocalPlayerProfile API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos),
    /// The first page.
    GKGameCenterViewControllerStateDashboard API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos),
    /// The player's friends.
    GKGameCenterViewControllerStateLocalPlayerFriendsList API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
};

#ifdef __cplusplus
}
#endif

#if TARGET_OS_OSX
#import <Cocoa/Cocoa.h>
#else
#import <UIKit/UIKit.h>
#endif
#import <GameKit/GKDialogController.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.9, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos)
#if TARGET_OS_OSX
/// Shows Game Center.
@interface GKGameCenterViewController : NSViewController <GKViewController>
#else
/// Shows Game Center.
@interface GKGameCenterViewController : UINavigationController
#endif
@end

/// What it shows.
@interface GKGameCenterViewController()
/// Is told when the player has seen enough.
@property (atomic, weak, nullable) id<GKGameCenterControllerDelegate> gameCenterDelegate;
/// Makes one for a part of Game Center.
- (nonnull instancetype)initWithState:(GKGameCenterViewControllerState)state API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Makes one for a leaderboard, by its identifier.
- (nonnull instancetype)initWithLeaderboardID:(nonnull NSString *)leaderboardID playerScope:(GKLeaderboardPlayerScope)playerScope timeScope:(GKLeaderboardTimeScope)timeScope API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Makes one for a leaderboard.
- (nonnull instancetype)initWithLeaderboard:(nonnull GKLeaderboard *)leaderboard playerScope:(GKLeaderboardPlayerScope)playerScope API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Makes one for a set of leaderboards.
- (nonnull instancetype)initWithLeaderboardSetID:(nonnull NSString *)leaderboardSetID API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Makes one for something to reach.
- (nonnull instancetype)initWithAchievementID:(nonnull NSString *)achievementID API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// Makes one for a player's profile.
- (nonnull instancetype)initWithPlayer:(nonnull GKPlayer *)player API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@end

/// Older ways to say what it shows.
@interface GKGameCenterViewController(Deprecated)
/// Which part it shows.
@property (assign, atomic) GKGameCenterViewControllerState viewState API_DEPRECATED("No longer supported.", ios(6.0, 14.0), macos(10.9, 11.0), tvos(9.0, 14.0)) API_UNAVAILABLE(watchos);
/// From when the scores are.
@property (assign, nonatomic) GKLeaderboardTimeScope leaderboardTimeScope API_DEPRECATED("No longer supported.", ios(4.1, 14.0), macos(10.8, 11.0)) API_UNAVAILABLE(tvos, watchos);
/// Which leaderboard it shows.
@property (nonatomic, strong, nullable) NSString *leaderboardIdentifier API_DEPRECATED("No longer supported.", ios(7.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0)) API_UNAVAILABLE(watchos);
/// Which leaderboard it shows, by its oldest name.
@property (nonatomic, strong, nullable) NSString *leaderboardCategory API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

/// Follows that view.
API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos)
@protocol GKGameCenterControllerDelegate <NSObject>
/// The player has seen enough.
- (void)gameCenterViewControllerDidFinish:(nonnull GKGameCenterViewController *)gameCenterViewController API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
