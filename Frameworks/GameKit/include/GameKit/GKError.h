#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of this framework's errors.
__attribute__((visibility("default"))) __attribute__((weak_import)) extern NSString * _Nonnull GKErrorDomain API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0));
enum __attribute__((enum_extensibility(open))) GKErrorCode : NSInteger;
typedef enum GKErrorCode GKErrorCode;

/// What went wrong.
enum API_AVAILABLE(ios(4.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) GKErrorCode : NSInteger {
    /// It isn't known.
    GKErrorUnknown = 1,
    /// It was cancelled.
    GKErrorCancelled = 2,
    /// Game Center can't be reached.
    GKErrorCommunicationsFailure = 3,
    /// The player doesn't want it.
    GKErrorUserDenied = 4,
    /// The name or password is wrong.
    GKErrorInvalidCredentials = 5,
    /// The player isn't signed in.
    GKErrorNotAuthenticated = 6,
    /// The player is just signing in.
    GKErrorAuthenticationInProgress = 7,
    /// There is no such player.
    GKErrorInvalidPlayer = 8,
    /// The score has no value.
    GKErrorScoreNotSet = 9,
    /// The player's parents don't allow it.
    GKErrorParentalControlsBlocked = 10,
    /// The status is too long.
    GKErrorPlayerStatusExceedsMaximumLength API_AVAILABLE(ios(4.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0)) = 11,
    /// The status can't be used.
    GKErrorPlayerStatusInvalid API_AVAILABLE(ios(4.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0)) = 12,
    /// The request for a match makes no sense.
    GKErrorMatchRequestInvalid = 13,
    /// The player is too young.
    GKErrorUnderage API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) = 14,
    /// Game Center doesn't know the game.
    GKErrorGameUnrecognized API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) = 15,
    /// This device can't do it.
    GKErrorNotSupported API_AVAILABLE(ios(4.1), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) = 16,
    /// An argument makes no sense.
    GKErrorInvalidParameter API_AVAILABLE(ios(4.2), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) = 17,
    /// Someone has joined who wasn't expected.
    GKErrorUnexpectedConnection API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) = 18,
    /// The challenge isn't valid.
    GKErrorChallengeInvalid API_DEPRECATED("No longer supported.", ios(6.0, 26.0), macos(10.8, 26.0), tvos(9.0, 26.0), visionos(1.0, 26.0), watchos(3.0, 26.0)) = 19,
    /// The match has too much data.
    GKErrorTurnBasedMatchDataTooLarge API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) = 20,
    /// The player is in too many matches.
    GKErrorTurnBasedTooManySessions API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) = 21,
    /// This player can't do it.
    GKErrorTurnBasedInvalidParticipant API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) = 22,
    /// It isn't the player's turn.
    GKErrorTurnBasedInvalidTurn API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) = 23,
    /// The match isn't in a state for it.
    GKErrorTurnBasedInvalidState API_AVAILABLE(ios(6.0), macos(10.8), tvos(9.0), visionos(1.0), watchos(3.0)) = 24,
    /// The player takes no invitations.
    GKErrorInvitationsDisabled API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0)) = 25,
    /// There is no photo.
    GKErrorPlayerPhotoFailure API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0)) = 26,
    /// The cloud's files can't be used.
    GKErrorUbiquityContainerUnavailable API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0), watchos(3.0)) = 27,
    /// The match has no connection.
    GKErrorMatchNotConnected API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0), watchos(3.0)) = 28,
    /// The request for a session makes no sense.
    GKErrorGameSessionRequestInvalid API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0), watchos(3.0)) = 29,
    /// The player can only play with strangers.
    GKErrorRestrictedToAutomatch API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0), watchos(6.0)) = 30,
    /// This can't be used now.
    GKErrorAPINotAvailable API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0), watchos(6.0)) = 31,
    /// The program may not do it.
    GKErrorNotAuthorized API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0), watchos(7.0)) = 32,
    /// It took too long.
    GKErrorConnectionTimeout API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0), watchos(7.0)) = 33,
    /// This is no longer there.
    GKErrorAPIObsolete API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), visionos(1.0), watchos(7.0)) = 34,
    /// The cloud can't be used.
    GKErrorICloudUnavailable API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1), watchos(10.2)) = 35,
    /// The device is in Lockdown Mode.
    GKErrorLockdownMode API_AVAILABLE(ios(17.2), macos(14.2), tvos(17.2), visionos(1.1), watchos(10.2)) = 36,
    /// The game can't be found in the store.
    GKErrorAppUnlisted API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), visionos(1.1), watchos(10.4)) = 37,
    /// It can't be done while testing.
    GKErrorDebugMode API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), visionos(2.4), watchos(11.4)) = 38,
    /// The program doesn't say why it wants to know the player's friends.
    GKErrorFriendListDescriptionMissing API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0), watchos(7.4)) = 100,
    /// The player can't allow that their friends are known.
    GKErrorFriendListRestricted API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0), watchos(7.4)) = 101,
    /// The player doesn't want that their friends are known.
    GKErrorFriendListDenied API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0), watchos(7.4)) = 102,
    /// No friends can be made here.
    GKErrorFriendRequestNotAvailable API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0), watchos(8.0)) = 103
};

#ifdef __cplusplus
}
#endif
