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

enum __attribute__((swift_name("GKAccessPoint.Location"))) API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) GKAccessPointLocation : NSInteger {
    GKAccessPointLocationTopLeading,
    GKAccessPointLocationTopTrailing,
    GKAccessPointLocationBottomLeading,
    GKAccessPointLocationBottomTrailing
};

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GKAccessPoint : NSObject
@property (readonly, nonatomic, class) GKAccessPoint * _Nonnull shared;
@property (getter=isActive, assign, nonatomic) BOOL active;
@property (getter=isFocused, assign, nonatomic) BOOL focused API_AVAILABLE(tvos(14.0)) API_UNAVAILABLE(ios, macos);
@property (readonly, getter=isVisible, nonatomic) BOOL visible;
@property (readonly, nonatomic) BOOL isPresentingGameCenter;
@property (assign, nonatomic) BOOL showHighlights API_DEPRECATED("No longer supported.", ios(14.0, 26.0), macos(11.0, 26.0), tvos(14.0, 26.0), visionos(1.0, 26.0));
@property (assign, nonatomic) GKAccessPointLocation location;
#if TARGET_OS_OSX
@property (readonly, nonatomic) NSRect frameInScreenCoordinates;
@property (nonatomic, weak, nullable) NSWindow *parentWindow;
#else
@property (nonatomic, weak, nullable) UIWindow *parentWindow;
#endif
- (void)triggerAccessPointWithHandler:(nonnull void (^)(void))handler __attribute__((swift_name("trigger(handler:)")));
- (void)triggerAccessPointWithState:(GKGameCenterViewControllerState)state handler:(nonnull void (^)(void))handler __attribute__((swift_name("trigger(state:handler:)")));
- (void)triggerAccessPointWithAchievementID:(nonnull NSString *)achievementID handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(achievementID:handler:)"))) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (void)triggerAccessPointWithLeaderboardSetID:(nonnull NSString *)leaderboardSetID handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(leaderboardSetID:handler:)"))) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (void)triggerAccessPointWithLeaderboardID:(nonnull NSString *)leaderboardID playerScope:(GKLeaderboardPlayerScope)playerScope timeScope:(GKLeaderboardTimeScope)timeScope handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(leaderboardID:playerScope:timeScope:handler:)"))) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (void)triggerAccessPointWithPlayer:(nonnull GKPlayer *)player handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(player:handler:)"))) API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
- (void)triggerAccessPointForPlayTogetherWithHandler:(void (^ _Nullable)(void))handler __attribute__((swift_name("triggerForPlayTogether(handler:)"))) __attribute__((swift_async(not_swift_private, 1))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
- (void)triggerAccessPointForChallengesWithHandler:(void (^ _Nullable)(void))handler __attribute__((swift_name("triggerForChallenges(handler:)"))) __attribute__((swift_async(not_swift_private, 1))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
- (void)triggerAccessPointWithChallengeDefinitionID:(nonnull NSString *)challengeDefinitionID handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(challengeDefinitionID:handler:)"))) __attribute__((swift_async(not_swift_private, 2))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
- (void)triggerAccessPointWithGameActivityDefinitionID:(nonnull NSString *)gameActivityDefinitionID handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(gameActivityDefinitionID:handler:)"))) __attribute__((swift_async(not_swift_private, 2))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
- (void)triggerAccessPointWithGameActivity:(nonnull GKGameActivity *)gameActivity handler:(void (^ _Nullable)(void))handler __attribute__((swift_name("trigger(gameActivity:handler:)"))) __attribute__((swift_async(not_swift_private, 2))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
- (void)triggerAccessPointForFriendingWithHandler:(void (^ _Nullable)(void))handler __attribute__((swift_name("triggerForFriending(handler:)"))) __attribute__((swift_async(not_swift_private, 1))) API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, visionos, watchos);
- (void)triggerAccessPointForArcadeWithHandler:(void (^ _Nullable)(void))handler __attribute__((swift_name("triggerForArcade(handler:)"))) __attribute__((swift_async(not_swift_private, 1))) API_AVAILABLE(ios(26.2), macos(26.2)) API_UNAVAILABLE(tvos, visionos, watchos);
@end

#ifdef __cplusplus
}
#endif
