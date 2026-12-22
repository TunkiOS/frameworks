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

API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos)
@interface GKAchievementViewController : GKGameCenterViewController
@property (atomic, weak) id<GKAchievementViewControllerDelegate> achievementDelegate;
@end

API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos)
@protocol GKAchievementViewControllerDelegate <NSObject>
- (void)achievementViewControllerDidFinish:(GKAchievementViewController *)viewController;
@end

#ifdef __cplusplus
}
#endif
