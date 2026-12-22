#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class GKPlayer;
@class GKChallenge;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(7.0, 26.0), macos(10.10, 26.0), tvos(9.0, 26.0), watchos(3.0, 26.0), visionos(1.0, 26.0))
@protocol GKChallengeListener <NSObject>
@optional
- (void)player:(nonnull GKPlayer *)player wantsToPlayChallenge:(nonnull GKChallenge *)challenge API_UNAVAILABLE(watchos);
- (void)player:(nonnull GKPlayer *)player didReceiveChallenge:(nonnull GKChallenge *)challenge API_UNAVAILABLE(watchos);
- (void)player:(nonnull GKPlayer *)player didCompleteChallenge:(nonnull GKChallenge *)challenge issuedByFriend:(nonnull GKPlayer *)friendPlayer API_UNAVAILABLE(watchos);
- (void)player:(nonnull GKPlayer *)player issuedChallengeWasCompleted:(nonnull GKChallenge *)challenge byFriend:(nonnull GKPlayer *)friendPlayer API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
