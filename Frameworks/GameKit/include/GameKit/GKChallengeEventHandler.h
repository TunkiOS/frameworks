#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKChallenge.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos)
@protocol GKChallengeEventHandlerDelegate <NSObject>
@optional
- (void)localPlayerDidSelectChallenge:(GKChallenge *)challenge;
- (BOOL)shouldShowBannerForLocallyReceivedChallenge:(GKChallenge *)challenge;
- (void)localPlayerDidReceiveChallenge:(GKChallenge *)challenge;
- (BOOL)shouldShowBannerForLocallyCompletedChallenge:(GKChallenge *)challenge;
- (void)localPlayerDidCompleteChallenge:(GKChallenge *)challenge;
- (BOOL)shouldShowBannerForRemotelyCompletedChallenge:(GKChallenge *)challenge;
- (void)remotePlayerDidCompleteChallenge:(GKChallenge *)challenge;
@end

API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos)
@interface GKChallengeEventHandler : NSObject
+ (GKChallengeEventHandler *)challengeEventHandler API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, weak) id<GKChallengeEventHandlerDelegate> delegate API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
