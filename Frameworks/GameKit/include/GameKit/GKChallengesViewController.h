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

API_DEPRECATED("No longer supported.", macos(10.8, 10.10))
@interface GKChallengesViewController : NSViewController <GKViewController> {
@protected
    id _internal1;
    id _internal2;
    id _internal3;
    id _internal4;
}
@property (atomic, weak) id<GKChallengesViewControllerDelegate> challengeDelegate;
@end

API_DEPRECATED("No longer supported.", macos(10.8, 15.4))
@protocol GKChallengesViewControllerDelegate
- (void)challengesViewControllerDidFinish:(GKChallengesViewController *)viewController;
@end

#ifdef __cplusplus
}
#endif
#endif
