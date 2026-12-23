#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKChallenge.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Follows challenges, the older way.
API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos)
@protocol GKChallengeEventHandlerDelegate <NSObject>
@optional
/// The player has pressed the banner of a challenge.
- (void)localPlayerDidSelectChallenge:(GKChallenge *)challenge;
/// Whether to show a banner for a new challenge.
- (BOOL)shouldShowBannerForLocallyReceivedChallenge:(GKChallenge *)challenge;
/// There is a new challenge.
- (void)localPlayerDidReceiveChallenge:(GKChallenge *)challenge;
/// Whether to show a banner when the player has won.
- (BOOL)shouldShowBannerForLocallyCompletedChallenge:(GKChallenge *)challenge;
/// The player has won.
- (void)localPlayerDidCompleteChallenge:(GKChallenge *)challenge;
/// Whether to show a banner when a friend has won.
- (BOOL)shouldShowBannerForRemotelyCompletedChallenge:(GKChallenge *)challenge;
/// A friend has won.
- (void)remotePlayerDidCompleteChallenge:(GKChallenge *)challenge;
@end

/// Tells of challenges, the older way.
API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos)
@interface GKChallengeEventHandler : NSObject
/// The program's handler.
+ (GKChallengeEventHandler *)challengeEventHandler API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
/// Is told of challenges.
@property (nonatomic, weak) id<GKChallengeEventHandlerDelegate> delegate API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
