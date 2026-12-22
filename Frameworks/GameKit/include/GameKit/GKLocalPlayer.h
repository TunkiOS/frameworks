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

/// The player on this device.
API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0))
@interface GKLocalPlayer : GKPlayer
/// The player.
@property (readonly, class, nonnull) GKLocalPlayer *local API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The player, under an older name.
@property (readonly, class, nonnull) GKLocalPlayer *localPlayer;
/// Whether they are signed in.
@property (readonly, getter=isAuthenticated, atomic) BOOL authenticated;
/// Whether they are too young for some things.
@property (readonly, getter=isUnderage, atomic) BOOL underage;
/// Whether they may not play with others.
@property (readonly, getter=isMultiplayerGamingRestricted, nonatomic) BOOL multiplayerGamingRestricted API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether they may not talk or write to others.
@property (readonly, getter=isPersonalizedCommunicationRestricted, nonatomic) BOOL personalizedCommunicationRestricted API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Fetches who they have played with.
- (void)loadRecentPlayersWithCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(10.0), macos(10.11), tvos(10.0), visionos(1.0), watchos(3.0));
/// Fetches which friends they can challenge.
- (void)loadChallengableFriendsWithCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler;
/// Fetches what a server needs to know that it is them.
- (void)fetchItemsForIdentityVerificationSignature:(void (^ _Nullable)(NSURL * _Nullable __strong, NSData * _Nullable __strong, NSData * _Nullable __strong, uint64_t, NSError * _Nullable))completionHandler API_AVAILABLE(ios(13.5), macos(10.15.5), tvos(13.4.8), visionos(1.0), watchos(6.5));
@end

/// Is told of everything that happens to the player.
API_AVAILABLE(ios(7.0), macos(10.10), visionos(1.0))
@protocol GKLocalPlayerListener <GKChallengeListener, GKGameActivityListener, GKInviteEventListener, GKTurnBasedEventListener, GKSavedGameListener>
@end

/// Who is told.
@interface GKLocalPlayer(GKLocalPlayerEvents)
/// Adds someone to be told.
- (void)registerListener:(nonnull id<GKLocalPlayerListener>)listener API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// Removes someone who is told.
- (void)unregisterListener:(nonnull id<GKLocalPlayerListener>)listener API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
/// Removes everyone who is told.
- (void)unregisterAllListeners API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0));
@end

/// The player has signed in or out.
__attribute__((visibility("default"))) extern NSNotificationName _Nonnull GKPlayerAuthenticationDidChangeNotificationName API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));

/// Older ways.
@interface GKLocalPlayer(Deprecated)
/// Says which leaderboard to show first, by its oldest name.
- (void)setDefaultLeaderboardCategoryID:(nullable NSString *)categoryID completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
/// Finds which leaderboard is shown first, by its oldest name.
- (void)loadDefaultLeaderboardCategoryIDWithCompletionHandler:(void (^ _Nullable)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(6.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
/// Signs the player in.
- (void)authenticateWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 6.0), macos(10.8, 10.8)) API_UNAVAILABLE(tvos);
/// Fetches their friends.
- (void)loadFriendPlayersWithCompletionHandler:(void (^ _Nullable)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(8.0, 10.0), macos(10.10, 10.11), tvos(9.0, 10.0), visionos(1.0, 1.0), watchos(3.0, 3.0));
/// Fetches what a server needs to know that it is them.
- (void)generateIdentityVerificationSignatureWithCompletionHandler:(void (^ _Nullable)(NSURL * _Nullable __strong, NSData * _Nullable __strong, NSData * _Nullable __strong, uint64_t, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(7.0, 13.5), macos(10.10, 10.15.5), tvos(9.0, 13.4.8), visionos(1.0, 1.0), watchos(3.0, 6.5));
/// Finds which leaderboard is shown first.
- (void)loadDefaultLeaderboardIdentifierWithCompletionHandler:(void (^ _Nullable)(NSString * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(7.0, 26.2), macos(10.10, 26.2), tvos(9.0, 26.2), visionos(1.0, 26.2), watchos(3.0, 26.2));
/// Says which leaderboard to show first.
- (void)setDefaultLeaderboardIdentifier:(nonnull NSString *)leaderboardIdentifier completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(7.0, 26.2), macos(10.10, 26.2), tvos(9.0, 26.2), visionos(1.0, 26.2), watchos(3.0, 26.2));
@end

/// Ways that are gone.
@interface GKLocalPlayer(Obsoleted)
/// Fetches their friends by their identifiers.
- (void)loadFriendsWithCompletionHandler:(void (^ _Nullable)(NSArray<NSString *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(tvos) __attribute__((swift_name("loadFriendsObsoleted(completionHandler:)")));
/// Their friends by their identifiers, once they were fetched.
@property (readonly, retain, nonatomic, nullable) NSArray<NSString *> *friends API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos);
@end

enum __attribute__((enum_extensibility(open))) GKFriendsAuthorizationStatus : NSInteger;
typedef enum GKFriendsAuthorizationStatus GKFriendsAuthorizationStatus;

/// Whether the program may know the player's friends.
enum API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0), watchos(7.3)) GKFriendsAuthorizationStatus : NSInteger {
    /// They haven't been asked.
    GKFriendsAuthorizationStatusNotDetermined = 0,
    /// They can't allow it.
    GKFriendsAuthorizationStatusRestricted,
    /// They said no.
    GKFriendsAuthorizationStatusDenied,
    /// They said yes.
    GKFriendsAuthorizationStatusAuthorized
};

/// The player's friends.
@interface GKLocalPlayer(FriendsList)
/// Finds whether the program may know them.
- (void)loadFriendsAuthorizationStatus:(nonnull void (^)(GKFriendsAuthorizationStatus, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0), watchos(7.3));
/// Fetches those who play this game too, and asks the player if need be.
- (void)loadFriends:(nonnull void (^)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0), watchos(7.3));
/// Fetches some of them.
- (void)loadFriendsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers completionHandler:(nonnull void (^)(NSArray<GKPlayer *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0), watchos(7.3)) __attribute__((swift_name("loadFriends(identifiedBy:completionHandler:)")));
@end

/// Signing in and making friends.
@interface GKLocalPlayer(UI)
#if TARGET_OS_OSX
/// Setting it signs the player in. It is called with a view to show if they have to do something.
@property (copy, atomic, nullable) void (^authenticateHandler)(NSViewController * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(macos(10.9));
#else
/// Setting it signs the player in. It is called with a view to show if they have to do something.
@property (copy, atomic, nullable) void (^authenticateHandler)(UIViewController * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(macos(10.9));
#endif
/// Whether the view to make friends is open.
@property (readonly, nonatomic) BOOL isPresentingFriendRequestViewController API_AVAILABLE(ios(15.0), macos(12.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
#if TARGET_OS_OSX
/// Opens the view to make friends, over a window.
- (BOOL)presentFriendRequestCreatorFromWindow:(nullable NSWindow *)window error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, visionos, watchos);
#else
/// Opens the view to make friends, over a view controller.
- (BOOL)presentFriendRequestCreatorFromViewController:(nonnull UIViewController *)viewController error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, macCatalyst, watchos, tvos);
#endif
@end

#ifdef __cplusplus
}
#endif
