#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <GameKit/GKGameCenterViewController.h>

#if TARGET_OS_OSX
@class NSWindow;
#else
@class UIWindow;
#endif
@class GKGameActivity;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKAccessPointLocation : NSInteger;
typedef enum GKAccessPointLocation GKAccessPointLocation;

/// Where the access point is.
enum __attribute__((swift_name("GKAccessPoint.Location"))) API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) GKAccessPointLocation : NSInteger {
    /// At the top, where lines start.
    GKAccessPointLocationTopLeading,
    /// At the top, where lines end.
    GKAccessPointLocationTopTrailing,
    /// At the bottom, where lines start.
    GKAccessPointLocationBottomLeading,
    /// At the bottom, where lines end.
    GKAccessPointLocationBottomTrailing
};

/// A small view in the corner that opens Game Center.
API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GKAccessPoint : NSObject
/// The program's access point.
@property (readonly, nonatomic, class) GKAccessPoint * _Nonnull shared;
/// Whether to show it.
@property (getter=isActive, assign, nonatomic) BOOL active;
/// Whether it has the focus, on a television.
@property (getter=isFocused, assign, nonatomic) BOOL focused API_AVAILABLE(tvos(14.0)) API_UNAVAILABLE(ios, macos);
/// Whether it can be seen.
@property (readonly, getter=isVisible, nonatomic) BOOL visible;
/// Whether Game Center is open.
@property (readonly, nonatomic) BOOL isPresentingGameCenter;
/// Whether it shows what the player has reached.
@property (assign, nonatomic) BOOL showHighlights API_DEPRECATED("No longer supported.", ios(14.0, 26.0), macos(11.0, 26.0), tvos(14.0, 26.0), visionos(1.0, 26.0));
/// Where it is.
@property (assign, nonatomic) GKAccessPointLocation location;
#if TARGET_OS_OSX
/// Where it is on the screen.
@property (readonly, nonatomic) NSRect frameInScreenCoordinates;
/// The window it belongs to.
@property (nonatomic, weak, nullable) NSWindow *parentWindow;
#else
/// The window it belongs to.
@property (nonatomic, weak, nullable) UIWindow *parentWindow;
#endif
/// Opens Game Center, and calls a handler.
- (void)triggerAccessPointWithHandler:(nonnull void (^)(void))handler __attribute__((swift_name("trigger(handler:)")));
/// Opens a part of Game Center.
- (void)triggerAccessPointWithState:(GKGameCenterViewControllerState)state handler:(nonnull void (^)(void))handler __attribute__((swift_name("trigger(state:handler:)")));
/// Opens an achievement.
- (void)triggerAccessPointWithAchievementID:(nonnull NSString *)achievementID handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(achievementID:handler:)"))) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Opens a set of leaderboards.
- (void)triggerAccessPointWithLeaderboardSetID:(nonnull NSString *)leaderboardSetID handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(leaderboardSetID:handler:)"))) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Opens a leaderboard.
- (void)triggerAccessPointWithLeaderboardID:(nonnull NSString *)leaderboardID playerScope:(GKLeaderboardPlayerScope)playerScope timeScope:(GKLeaderboardTimeScope)timeScope handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(leaderboardID:playerScope:timeScope:handler:)"))) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Opens a player's profile.
- (void)triggerAccessPointWithPlayer:(nonnull GKPlayer *)player handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(player:handler:)"))) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Opens what can be played with friends.
- (void)triggerAccessPointForPlayTogetherWithHandler:(void (^ _Nullable)(void))handler __attribute__((swift_name("triggerForPlayTogether(handler:)"))) __attribute__((swift_async(not_swift_private, 1))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// Opens the challenges.
- (void)triggerAccessPointForChallengesWithHandler:(void (^ _Nullable)(void))handler __attribute__((swift_name("triggerForChallenges(handler:)"))) __attribute__((swift_async(not_swift_private, 1))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// Opens a challenge to start.
- (void)triggerAccessPointWithChallengeDefinitionID:(nonnull NSString *)challengeDefinitionID handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(challengeDefinitionID:handler:)"))) __attribute__((swift_async(not_swift_private, 2))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// Opens an activity to start.
- (void)triggerAccessPointWithGameActivityDefinitionID:(nonnull NSString *)gameActivityDefinitionID handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(gameActivityDefinitionID:handler:)"))) __attribute__((swift_async(not_swift_private, 2))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// Opens an activity that has started.
- (void)triggerAccessPointWithGameActivity:(nonnull GKGameActivity *)gameActivity handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(gameActivity:handler:)"))) __attribute__((swift_async(not_swift_private, 2))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// Opens where to make friends.
- (void)triggerAccessPointForFriendingWithHandler:(void (^ _Nullable)(void))handler __attribute__((swift_name("triggerForFriending(handler:)"))) __attribute__((swift_async(not_swift_private, 1))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
/// Opens Apple Arcade.
- (void)triggerAccessPointForArcadeWithHandler:(void (^ _Nullable)(void))handler __attribute__((swift_name("triggerForArcade(handler:)"))) __attribute__((swift_async(not_swift_private, 1))) API_AVAILABLE(ios(26.2), macos(26.2)) API_UNAVAILABLE(tvos, visionos, watchos);
@end

#ifdef __cplusplus
}
#endif
