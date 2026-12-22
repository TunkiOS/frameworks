#pragma once
#include <os/availability.h>
#import <Foundation/NSObjCRuntime.h>

#define AVBMACAddressSize 6

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVB17221ADPEntityCapabilities : uint32_t;
typedef enum AVB17221ADPEntityCapabilities AVB17221ADPEntityCapabilities;

enum API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos) AVB17221ADPEntityCapabilities : uint32_t {
    AVB17221ADPEntityCapabilitiesDFUMode API_DEPRECATED("No longer supported.", macos(10.8, 10.9)) = 1,
    AVB17221ADPEntityCapabilitiesEFUMode API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 1,
    AVB17221ADPEntityCapabilitiesAddressAccessSupported = 2,
    AVB17221ADPEntityCapabilitiesGatewayEntity = 4,
    AVB17221ADPEntityCapabilitiesAEMSupported = 8,
    AVB17221ADPEntityCapabilitiesLegacyAVC = 16,
    AVB17221ADPEntityCapabilitiesAssociationIDSupported = 32,
    AVB17221ADPEntityCapabilitiesAssociationIDValid = 64,
    AVB17221ADPEntityCapabilitiesVendorUniqueSupported = 128,
    AVB17221ADPEntityCapabilitiesClassASupported = 256,
    AVB17221ADPEntityCapabilitiesClassBSupported = 512,
    AVB17221ADPEntityCapabilitiesASSupported API_DEPRECATED("No longer supported.", macos(10.8, 10.9)) = 1024,
    AVB17221ADPEntityCapabilitiesGPTPSupported API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 1024,
    AVB17221ADPEntityCapabilitiesAEMAuthenticationSupported API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 2048,
    AVB17221ADPEntityCapabilitiesAEMAuthenticationRequired API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 4096,
    AVB17221ADPEntityCapabilitiesAEMPersistentAcquireSupported API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 8192,
    AVB17221ADPEntityCapabilitiesAEMIdenitifyControlIndexValid API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 16384,
    AVB17221ADPEntityCapabilitiesAEMInterfaceIndexValid API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 32768,
    AVB17221ADPEntityCapabilitiesGeneralControllerIgnore API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 65536,
    AVB17221ADPEntityCapabilitiesEntityNotReady API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) = 131072,
    AVB17221ADPEntityCapabilitiesACMPAcquireWithAEM API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 262144,
    AVB17221ADPEntityCapabilitiesACMPAuthenticateWithAEM API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 524288,
    AVB17221ADPEntityCapabilitiesSupportsUDPv4ATDECC API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 1048576,
    AVB17221ADPEntityCapabilitiesSupportsUDPv4Streaming API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 2097152,
    AVB17221ADPEntityCapabilitiesSupportsUDPv6ATDECC API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 4194304,
    AVB17221ADPEntityCapabilitiesSupportsUDPv6Streaming API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 8388608,
    AVB17221ADPEntityCapabilitiesMultiplePTPInstances API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 16777216,
    AVB17221ADPEntityCapabilitiesAEMConfigurationIndexValid API_AVAILABLE(macos(13)) API_UNAVAILABLE(ios, tvos) = 33554432
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVB17221ADPTalkerCapabilities : uint16_t;
typedef enum AVB17221ADPTalkerCapabilities AVB17221ADPTalkerCapabilities;

