#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>

@class GKMatchRequest;
@class GKInvite;
@class GKMatch;
@class GKPlayer;
@protocol GKMatchmakerViewControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKMatchmakingMode : NSInteger;
typedef enum GKMatchmakingMode GKMatchmakingMode;

enum API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) GKMatchmakingMode : NSInteger {
    GKMatchmakingModeDefault = 0,
    GKMatchmakingModeNearbyOnly = 1,
    GKMatchmakingModeAutomatchOnly = 2,
    GKMatchmakingModeInviteOnly API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) = 3
};

#ifdef __cplusplus
}
#endif

#import <GameKit/GKDialogController.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
#if TARGET_OS_OSX
@interface GKMatchmakerViewController : NSViewController <GKViewController>
#else
@interface GKMatchmakerViewController : UINavigationController
#endif
@property (nonatomic, weak, nullable) id<GKMatchmakerViewControllerDelegate> matchmakerDelegate;
@property (readonly, nonatomic, strong) GKMatchRequest * _Nonnull matchRequest;
@property (getter=isHosted, assign, nonatomic) BOOL hosted;
@property (assign, nonatomic) GKMatchmakingMode matchmakingMode API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (assign, nonatomic) BOOL canStartWithMinimumPlayers API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
- (nullable id)initWithMatchRequest:(nonnull GKMatchRequest *)request;
- (nullable id)initWithInvite:(nonnull GKInvite *)invite;
- (void)addPlayersToMatch:(nonnull GKMatch *)match API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0));
- (void)setHostedPlayer:(nonnull GKPlayer *)player didConnect:(BOOL)connected API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0));
@property (copy, nonatomic, nullable) NSString *defaultInvitationMessage API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

@interface GKMatchmakerViewController(Obsoleted)
- (void)setHostedPlayer:(nonnull NSString *)playerID connected:(BOOL)connected API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
- (void)setHostedPlayerReady:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(4.1, 5.0), visionos(1.0, 1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol GKMatchmakerViewControllerDelegate <NSObject>
- (void)matchmakerViewControllerWasCancelled:(nonnull GKMatchmakerViewController *)viewController API_AVAILABLE(ios(4.1));
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController didFailWithError:(nonnull NSError *)error API_AVAILABLE(ios(4.1));
@optional
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController didFindMatch:(nonnull GKMatch *)match API_AVAILABLE(ios(4.1));
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController didFindHostedPlayers:(nonnull NSArray<GKPlayer *> *)players API_AVAILABLE(ios(8.0), macos(10.10));
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController hostedPlayerDidAccept:(nonnull GKPlayer *)player API_AVAILABLE(ios(8.0), macos(10.10));
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController getMatchPropertiesForRecipient:(nonnull GKPlayer *)recipient withCompletionHandler:(nonnull void (^)(GKMatchProperties * _Nonnull))completionHandler API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1));
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController didFindPlayers:(nonnull NSArray<NSString *> *)playerIDs API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController didReceiveAcceptFromHostedPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
