#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKPlayer.h>
#import <GameKit/GKDefines.h>
#import <GameKit/GKEventListener.h>
#import <GameKit/GKGameActivityListener.h>
#import <GameKit/GKTurnBasedMatch.h>
#import <GameKit/GKMatchmaker.h>
#import <GameKit/GKSavedGameListener.h>

#if TARGET_OS_OSX
@class NSViewController;
@class NSWindow;
#else
@class UIViewController;
@class UIWindow;
#endif

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKLocalPlayer : GKPlayer
@property (readonly, class, nonnull) GKLocalPlayer *local API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, class, nonnull) GKLocalPlayer *localPlayer;
@property (readonly, getter=isAuthenticated, atomic) BOOL authenticated;
@property (readonly, getter=isUnderage, atomic) BOOL underage;
@property (readonly, getter=isMultiplayerGamingRestricted, nonatomic) BOOL multiplayerGamingRestricted API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, getter=isPersonalizedCommunicationRestricted, nonatomic) BOOL personalizedCommunicationRestricted API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)loadRecentPlayersWithCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(10.0), macos(10.11), tvos(10.0), visionos(1.0), watchos(3.0));
- (void)loadChallengableFriendsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler;
- (void)fetchItemsForIdentityVerificationSignature:(void (^ _Nullable)(NSURL * _Nullable __strong, NSData * _Nullable __strong, NSData * _Nullable __strong, uint64_t, NSError * _Nullable))completionHandler API_AVAILABLE(ios(13.5), macos(10.15.5), tvos(13.4.8), visionos(1.0), watchos(6.5));
@end

API_AVAILABLE(ios(7.0), macos(10.10), visionos(1.0))
@protocol GKLocalPlayerListener <GKChallengeListener, GKGameActivityListener, GKInviteEventListener, GKTurnBasedEventListener, GKSavedGameListener>
@end

@interface GKLocalPlayer(GKLocalPlayerEvents)
- (void)registerListener:(nonnull id<GKLocalPlayerListener>)listener API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)unregisterListener:(nonnull id<GKLocalPlayerListener>)listener API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
- (void)unregisterAllListeners API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
@end

__attribute__((visibility("default"))) extern NSNotificationName _Nonnull GKPlayerAuthenticationDidChangeNotificationName API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));

@interface GKLocalPlayer(Deprecated)
- (void)setDefaultLeaderboardCategoryID:(nullable NSString *)categoryID completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
- (void)loadDefaultLeaderboardCategoryIDWithCompletionHandler:(void (^ _Nullable)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
- (void)authenticateWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 6.0), macos(10.8, 10.8)) API_UNAVAILABLE(tvos);
- (void)loadFriendPlayersWithCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(8.0, 10.0), macos(10.10, 10.11), tvos(9.0, 10.0), visionos(1.0, 1.0), watchos(3.0, 3.0));
- (void)generateIdentityVerificationSignatureWithCompletionHandler:(void (^ _Nullable)(NSURL * _Nullable __strong, NSData * _Nullable __strong, NSData * _Nullable __strong, uint64_t, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(7.0, 13.5), macos(10.10, 10.15.5), tvos(9.0, 13.4.8), visionos(1.0, 1.0), watchos(3.0, 6.5));
- (void)loadDefaultLeaderboardIdentifierWithCompletionHandler:(void (^ _Nullable)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(7.0, 26.2), macos(10.10, 26.2), tvos(9.0, 26.2), visionos(1.0, 26.2), watchos(3.0, 26.2));
- (void)setDefaultLeaderboardIdentifier:(nonnull NSString *)leaderboardIdentifier completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(7.0, 26.2), macos(10.10, 26.2), tvos(9.0, 26.2), visionos(1.0, 26.2), watchos(3.0, 26.2));
@end

@interface GKLocalPlayer(Obsoleted)
- (void)loadFriendsWithCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos) __attribute__((swift_name("loadFriendsObsoleted(completionHandler:)")));
@property (readonly, retain, nonatomic, nullable) NSArray<NSString *> *friends API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@end

enum __attribute__((enum_extensibility(open))) GKFriendsAuthorizationStatus : NSInteger;
typedef enum GKFriendsAuthorizationStatus GKFriendsAuthorizationStatus;

enum API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0), watchos(7.3)) GKFriendsAuthorizationStatus : NSInteger {
    GKFriendsAuthorizationStatusNotDetermined = 0,
    GKFriendsAuthorizationStatusRestricted,
    GKFriendsAuthorizationStatusDenied,
    GKFriendsAuthorizationStatusAuthorized
};

@interface GKLocalPlayer(FriendsList)
- (void)loadFriendsAuthorizationStatus:(nonnull void (^)(GKFriendsAuthorizationStatus, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0), watchos(7.3));
- (void)loadFriends:(nonnull void (^)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0), watchos(7.3));
- (void)loadFriendsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers completionHandler:(nonnull void (^)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0), watchos(7.3)) __attribute__((swift_name("loadFriends(identifiedBy:completionHandler:)")));
@end

@interface GKLocalPlayer(UI)
#if TARGET_OS_OSX
@property (copy, atomic, nullable) void (^authenticateHandler)(NSViewController * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(macos(10.9));
#else
@property (copy, atomic, nullable) void (^authenticateHandler)(UIViewController * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(macos(10.9));
#endif
@property (readonly, nonatomic) BOOL isPresentingFriendRequestViewController API_AVAILABLE(ios(15.0), macos(12.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
#if TARGET_OS_OSX
- (BOOL)presentFriendRequestCreatorFromWindow:(nullable NSWindow *)window error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, visionos, watchos);
#else
- (BOOL)presentFriendRequestCreatorFromViewController:(nonnull UIViewController *)viewController error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, macCatalyst, watchos, tvos);
#endif
@end

#ifdef __cplusplus
}
#endif
