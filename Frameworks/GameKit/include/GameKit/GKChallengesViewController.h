#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <GameKit/GKGameCenterViewController.h>

@protocol GKChallengesViewControllerDelegate;

#import <GameKit/GKDialogController.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Shows challenges, the older way.
API_DEPRECATED("No longer supported.", macos(10.8, 10.10))
@interface GKChallengesViewController : NSViewController <GKViewController> {
@protected
    id _internal1;
    id _internal2;
    id _internal3;
    id _internal4;
}
/// Is told when the player has seen enough.
@property (atomic, weak) id<GKChallengesViewControllerDelegate> challengeDelegate;
@end

/// Follows that view.
API_DEPRECATED("No longer supported.", macos(10.8, 15.4))
@protocol GKChallengesViewControllerDelegate
/// The player has seen enough.
- (void)challengesViewControllerDidFinish:(GKChallengesViewController *)viewController;
@end

#ifdef __cplusplus
}
#endif
#endif