enum API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos) AVB17221ADPTalkerCapabilities : uint16_t {
    AVB17221ADPTalkerCapabilitiesImplemented = 1,
    AVB17221ADPTalkerCapabilitiesHasOtherSource = 512,
    AVB17221ADPTalkerCapabilitiesHasControlSource = 1024,
    AVB17221ADPTalkerCapabilitiesHasMediaClockSource = 2048,
    AVB17221ADPTalkerCapabilitiesHasSMPTESource = 4096,
    AVB17221ADPTalkerCapabilitiesHasMIDISource = 8192,
    AVB17221ADPTalkerCapabilitiesHasAudioSource = 16384,
    AVB17221ADPTalkerCapabilitiesHasVideoSource = 32768
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVB17221ADPListenerCapabilities : uint16_t;
typedef enum AVB17221ADPListenerCapabilities AVB17221ADPListenerCapabilities;

enum API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos) AVB17221ADPListenerCapabilities : uint16_t {
    AVB17221ADPListenerCapabilitiesImplemented = 1,
    AVB17221ADPListenerCapabilitiesHasOtherSink = 512,
    AVB17221ADPListenerCapabilitiesHasControlSink = 1024,
    AVB17221ADPListenerCapabilitiesHasMediaClockSink = 2048,
    AVB17221ADPListenerCapabilitiesHasSMPTESink = 4096,
    AVB17221ADPListenerCapabilitiesHasMIDISink = 8192,
    AVB17221ADPListenerCapabilitiesHasAudioSink = 16384,
    AVB17221ADPListenerCapabilitiesHasVideoSink = 32768
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVB17221ADPControllerCapabilities : uint32_t;
typedef enum AVB17221ADPControllerCapabilities AVB17221ADPControllerCapabilities;

enum API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos) AVB17221ADPControllerCapabilities : uint32_t {
    AVB17221ADPControllerCapabilitiesImplemented = 1
};
enum __attribute__((enum_extensibility(open))) AVB17221AECPMessageType : uint8_t;
typedef enum AVB17221AECPMessageType AVB17221AECPMessageType;

enum API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos) AVB17221AECPMessageType : uint8_t {
    AVB17221AECPMessageTypeAEMCommand = 0,
    AVB17221AECPMessageTypeAEMResponse = 1,
    AVB17221AECPMessageTypeAddressAccessCommand = 2,
    AVB17221AECPMessageTypeAddressAccessResponse = 3,
    AVB17221AECPMessageTypeLegacyAVCCommand = 4,
    AVB17221AECPMessageTypeLegacyAVCResponse = 5,
    AVB17221AECPMessageTypeVendorUniqueCommand = 6,
    AVB17221AECPMessageTypeVendorUniqueResponse = 7
};
enum __attribute__((enum_extensibility(open))) AVB17221AECPStatusCode : uint8_t;
typedef enum AVB17221AECPStatusCode AVB17221AECPStatusCode;

enum API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos) AVB17221AECPStatusCode : uint8_t {
    AVB17221AECPStatusSuccess = 0,
    AVB17221AECPStatusNotImplemented = 1,
    AVB17221AECPStatusNoSuchDescriptor = 2,
    AVB17221AECPStatusEntityLocked = 3,
    AVB17221AECPStatusEntityAcquired = 4,
    AVB17221AECPStatusNotAuthorized = 5,
    AVB17221AECPStatusInsufficientPrivileges = 6,
    AVB17221AECPStatusBadArguments = 7,
    AVB17221AECPStatusNoResources = 8,
    AVB17221AECPStatusInProgress = 9,
    AVB17221AECPStatusEntityMisbehaving = 10,
    AVB17221AECPStatusNotSupported = 11,
    AVB17221AECPStatusStreamIsRunning = 12,
    AVB17221AECPStatusAddressAccessAddressTooLow = 2,
    AVB17221AECPStatusAddressAccessAddressTooHigh = 3,
    AVB17221AECPStatusAddressAccessAddressInvalid = 4,
    AVB17221AECPStatusAddressAccessTLVInvalid = 5,
    AVB17221AECPStatusAddressAccessDataInvalid = 6,
    AVB17221AECPStatusAddressAccessUnsupported = 7,
    AVB17221AECPStatusAVCFailure = 2
};
enum __attribute__((enum_extensibility(open))) AVB17221ACMPMessageType : uint8_t;
typedef enum AVB17221ACMPMessageType AVB17221ACMPMessageType;

