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

/// Who the player can choose.
enum API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) GKMatchmakingMode : NSInteger {
    /// Everyone.
    GKMatchmakingModeDefault = 0,
    /// Only players nearby.
    GKMatchmakingModeNearbyOnly = 1,
    /// Only strangers.
    GKMatchmakingModeAutomatchOnly = 2,
    /// Only those who are invited.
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
/// Lets the player choose who to play with.
@interface GKMatchmakerViewController : NSViewController <GKViewController>
#else
/// Lets the player choose who to play with.
@interface GKMatchmakerViewController : UINavigationController
#endif
/// Follows it.
@property (nonatomic, weak, nullable) id<GKMatchmakerViewControllerDelegate> matchmakerDelegate;
/// Who to find.
@property (readonly, nonatomic, strong) GKMatchRequest * _Nonnull matchRequest;
/// Whether the game has its own server.
@property (getter=isHosted, assign, nonatomic) BOOL hosted;
/// Who the player can choose.
@property (assign, nonatomic) GKMatchmakingMode matchmakingMode API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Whether they can start before all are there.
@property (assign, nonatomic) BOOL canStartWithMinimumPlayers API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
/// Makes one for a request, or returns nil if that makes no sense.
- (nullable id)initWithMatchRequest:(nonnull GKMatchRequest *)request;
/// Makes one for an invitation.
- (nullable id)initWithInvite:(nonnull GKInvite *)invite;
/// Finds more players for a match.
- (void)addPlayersToMatch:(nonnull GKMatch *)match API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0));
/// Says whether a player has reached the game's own server.
- (void)setHostedPlayer:(nonnull GKPlayer *)player didConnect:(BOOL)connected API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0));
/// What to say to those who are invited.
@property (copy, nonatomic, nullable) NSString *defaultInvitationMessage API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// Ways that are gone.
@interface GKMatchmakerViewController(Obsoleted)
/// Says whether a player has reached the game's own server, by their identifier.
- (void)setHostedPlayer:(nonnull NSString *)playerID connected:(BOOL)connected API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
/// Says that a player has reached the game's own server, by their identifier.
- (void)setHostedPlayerReady:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(4.1, 5.0), visionos(1.0, 1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

/// Follows that view.
API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol GKMatchmakerViewControllerDelegate <NSObject>
/// The player has changed their mind.
- (void)matchmakerViewControllerWasCancelled:(nonnull GKMatchmakerViewController *)viewController API_AVAILABLE(ios(4.1));
/// No players could be found.
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController didFailWithError:(nonnull NSError *)error API_AVAILABLE(ios(4.1));
@optional
/// There is a match.
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController didFindMatch:(nonnull GKMatch *)match API_AVAILABLE(ios(4.1));
/// There are players for the game's own server.
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController didFindHostedPlayers:(nonnull NSArray<GKPlayer *> *)players API_AVAILABLE(ios(8.0), macos(10.10));
/// Someone wants to play on the game's own server.
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController hostedPlayerDidAccept:(nonnull GKPlayer *)player API_AVAILABLE(ios(8.0), macos(10.10));
/// What a queue's rules are to know of someone who is invited.
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController getMatchPropertiesForRecipient:(nonnull GKPlayer *)recipient withCompletionHandler:(nonnull void (^)(GKMatchProperties * _Nonnull))completionHandler API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1));
/// There are players for the game's own server, by their identifiers.
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController didFindPlayers:(nonnull NSArray<NSString *> *)playerIDs API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
/// Someone wants to play on the game's own server, by their identifier.
- (void)matchmakerViewController:(nonnull GKMatchmakerViewController *)viewController didReceiveAcceptFromHostedPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
