#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <AppKit/AppKit.h>

@protocol GKFriendRequestComposeViewControllerDelegate;
@class GKPlayer;

#import <GameKit/GKDialogController.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(4.2, 10.0), macos(10.8, 10.12), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos)
@interface GKFriendRequestComposeViewController : NSViewController <GKViewController>
@end

API_DEPRECATED("No longer supported.", ios(4.2, 10.0), macos(10.8, 10.12), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos)
@interface GKFriendRequestComposeViewController()
+ (NSUInteger)maxNumberOfRecipients;
- (void)setMessage:(nullable NSString *)message;
- (void)addRecipientPlayers:(nonnull NSArray<GKPlayer *> *)players API_AVAILABLE(ios(8.0), macos(10.10), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
- (void)addRecipientsWithPlayerIDs:(nonnull NSArray<NSString *> *)playerIDs API_DEPRECATED("No longer supported.", ios(4.2, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos);
- (void)addRecipientsWithEmailAddresses:(nonnull NSArray<NSString *> *)emailAddresses;
@property (nonatomic, weak, nullable) id<GKFriendRequestComposeViewControllerDelegate> composeViewDelegate API_DEPRECATED("No longer supported.", ios(4.2, 10.0), macos(10.8, 10.12), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

API_DEPRECATED("No longer supported.", ios(4.2, 10.0), macos(10.8, 10.12), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos)
@protocol GKFriendRequestComposeViewControllerDelegate
- (void)friendRequestComposeViewControllerDidFinish:(nonnull GKFriendRequestComposeViewController *)viewController API_DEPRECATED("No longer supported.", ios(4.2, 10.0), macos(10.8, 10.12), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