enum API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos) AVB17221ACMPMessageType : uint8_t {
    AVB17221ACMPMessageTypeConnectTXCommand = 0,
    AVB17221ACMPMessageTypeConnectTXResponse = 1,
    AVB17221ACMPMessageTypeDisconnectTXCommand = 2,
    AVB17221ACMPMessageTypeDisconnectTXResponse = 3,
    AVB17221ACMPMessageTypeGetTXStateCommand = 4,
    AVB17221ACMPMessageTypeGetTXStateResponse = 5,
    AVB17221ACMPMessageTypeConnectRXCommand = 6,
    AVB17221ACMPMessageTypeConnectRXResponse = 7,
    AVB17221ACMPMessageTypeDisconnectRXCommand = 8,
    AVB17221ACMPMessageTypeDisconnectRXResponse = 9,
    AVB17221ACMPMessageTypeGetRXStateCommand = 10,
    AVB17221ACMPMessageTypeGetRXStateResponse = 11,
    AVB17221ACMPMessageTypeGetTXConnectionCommand = 12,
    AVB17221ACMPMessageTypeGetTXConnectionResponse = 13
};
enum __attribute__((enum_extensibility(open))) AVB17221ACMPStatusCode : uint8_t;
typedef enum AVB17221ACMPStatusCode AVB17221ACMPStatusCode;

enum API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos) AVB17221ACMPStatusCode : uint8_t {
    AVB17221ACMPStatusSuccess = 0,
    AVB17221ACMPStatusListenerUnknownID = 1,
    AVB17221ACMPStatusTalkerUnknownID = 2,
    AVB17221ACMPStatusTalkerDestMACFail = 3,
    AVB17221ACMPStatusTalkerNoStreamIndex = 4,
    AVB17221ACMPStatusTalkerNoBandwidth = 5,
    AVB17221ACMPStatusTalkerExclusive = 6,
    AVB17221ACMPStatusListenerTalkerTimeout = 7,
    AVB17221ACMPStatusListenerExclusive = 8,
    AVB17221ACMPStatusStateUnavailable = 9,
    AVB17221ACMPStatusNotConnected = 10,
    AVB17221ACMPStatusNoSuchConnection = 11,
    AVB17221ACMPStatusUnableToSendMessage = 12,
    AVB17221ACMPStatusTalkerMisbehaving = 13,
    AVB17221ACMPStatusListenerMisbehaving = 14,
    AVB17221ACMPStatusSRPFace = 15,
    AVB17221ACMPStatusControllerNotAuthorized = 16,
    AVB17221ACMPStatusIncompatibleRequest = 17,
    AVB17221ACMPStatusListenerInvalidConnection API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 18,
    AVB17221ACMPStatusListenerCanOnlyListenOnce API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 19,
    AVB17221ACMPStatusNotSupported = 31
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVB17221ACMPFlags : uint16_t;
typedef enum AVB17221ACMPFlags AVB17221ACMPFlags;

enum API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos) AVB17221ACMPFlags : uint16_t {
    AVB17221ACMPFlagsNone = 0,
    AVB17221ACMPFlagsClassB = 1,
    AVB17221ACMPFlagsFastConnect = 2,
    AVB17221ACMPFlagsSavedState = 4,
    AVB17221ACMPFlagsStreamingWait = 8,
    AVB17221ACMPFlagsSupportsEncrypted = 16,
    AVB17221ACMPFlagsEncryptedPDU = 32,
    AVB17221ACMPFlagsStreamingTalkerFailed = 64,
    AVB17221ACMPFlagsStreamingConnectedListenersValid API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 128,
    AVB17221ACMPFlagsStreamingNoStreamReservationProtocol API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 256,
    AVB17221ACMPFlagsStreamingUsingUDP API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 512
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVB17221ACMPIPFlag : uint16_t;
typedef enum AVB17221ACMPIPFlag AVB17221ACMPIPFlag;

enum API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) AVB17221ACMPIPFlag : uint16_t {
    AVB17221ACMPIPFlagNone = 0
};
enum __attribute__((enum_extensibility(open))) AVB17221AEMCommandType : uint16_t;
typedef enum AVB17221AEMCommandType AVB17221AEMCommandType;

