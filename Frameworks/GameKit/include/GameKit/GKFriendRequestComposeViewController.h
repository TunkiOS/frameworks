#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#else
#import <UIKit/UIKit.h>
#endif

@protocol GKFriendRequestComposeViewControllerDelegate;
@class GKPlayer;

#import <GameKit/GKDialogController.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(4.2, 10.0), macos(10.8, 10.12), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos)
#if TARGET_OS_OSX
/// Lets the player ask others to be friends, the older way.
@interface GKFriendRequestComposeViewController : NSViewController <GKViewController>
#else
/// Lets the player ask others to be friends, the older way.
@interface GKFriendRequestComposeViewController : UINavigationController
#endif
@end

/// Who to ask.
API_DEPRECATED("No longer supported.", ios(4.2, 10.0), macos(10.8, 10.12), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos)
@interface GKFriendRequestComposeViewController()
/// How many can be asked at once.
+ (NSUInteger)maxNumberOfRecipients;
/// Sets what to say.
- (void)setMessage:(nullable NSString *)message;
/// Adds players.
- (void)addRecipientPlayers:(nonnull NSArray<GKPlayer *> *)players API_AVAILABLE(ios(8.0), macos(10.10), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Adds players by their identifiers.
- (void)addRecipientsWithPlayerIDs:(nonnull NSArray<NSString *> *)playerIDs API_DEPRECATED("No longer supported.", ios(4.2, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
/// Adds people by their email addresses.
- (void)addRecipientsWithEmailAddresses:(nonnull NSArray<NSString *> *)emailAddresses;
/// Is told when the player is done.
@property (nonatomic, weak, nullable) id<GKFriendRequestComposeViewControllerDelegate> composeViewDelegate API_DEPRECATED("No longer supported.", ios(4.2, 10.0), macos(10.8, 10.12), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// Follows that view.
API_DEPRECATED("No longer supported.", ios(4.2, 10.0), macos(10.8, 10.12), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos)
@protocol GKFriendRequestComposeViewControllerDelegate
/// The player is done.
- (void)friendRequestComposeViewControllerDidFinish:(nonnull GKFriendRequestComposeViewController *)viewController API_DEPRECATED("No longer supported.", ios(4.2, 10.0), macos(10.8, 10.12), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
