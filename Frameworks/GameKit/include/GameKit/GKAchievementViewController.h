#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#else
#import <UIKit/UIKit.h>
#endif
#import <GameKit/GKGameCenterViewController.h>

@protocol GKAchievementViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// Shows what there is to reach, the older way.
API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos)
@interface GKAchievementViewController : GKGameCenterViewController
/// Is told when the player has seen enough.
@property (atomic, weak) id<GKAchievementViewControllerDelegate> achievementDelegate;
@end

/// Follows that view.
API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos)
@protocol GKAchievementViewControllerDelegate <NSObject>
/// The player has seen enough.
- (void)achievementViewControllerDidFinish:(GKAchievementViewController *)viewController;
@end

#ifdef __cplusplus
}
#endif
