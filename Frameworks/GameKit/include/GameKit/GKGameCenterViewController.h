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

enum API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos) GKGameCenterViewControllerState : NSInteger {
    GKGameCenterViewControllerStateDefault API_UNAVAILABLE(watchos) = -1,
    GKGameCenterViewControllerStateLeaderboards API_UNAVAILABLE(watchos),
    GKGameCenterViewControllerStateAchievements API_UNAVAILABLE(watchos),
    GKGameCenterViewControllerStateChallenges API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos),
    GKGameCenterViewControllerStateLocalPlayerProfile API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos),
    GKGameCenterViewControllerStateDashboard API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos),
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
@interface GKGameCenterViewController : NSViewController <GKViewController>
#else
@interface GKGameCenterViewController : UINavigationController
#endif
@end

@interface GKGameCenterViewController()
@property (atomic, weak, nullable) id<GKGameCenterControllerDelegate> gameCenterDelegate;
- (nonnull instancetype)initWithState:(GKGameCenterViewControllerState)state API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
- (nonnull instancetype)initWithLeaderboardID:(nonnull NSString *)leaderboardID playerScope:(GKLeaderboardPlayerScope)playerScope timeScope:(GKLeaderboardTimeScope)timeScope API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
- (nonnull instancetype)initWithLeaderboard:(nonnull GKLeaderboard *)leaderboard playerScope:(GKLeaderboardPlayerScope)playerScope API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
- (nonnull instancetype)initWithLeaderboardSetID:(nonnull NSString *)leaderboardSetID API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (nonnull instancetype)initWithAchievementID:(nonnull NSString *)achievementID API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0)) API_UNAVAILABLE(watchos);
- (nonnull instancetype)initWithPlayer:(nonnull GKPlayer *)player API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@end

@interface GKGameCenterViewController(Deprecated)
@property (assign, atomic) GKGameCenterViewControllerState viewState API_DEPRECATED("No longer supported.", ios(6.0, 14.0), macos(10.9, 11.0), tvos(9.0, 14.0)) API_UNAVAILABLE(watchos);
@property (assign, nonatomic) GKLeaderboardTimeScope leaderboardTimeScope API_DEPRECATED("No longer supported.", ios(4.1, 14.0), macos(10.8, 11.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, strong, nullable) NSString *leaderboardIdentifier API_DEPRECATED("No longer supported.", ios(7.0, 14.0), macos(10.10, 11.0), tvos(9.0, 14.0)) API_UNAVAILABLE(watchos);
@property (nonatomic, strong, nullable) NSString *leaderboardCategory API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0)) API_UNAVAILABLE(watchos)
@protocol GKGameCenterControllerDelegate <NSObject>
- (void)gameCenterViewControllerDidFinish:(nonnull GKGameCenterViewController *)gameCenterViewController API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
