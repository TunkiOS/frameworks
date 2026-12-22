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
@interface GKTurnBasedMatchmakerViewController : NSViewController <GKViewController>
#else
@interface GKTurnBasedMatchmakerViewController : UINavigationController
#endif
@end

@interface GKTurnBasedMatchmakerViewController()
@property (readwrite, nonatomic, weak, nullable) id<GKTurnBasedMatchmakerViewControllerDelegate> turnBasedMatchmakerDelegate;
@property (assign, readwrite, nonatomic) BOOL showExistingMatches;
@property (assign, nonatomic) GKMatchmakingMode matchmakingMode API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (nonnull id)initWithMatchRequest:(nonnull GKMatchRequest *)request;
@end

API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol GKTurnBasedMatchmakerViewControllerDelegate <NSObject>
- (void)turnBasedMatchmakerViewControllerWasCancelled:(nonnull GKTurnBasedMatchmakerViewController *)viewController API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)turnBasedMatchmakerViewController:(nonnull GKTurnBasedMatchmakerViewController *)viewController didFailWithError:(nonnull NSError *)error API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@optional
- (void)turnBasedMatchmakerViewController:(nonnull GKTurnBasedMatchmakerViewController *)viewController didFindMatch:(nonnull GKTurnBasedMatch *)match API_DEPRECATED("No longer supported.", ios(5.0, 9.0), macos(10.8, 10.11), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
- (void)turnBasedMatchmakerViewController:(nonnull GKTurnBasedMatchmakerViewController *)viewController playerQuitForMatch:(nonnull GKTurnBasedMatch *)match API_DEPRECATED("No longer supported.", ios(5.0, 9.0), macos(10.8, 10.11), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
