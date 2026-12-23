#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of errors of sessions in the cloud.
__attribute__((visibility("default"))) extern NSString *GKGameSessionErrorDomain API_DEPRECATED("No longer supported.", ios(10.0, 12.0), tvos(10.0, 12.0), macos(10.12, 10.14), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
enum __attribute__((enum_extensibility(open))) GKGameSessionErrorCode : NSInteger;
typedef enum GKGameSessionErrorCode GKGameSessionErrorCode;

/// What is wrong with a session.
enum API_DEPRECATED("No longer supported.", ios(10.0, 12.0), tvos(10.0, 12.0), macos(10.12, 10.14), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos) GKGameSessionErrorCode : NSInteger {
    /// It isn't known.
    GKGameSessionErrorUnknown = 1,
    /// The player isn't signed in.
    GKGameSessionErrorNotAuthenticated = 2,
    /// Someone else has saved in the meantime.
    GKGameSessionErrorSessionConflict = 3,
    /// Nobody else can join.
    GKGameSessionErrorSessionNotShared = 4,
    /// The player doesn't want to connect.
    GKGameSessionErrorConnectionCancelledByUser = 5,
    /// There is no connection.
    GKGameSessionErrorConnectionFailed = 6,
    /// Too many are there already.
    GKGameSessionErrorSessionHasMaxConnectedPlayers = 7,
    /// The player isn't there, so they can't send.
    GKGameSessionErrorSendDataNotConnected = 8,
    /// Nobody is there to send to.
    GKGameSessionErrorSendDataNoRecipients = 9,
    /// The others can't be reached.
    GKGameSessionErrorSendDataNotReachable = 10,
    /// The program sends too often.
    GKGameSessionErrorSendRateLimitReached = 11,
    /// The container can't be used.
    GKGameSessionErrorBadContainer = 12,
    /// There is no more room.
    GKGameSessionErrorCloudQuotaExceeded = 13,
    /// The network failed.
    GKGameSessionErrorNetworkFailure = 14,
    /// The player has turned iCloud Drive off.
    GKGameSessionErrorCloudDriveDisabled = 15,
    /// There is no such session.
    GKGameSessionErrorInvalidSession = 16
};

#ifdef __cplusplus
}
#endif
