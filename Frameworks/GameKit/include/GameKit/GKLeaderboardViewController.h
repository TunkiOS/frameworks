#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <GameKit/GKLeaderboard.h>
#import <GameKit/GKGameCenterViewController.h>

@protocol GKLeaderboardViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos)
@interface GKLeaderboardViewController : GKGameCenterViewController {
@protected
    NSString *_category;
    GKLeaderboardTimeScope _timeScope;
}
@end

@interface GKLeaderboardViewController()
@property (assign, atomic) GKLeaderboardTimeScope timeScope;
@property (copy, atomic) NSString *category;
@property (atomic, weak) id<GKLeaderboardViewControllerDelegate> leaderboardDelegate;
@end

API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos)
@protocol GKLeaderboardViewControllerDelegate <NSObject>
- (void)leaderboardViewControllerDidFinish:(GKLeaderboardViewController *)viewController;
@end

#ifdef __cplusplus
}
#endif