enum API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos) AVB17221AEMCommandType : uint16_t {
    AVB17221AEMCommandTypeAcquireEntity = 0,
    AVB17221AEMCommandTypeLockEntity = 1,
    AVB17221AEMCommandTypeEntityAvailable = 2,
    AVB17221AEMCommandTypeControllerAvailable = 3,
    AVB17221AEMCommandTypeReadDescriptor = 4,
    AVB17221AEMCommandTypeWriteDescriptor = 5,
    AVB17221AEMCommandTypeSetConfiguration = 6,
    AVB17221AEMCommandTypeGetConfiguration = 7,
    AVB17221AEMCommandTypeSetStreamFormat = 8,
    AVB17221AEMCommandTypeGetStreamFormat = 9,
    AVB17221AEMCommandTypeSetVideoFormat = 10,
    AVB17221AEMCommandTypeGetVideoFormat = 11,
    AVB17221AEMCommandTypeSetSensorFormat = 12,
    AVB17221AEMCommandTypeGetSensorFormat = 13,
    AVB17221AEMCommandTypeSetStreamInfo = 14,
    AVB17221AEMCommandTypeGetStreamInfo = 15,
    AVB17221AEMCommandTypeSetName = 16,
    AVB17221AEMCommandTypeGetName = 17,
    AVB17221AEMCommandTypeSetAssociationID = 18,
    AVB17221AEMCommandTypeGetAssociationID = 19,
    AVB17221AEMCommandTypeSetSamplingRate = 20,
    AVB17221AEMCommandTypeGetSamplingRate = 21,
    AVB17221AEMCommandTypeSetClockSource = 22,
    AVB17221AEMCommandTypeGetClockSource = 23,
    AVB17221AEMCommandTypeSetControl = 24,
    AVB17221AEMCommandTypeGetControl = 25,
    AVB17221AEMCommandTypeIncrementControl = 26,
    AVB17221AEMCommandTypeDecrementControl = 27,
    AVB17221AEMCommandTypeSetSignalSelector = 28,
    AVB17221AEMCommandTypeGetSignalSelector = 29,
    AVB17221AEMCommandTypeSetMixer = 30,
    AVB17221AEMCommandTypeGetMixer = 31,
    AVB17221AEMCommandTypeSetMatrix = 32,
    AVB17221AEMCommandTypeGetMatrix = 33,
    AVB17221AEMCommandTypeStartStreaming = 34,
    AVB17221AEMCommandTypeStopStreaming = 35,
    AVB17221AEMCommandTypeRegisterUnsolicitedNotification = 36,
    AVB17221AEMCommandTypeDeregisterUnsolicitedNotification = 37,
    AVB17221AEMCommandTypeIdentifyNotification = 38,
    AVB17221AEMCommandTypeGetAVBInfo = 39,
    AVB17221AEMCommandTypeGetASPath = 40,
    AVB17221AEMCommandTypeGetCounters = 41,
    AVB17221AEMCommandTypeReboot = 42,
    AVB17221AEMCommandTypeGetAudioMap = 43,
    AVB17221AEMCommandTypeAddAudioMapping = 44,
    AVB17221AEMCommandTypeRemoveAudioMapping = 45,
    AVB17221AEMCommandTypeGetVideoMap = 46,
    AVB17221AEMCommandTypeAddVideoMapping = 47,
    AVB17221AEMCommandTypeRemoveVideoMapping = 48,
    AVB17221AEMCommandTypeGetSensorMap = 49,
    AVB17221AEMCommandTypeAddSensorMapping = 50,
    AVB17221AEMCommandTypeRemoveSensorMapping = 51,
    AVB17221AEMCommandTypeStartOperation = 52,
    AVB17221AEMCommandTypeAbortOperation = 53,
    AVB17221AEMCommandTypeOperationStatus = 54,
    AVB17221AEMCommandTypeAuthenticationAddKey = 55,
    AVB17221AEMCommandTypeAuthenticationDeleteKey = 56,
    AVB17221AEMCommandTypeAuthenticationGetKeyList = 57,
    AVB17221AEMCommandTypeAuthenticationGetKey = 58,
    AVB17221AEMCommandTypeAuthenticationAddKeyToChain = 59,
    AVB17221AEMCommandTypeAuthenticationDeleteKeyFromChain = 60,
    AVB17221AEMCommandTypeAuthenticationGetKeychainList = 61,
    AVB17221AEMCommandTypeAuthenticationGetIdentity = 62,
    AVB17221AEMCommandTypeAuthenticationAddToken = 63,
    AVB17221AEMCommandTypeAuthenticationDeleteToken = 64,
    AVB17221AEMCommandTypeAuthenticate = 65,
    AVB17221AEMCommandTypeDeauthenticate = 66,
    AVB17221AEMCommandTypeEnableTransportSecurity = 67,
    AVB17221AEMCommandTypeDisableTransportSecurity = 68,
    AVB17221AEMCommandTypeEnableStreamEncryption = 69,
    AVB17221AEMCommandTypeDisableStreamEncryption = 70,
    AVB17221AEMCommandTypeSetMemoryObjectLength = 71,
    AVB17221AEMCommandTypeGetMemoryObjectLength = 72,
    AVB17221AEMCommandTypeSetStreamBackup = 73,
    AVB17221AEMCommandTypeGetStreamBackup = 74,
    AVB17221AEMCommandTypeGetDynamicInfo API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 75,
    AVB17221AEMCommandTypeSetMaxTransitTime API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 76,
    AVB17221AEMCommandTypeGetMaxTransitTime API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 77,
    AVB17221AEMCommandTypeSetSamplingRateRange API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 78,
    AVB17221AEMCommandTypeGetSamplingRateRange API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 79,
    AVB17221AEMCommandTypeSetPTPInstanceInfo API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 80,
    AVB17221AEMCommandTypeGetPTPInstanceInfo API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 81,
    AVB17221AEMCommandTypeGetPTPInstanceExtendedInfo API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 82,
    AVB17221AEMCommandTypeGetPTPInstanceGrandmasterInfo API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 83,
    AVB17221AEMCommandTypeGetPTPInstancePathCount API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 84,
    AVB17221AEMCommandTypeGetPTPInstancePathTrace API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 85,
    AVB17221AEMCommandTypeGetPTPInstancePerformanceMonitoringCount API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 86,
    AVB17221AEMCommandTypeGetPTPInstancePerformanceMonitoringRecord API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 87,
    AVB17221AEMCommandTypeSetPTPPortInitialIntervals API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 88,
    AVB17221AEMCommandTypeGetPTPPortInitialIntervals API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 89,
    AVB17221AEMCommandTypeGetPTPPortCurrentIntervals API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 91,
    AVB17221AEMCommandTypeSetPTPPortRemoteIntervals API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 92,
    AVB17221AEMCommandTypeGetPTPPortRemoteIntervals API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 93,
    AVB17221AEMCommandTypeSetPTPPortInfo API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 94,
    AVB17221AEMCommandTypeGetPTPPortInfo API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 95,
    AVB17221AEMCommandTypeSetPTPPortOverrides API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 96,
    AVB17221AEMCommandTypeGetPTPPortOverrides API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 97,
    AVB17221AEMCommandTypeGetPTPPortPDelayMonitoringCount API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 98,
    AVB17221AEMCommandTypeGetPTPPortPDelayMonitoringRecord API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 99,
    AVB17221AEMCommandTypeGetPTPPortPerformanceMonitoringCount API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 100,
    AVB17221AEMCommandTypeGetPTPPortPerformanceMonitoringRecord API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 101,
    AVB17221AEMCommandTypeGetPathLatency API_AVAILABLE(macos(12)) API_UNAVAILABLE(ios, tvos) = 102,
    AVB17221AEMCommandTypeAuthenticationGetNonce API_AVAILABLE(macos(14)) API_UNAVAILABLE(ios, tvos) = 103,
    AVB17221AEMCommandTypeAuthenticationAddKeyNonce API_AVAILABLE(macos(14)) API_UNAVAILABLE(ios, tvos) = 104
};
enum __attribute__((enum_extensibility(open))) AVB17221AECPAddressAccessTLVMode : uint8_t;
typedef enum AVB17221AECPAddressAccessTLVMode AVB17221AECPAddressAccessTLVMode;

enum API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos) AVB17221AECPAddressAccessTLVMode : uint8_t {
    AVB17221AECPAddressAccessTLVModeRead = 0,
    AVB17221AECPAddressAccessTLVModeWrite = 1,
    AVB17221AECPAddressAccessTLVModeExecute = 2
};
extern NSString *const _Nonnull AVBErrorDomain;

#ifdef __cplusplus
}
#endif
