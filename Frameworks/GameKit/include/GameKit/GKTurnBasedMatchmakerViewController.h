#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>

@protocol GKTurnBasedMatchmakerViewControllerDelegate;
@class GKMatchmakerViewController;
@class GKTurnBasedMatch;
@class GKMatchRequest;

#import <GameKit/GKMatchmakerViewController.h>
#import <GameKit/GKDialogController.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
#if TARGET_OS_OSX
/// Lets the player choose a match with turns.
@interface GKTurnBasedMatchmakerViewController : NSViewController <GKViewController>
#else
/// Lets the player choose a match with turns.
@interface GKTurnBasedMatchmakerViewController : UINavigationController
#endif
@end

/// What it shows.
@interface GKTurnBasedMatchmakerViewController()
/// Follows it.
@property (readwrite, nonatomic, weak, nullable) id<GKTurnBasedMatchmakerViewControllerDelegate> turnBasedMatchmakerDelegate;
/// Whether matches that have started are shown.
@property (assign, readwrite, nonatomic) BOOL showExistingMatches;
/// Who the player can choose.
@property (assign, nonatomic) GKMatchmakingMode matchmakingMode API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Makes one for a request.
- (nonnull id)initWithMatchRequest:(nonnull GKMatchRequest *)request;
@end

/// Follows that view.
API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol GKTurnBasedMatchmakerViewControllerDelegate <NSObject>
/// The player has changed their mind.
- (void)turnBasedMatchmakerViewControllerWasCancelled:(nonnull GKTurnBasedMatchmakerViewController *)viewController API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// No match could be found.
- (void)turnBasedMatchmakerViewController:(nonnull GKTurnBasedMatchmakerViewController *)viewController didFailWithError:(nonnull NSError *)error API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@optional
/// There is a match.
- (void)turnBasedMatchmakerViewController:(nonnull GKTurnBasedMatchmakerViewController *)viewController didFindMatch:(nonnull GKTurnBasedMatch *)match API_DEPRECATED("No longer supported.", ios(5.0, 9.0), macos(10.8, 10.11), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
/// The player wants to leave a match.
- (void)turnBasedMatchmakerViewController:(nonnull GKTurnBasedMatchmakerViewController *)viewController playerQuitForMatch:(nonnull GKTurnBasedMatch *)match API_DEPRECATED("No longer supported.", ios(5.0, 9.0), macos(10.8, 10.11), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
