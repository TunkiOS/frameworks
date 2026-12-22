#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKSendDataMode : int;
typedef enum GKSendDataMode GKSendDataMode;

enum API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), tvos(9.0, 18.4), visionos(1.0, 1.0), watchos(3.0, 3.0)) GKSendDataMode : int {
    GKSendDataReliable,
    GKSendDataUnreliable
};
enum __attribute__((enum_extensibility(open))) GKSessionMode : int;
typedef enum GKSessionMode GKSessionMode;

enum API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), tvos(9.0, 18.4), visionos(1.0, 1.0), watchos(3.0, 3.0)) GKSessionMode : int {
    GKSessionModeServer,
    GKSessionModeClient,
    GKSessionModePeer
};
enum __attribute__((enum_extensibility(open))) GKPeerConnectionState : int;
typedef enum GKPeerConnectionState GKPeerConnectionState;

enum API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10), tvos(9.0, 18.4), visionos(1.0, 1.0), watchos(3.0, 3.0)) GKPeerConnectionState : int {
    GKPeerStateAvailable,
    GKPeerStateUnavailable,
    GKPeerStateConnected,
    GKPeerStateDisconnected,
    GKPeerStateConnecting,
    GKPeerStateConnectedRelay
};
__attribute__((visibility("default"))) __attribute__((weak_import)) extern NSString *const GKVoiceChatServiceErrorDomain API_DEPRECATED("No longer supported.", ios(3.0, 18.4), macos(10.10, 15.4), tvos(9.0, 18.4), visionos(1.0, 2.4), watchos(3.0, 11.4));
enum __attribute__((enum_extensibility(open))) GKVoiceChatServiceError : int;
typedef enum GKVoiceChatServiceError GKVoiceChatServiceError;

enum API_DEPRECATED("No longer supported.", ios(3.0, 7.0), tvos(9.0, 18.4), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(macos) GKVoiceChatServiceError : int {
    GKVoiceChatServiceInternalError = 32000,
    GKVoiceChatServiceNoRemotePacketsError = 32001,
    GKVoiceChatServiceUnableToConnectError = 32002,
    GKVoiceChatServiceRemoteParticipantHangupError = 32003,
    GKVoiceChatServiceInvalidCallIDError = 32004,
    GKVoiceChatServiceAudioUnavailableError = 32005,
    GKVoiceChatServiceUninitializedClientError = 32006,
    GKVoiceChatServiceClientMissingRequiredMethodsError = 32007,
    GKVoiceChatServiceRemoteParticipantBusyError = 32008,
    GKVoiceChatServiceRemoteParticipantCancelledError = 32009,
    GKVoiceChatServiceRemoteParticipantResponseInvalidError = 32010,
    GKVoiceChatServiceRemoteParticipantDeclinedInviteError = 32011,
    GKVoiceChatServiceMethodCurrentlyInvalidError = 32012,
    GKVoiceChatServiceNetworkConfigurationError = 32013,
    GKVoiceChatServiceUnsupportedRemoteVersionError = 32014,
    GKVoiceChatServiceOutOfMemoryError = 32015,
    GKVoiceChatServiceInvalidParameterError = 32016
};

#ifdef __cplusplus
}
#endif
