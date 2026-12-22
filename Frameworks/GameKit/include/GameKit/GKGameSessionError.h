#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *GKGameSessionErrorDomain API_DEPRECATED("No longer supported.", ios(10.0, 12.0), tvos(10.0, 12.0), macos(10.12, 10.14), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
enum __attribute__((enum_extensibility(open))) GKGameSessionErrorCode : NSInteger;
typedef enum GKGameSessionErrorCode GKGameSessionErrorCode;

enum API_DEPRECATED("No longer supported.", ios(10.0, 12.0), tvos(10.0, 12.0), macos(10.12, 10.14), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos) GKGameSessionErrorCode : NSInteger {
    GKGameSessionErrorUnknown = 1,
    GKGameSessionErrorNotAuthenticated = 2,
    GKGameSessionErrorSessionConflict = 3,
    GKGameSessionErrorSessionNotShared = 4,
    GKGameSessionErrorConnectionCancelledByUser = 5,
    GKGameSessionErrorConnectionFailed = 6,
    GKGameSessionErrorSessionHasMaxConnectedPlayers = 7,
    GKGameSessionErrorSendDataNotConnected = 8,
    GKGameSessionErrorSendDataNoRecipients = 9,
    GKGameSessionErrorSendDataNotReachable = 10,
    GKGameSessionErrorSendRateLimitReached = 11,
    GKGameSessionErrorBadContainer = 12,
    GKGameSessionErrorCloudQuotaExceeded = 13,
    GKGameSessionErrorNetworkFailure = 14,
    GKGameSessionErrorCloudDriveDisabled = 15,
    GKGameSessionErrorInvalidSession = 16
};

#ifdef __cplusplus
}
#endif
