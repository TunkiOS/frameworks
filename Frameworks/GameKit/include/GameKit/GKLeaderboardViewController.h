#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <GameKit/GKLeaderboard.h>
#import <GameKit/GKGameCenterViewController.h>

@protocol GKLeaderboardViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// Shows a leaderboard, the older way.
API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos)
@interface GKLeaderboardViewController : GKGameCenterViewController {
@protected
    NSString *_category;
    GKLeaderboardTimeScope _timeScope;
}
@end

/// What it shows.
@interface GKLeaderboardViewController()
/// From when the scores are.
@property (assign, atomic) GKLeaderboardTimeScope timeScope;
/// Which leaderboard it is.
@property (copy, atomic) NSString *category;
/// Is told when the player has seen enough.
@property (atomic, weak) id<GKLeaderboardViewControllerDelegate> leaderboardDelegate;
@end

/// Follows that view.
API_DEPRECATED("No longer supported.", ios(4.1, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos)
@protocol GKLeaderboardViewControllerDelegate <NSObject>
/// The player has seen enough.
- (void)leaderboardViewControllerDidFinish:(GKLeaderboardViewController *)viewController;
@end

#ifdef __cplusplus
}
#endif
