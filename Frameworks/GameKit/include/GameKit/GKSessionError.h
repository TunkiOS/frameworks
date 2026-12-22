#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of errors of sessions nearby.
__attribute__((visibility("default"))) __attribute__((weak_import)) extern NSString *const _Nonnull GKSessionErrorDomain API_DEPRECATED("No longer supported.", ios(3.0, 18.4), macos(10.10, 15.4), tvos(9.0, 18.4), visionos(1.0, 2.4), watchos(3.0, 11.4));
enum __attribute__((enum_extensibility(open))) GKSessionError : int;
typedef enum GKSessionError GKSessionError;

/// What is wrong with a session nearby.
enum API_DEPRECATED("No longer supported.", ios(3.0, 7.0), tvos(9.0, 18.4), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(macos) GKSessionError : int {
    /// An argument makes no sense.
    GKSessionInvalidParameterError = 30500,
    /// There is no such device.
    GKSessionPeerNotFoundError = 30501,
    /// The other device has said no.
    GKSessionDeclinedError = 30502,
    /// It took too long.
    GKSessionTimedOutError = 30503,
    /// It was cancelled.
    GKSessionCancelledError = 30504,
    /// There is no connection.
    GKSessionConnectionFailedError = 30505,
    /// The connection was closed.
    GKSessionConnectionClosedError = 30506,
    /// That is too much data at once.
    GKSessionDataTooBigError = 30507,
    /// The device isn't connected.
    GKSessionNotConnectedError = 30508,
    /// The session can't be started.
    GKSessionCannotEnableError = 30509,
    /// That is already being done.
    GKSessionInProgressError = 30510,
    /// The devices can't reach each other.
    GKSessionConnectivityError = 30201,
    /// The data can't be sent.
    GKSessionTransportError = 30202,
    /// Something in the framework itself.
    GKSessionInternalError = 30203,
    /// It isn't known.
    GKSessionUnknownError = 30204,
    /// Something in the system.
    GKSessionSystemError = 30205
};

#ifdef __cplusplus
}
#endif
