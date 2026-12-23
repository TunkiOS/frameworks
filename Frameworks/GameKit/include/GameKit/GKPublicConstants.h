#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKSendDataMode : int;
typedef enum GKSendDataMode GKSendDataMode;

/// How sure it is that data arrives nearby.
enum API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), tvos(9.0, 18.4), visionos(1.0, 1.0), watchos(3.0, 3.0)) GKSendDataMode : int {
    /// It arrives, and in order.
    GKSendDataReliable,
    /// It can be lost, but is fast.
    GKSendDataUnreliable
};
enum __attribute__((enum_extensibility(open))) GKSessionMode : int;
typedef enum GKSessionMode GKSessionMode;

/// What part a device has in a session nearby.
enum API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), tvos(9.0, 18.4), visionos(1.0, 1.0), watchos(3.0, 3.0)) GKSessionMode : int {
    /// Others find it.
    GKSessionModeServer,
    /// It finds others.
    GKSessionModeClient,
    /// Both.
    GKSessionModePeer
};
enum __attribute__((enum_extensibility(open))) GKPeerConnectionState : int;
typedef enum GKPeerConnectionState GKPeerConnectionState;

/// Whether a device nearby is there.
enum API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), tvos(9.0, 18.4), visionos(1.0, 1.0), watchos(3.0, 3.0)) GKPeerConnectionState : int {
    /// It can be connected to.
    GKPeerStateAvailable,
    /// It can't be connected to.
    GKPeerStateUnavailable,
    /// It is connected.
    GKPeerStateConnected,
    /// It is no longer connected.
    GKPeerStateDisconnected,
    /// It is being connected to.
    GKPeerStateConnecting,
    /// It is connected by way of another.
    GKPeerStateConnectedRelay
};
/// The domain of errors of the older voice chat.
__attribute__((visibility("default"))) __attribute__((weak_import)) extern NSString *const GKVoiceChatServiceErrorDomain API_DEPRECATED("No longer supported.", ios(3.0, 18.4), macos(10.10, 15.4), tvos(9.0, 18.4), visionos(1.0, 2.4), watchos(3.0, 11.4));
enum __attribute__((enum_extensibility(open))) GKVoiceChatServiceError : int;
typedef enum GKVoiceChatServiceError GKVoiceChatServiceError;

/// What is wrong with the older voice chat.
enum API_DEPRECATED("No longer supported.", ios(3.0, 7.0), tvos(9.0, 18.4), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(macos) GKVoiceChatServiceError : int {
    /// Something in the framework itself.
    GKVoiceChatServiceInternalError = 32000,
    /// Nothing comes from the other side.
    GKVoiceChatServiceNoRemotePacketsError = 32001,
    /// There is no connection.
    GKVoiceChatServiceUnableToConnectError = 32002,
    /// The other side has ended it.
    GKVoiceChatServiceRemoteParticipantHangupError = 32003,
    /// There is no such call.
    GKVoiceChatServiceInvalidCallIDError = 32004,
    /// There is no sound.
    GKVoiceChatServiceAudioUnavailableError = 32005,
    /// There is no client.
    GKVoiceChatServiceUninitializedClientError = 32006,
    /// The client lacks a method.
    GKVoiceChatServiceClientMissingRequiredMethodsError = 32007,
    /// The other side is in another call.
    GKVoiceChatServiceRemoteParticipantBusyError = 32008,
    /// The other side has changed their mind.
    GKVoiceChatServiceRemoteParticipantCancelledError = 32009,
    /// The other side's answer can't be read.
    GKVoiceChatServiceRemoteParticipantResponseInvalidError = 32010,
    /// The other side has said no.
    GKVoiceChatServiceRemoteParticipantDeclinedInviteError = 32011,
    /// This can't be done now.
    GKVoiceChatServiceMethodCurrentlyInvalidError = 32012,
    /// The network isn't set up for it.
    GKVoiceChatServiceNetworkConfigurationError = 32013,
    /// The other side has another version.
    GKVoiceChatServiceUnsupportedRemoteVersionError = 32014,
    /// There is no memory left.
    GKVoiceChatServiceOutOfMemoryError = 32015,
    /// An argument makes no sense.
    GKVoiceChatServiceInvalidParameterError = 32016
};

#ifdef __cplusplus
}
#endif
