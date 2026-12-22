#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <IOBluetooth/BluetoothAssignedNumbers.h>
#include <IOKit/IOTypes.h>
#include <libkern/OSByteOrder.h>

typedef uint16_t BluetoothConnectionHandle;
typedef uint8_t BluetoothLMPHandle;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kBluetoothConnectionHandleSerialDeviceReserved = 4095,
    kBluetoothConnectionHandleNone = 65535
};
typedef uint8_t BluetoothReasonCode;
typedef uint8_t BluetoothEncryptionEnable;

enum {
    kBluetoothEncryptionEnableOff = 0,
    kBluetoothEncryptionEnableOn = 1,
    kBluetoothEncryptionEnableBREDRE0 = 1,
    kBluetoothEncryptionEnableLEAESCCM = 1,
    kBluetoothEncryptionEnableBREDRAESCCM = 2
};
typedef uint8_t BluetoothKeyFlag;

enum {
    kBluetoothKeyFlagSemiPermanent = 0,
    kBluetoothKeyFlagTemporary = 1
};
typedef uint8_t BluetoothKeyType;

enum {
    kBluetoothKeyTypeCombination = 0,
    kBluetoothKeyTypeLocalUnit = 1,
    kBluetoothKeyTypeRemoteUnit = 2,
    kBluetoothKeyTypeDebugCombination = 3,
    kBluetoothKeyTypeUnauthenticatedCombination = 4,
    kBluetoothKeyTypeAuthenticatedCombination = 5,
    kBluetoothKeyTypeChangedCombination = 6,
    kBluetoothKeyTypeUnauthenticatedCombinationP256 = 7,
    kBluetoothKeyTypeAuthenticatedCombinationP256 = 8
};
typedef uint16_t BluetoothPacketType;

enum {
    kBluetoothPacketTypeReserved1 = 1,
    kBluetoothPacketType2DH1Omit = 2,
    kBluetoothPacketType3DH1Omit = 4,
    kBluetoothPacketTypeDM1 = 8,
    kBluetoothPacketTypeDH1 = 16,
    kBluetoothPacketTypeHV1 = 32,
    kBluetoothPacketTypeHV2 = 64,
    kBluetoothPacketTypeHV3 = 128,
    kBluetoothPacketTypeDV = 256,
    kBluetoothPacketType2DH3Omit = 256,
    kBluetoothPacketType3DH3Omit = 512,
    kBluetoothPacketTypeAUX = 512,
    kBluetoothPacketTypeDM3 = 1024,
    kBluetoothPacketTypeDH3 = 2048,
    kBluetoothPacketType2DH5Omit = 4096,
    kBluetoothPacketType3DM5Omit = 8192,
    kBluetoothPacketTypeDM5 = 16384,
    kBluetoothPacketTypeDH5 = 32768,
    kBluetoothPacketTypeEnd
};

enum {
    kBluetoothSynchronousConnectionPacketTypeNone = 0,
    kBluetoothSynchronousConnectionPacketTypeHV1 = 1,
    kBluetoothSynchronousConnectionPacketTypeHV2 = 2,
    kBluetoothSynchronousConnectionPacketTypeHV3 = 4,
    kBluetoothSynchronousConnectionPacketTypeEV3 = 8,
    kBluetoothSynchronousConnectionPacketTypeEV4 = 16,
    kBluetoothSynchronousConnectionPacketTypeEV5 = 32,
    kBluetoothSynchronousConnectionPacketType2EV3Omit = 64,
    kBluetoothSynchronousConnectionPacketType3EV3Omit = 128,
    kBluetoothSynchronousConnectionPacketType2EV5Omit = 256,
    kBluetoothSynchronousConnectionPacketType3EV5Omit = 512,
    kBluetoothSynchronousConnectionPacketTypeFutureUse = 64512,
    kBluetoothSynchronousConnectionPacketTypeAll = 65535,
    kBluetoothSynchronousConnectionPacketTypeEnd
};
typedef uint32_t BluetoothLAP;

enum {
    kBluetoothGeneralInquiryAccessCodeIndex = 0,
    kBluetoothGeneralInquiryAccessCodeLAPValue = 10390323,
    kBluetoothLimitedInquiryAccessCodeIndex = 1,
    kBluetoothLimitedInquiryAccessCodeLAPValue = 10390272,
    kBluetoothLimitedInquiryAccessCodeEnd
};
typedef uint8_t BluetoothPageScanRepetitionMode;

enum {
    kBluetoothPageScanRepetitionModeR0 = 0,
    kBluetoothPageScanRepetitionModeR1 = 1,
    kBluetoothPageScanRepetitionModeR2 = 2
};
typedef uint8_t BluetoothPageScanPeriodMode;

enum {
    kBluetoothPageScanPeriodModeP0 = 0,
    kBluetoothPageScanPeriodModeP1 = 1,
    kBluetoothPageScanPeriodModeP2 = 2
};
typedef uint8_t BluetoothPageScanMode;

enum {
    kBluetoothPageScanModeMandatory = 0,
    kBluetoothPageScanModeOptional1 = 1,
    kBluetoothPageScanModeOptional2 = 2,
    kBluetoothPageScanModeOptional3 = 3
};
typedef uint8_t BluetoothHCIPageScanType;

enum BluetoothHCIPageScanTypes {
    kBluetoothHCIPageScanTypeStandard = 0,
    kBluetoothHCIPageScanTypeInterlaced = 1,
    kBluetoothHCIPageScanTypeReservedStart = 2,
    kBluetoothHCIPageScanTypeReservedEnd = 255
};
typedef uint8_t BluetoothHCIErroneousDataReporting;

enum {
    kBluetoothHCIErroneousDataReportingDisabled = 0,
    kBluetoothHCIErroneousDataReportingEnabled = 1,
    kBluetoothHCIErroneousDataReportingReservedStart = 2,
    kBluetoothHCIErroneousDataReportingReservedEnd = 255
};
struct BluetoothDeviceAddress;
typedef struct BluetoothDeviceAddress BluetoothDeviceAddress;

struct BluetoothDeviceAddress {
    uint8_t data[6];
};
struct BluetoothKey;
typedef struct BluetoothKey BluetoothKey;

struct BluetoothKey {
    uint8_t data[16];
};
struct BluetoothIRK;
typedef struct BluetoothIRK BluetoothIRK;

struct BluetoothIRK {
    uint8_t data[16];
};
struct BluetoothPINCode;
typedef struct BluetoothPINCode BluetoothPINCode;

struct BluetoothPINCode {
    uint8_t data[16];
};
typedef uint32_t BluetoothClassOfDevice;
typedef uint32_t BluetoothServiceClassMajor;
typedef uint32_t BluetoothDeviceClassMajor;
typedef uint32_t BluetoothDeviceClassMinor;

enum {
    kBluetoothDeviceNameMaxLength = 248
};
typedef uint8_t BluetoothDeviceName[248];
typedef uint16_t BluetoothClockOffset;
typedef uint8_t BluetoothRole;
typedef uint8_t BluetoothAllowRoleSwitch;

enum {
    kBluetoothDontAllowRoleSwitch = 0,
    kBluetoothAllowRoleSwitch = 1
};

enum {
    kBluetoothRoleBecomeCentral = 0,
    kBluetoothRoleRemainPeripheral = 1,
    kBluetoothRoleBecomeMaster __attribute__((deprecated("No longer supported."))) = kBluetoothRoleBecomeCentral,
    kBluetoothRoleRemainSlave __attribute__((deprecated("No longer supported."))) = kBluetoothRoleRemainPeripheral
};
struct BluetoothSetEventMask;
typedef struct BluetoothSetEventMask BluetoothSetEventMask;

struct BluetoothSetEventMask {
    uint8_t data[8];
};
typedef uint8_t BluetoothPINType;

enum {
    kBluetoothL2CAPMaxPacketSize = 65535,
    kBluetoothACLLogicalChannelReserved = 0,
    kBluetoothACLLogicalChannelL2CAPContinue = 1,
    kBluetoothACLLogicalChannelL2CAPStart = 2,
    kBluetoothACLLogicalChannelLMP = 3
};
typedef uint16_t BluetoothL2CAPChannelID;

enum {
    kBluetoothL2CAPChannelNull = 0,
    kBluetoothL2CAPChannelSignalling = 1,
    kBluetoothL2CAPChannelConnectionLessData = 2,
    kBluetoothL2CAPChannelAMPManagerProtocol = 3,
    kBluetoothL2CAPChannelAttributeProtocol = 4,
    kBluetoothL2CAPChannelLESignalling = 5,
    kBluetoothL2CAPChannelSecurityManager = 6,
    kBluetoothL2CAPChannelBREDRSecurityManager = 7,
    kBluetoothL2CAPChannelReservedStart = 8,
    kBluetoothL2CAPChannelLEAP = 42,
    kBluetoothL2CAPChannelLEAS = 43,
    kBluetoothL2CAPChannelMagicPairing = 48,
    kBluetoothL2CAPChannelMagnet = 58,
    kBluetoothL2CAPChannelReservedEnd = 62,
    kBluetoothL2CAPChannelAMPTestManager = 63,
    kBluetoothL2CAPChannelDynamicStart = 64,
    kBluetoothL2CAPChannelDynamicEnd = 65535,
    kBluetoothL2CAPChannelEnd = 65535
};
typedef BluetoothL2CAPChannelID BluetoothL2CAPGroupID;
typedef uint16_t BluetoothL2CAPPSM;

typedef enum {
    kBluetoothL2CAPCommandCodeReserved = 0,
    kBluetoothL2CAPCommandCodeCommandReject = 1,
    kBluetoothL2CAPCommandCodeConnectionRequest = 2,
    kBluetoothL2CAPCommandCodeConnectionResponse = 3,
    kBluetoothL2CAPCommandCodeConfigureRequest = 4,
    kBluetoothL2CAPCommandCodeConfigureResponse = 5,
    kBluetoothL2CAPCommandCodeDisconnectionRequest = 6,
    kBluetoothL2CAPCommandCodeDisconnectionResponse = 7,
    kBluetoothL2CAPCommandCodeEchoRequest = 8,
    kBluetoothL2CAPCommandCodeEchoResponse = 9,
    kBluetoothL2CAPCommandCodeInformationRequest = 10,
    kBluetoothL2CAPCommandCodeInformationResponse = 11,
    kBluetoothL2CAPCommandCodeCreateChannelRequest = 12,
    kBluetoothL2CAPCommandCodeCreateChannelResponse = 13,
    kBluetoothL2CAPCommandCodeMoveChannelRequest = 14,
    kBluetoothL2CAPCommandCodeMoveChannelResponse = 15,
    kBluetoothL2CAPCommandCodeMoveChannelConfirmation = 16,
    kBluetoothL2CAPCommandCodeMoveChannelConfirmationResponse = 17,
    kBluetoothL2CAPCommandCodeConnectionParameterUpdateRequest = 18,
    kBluetoothL2CAPCommandCodeConnectionParameterUpdateResponse = 19,
    kBluetoothL2CAPCommandCodeLECreditBasedConnectionRequest = 20,
    kBluetoothL2CAPCommandCodeLECreditBasedConnectionResponse = 21,
    kBluetoothL2CAPCommandCodeLEFlowControlCredit = 22
} BluetoothL2CAPCommandCode;

typedef enum {
    kBluetoothL2CAPCommandRejectReasonCommandNotUnderstood = 0,
    kBluetoothL2CAPCommandRejectReasonSignallingMTUExceeded = 1,
    kBluetoothL2CAPCommandRejectReasonInvalidCIDInRequest = 2
} BluetoothL2CAPCommandRejectReason;
typedef uint16_t BluetoothL2CAPMTU;
typedef uint16_t BluetoothL2CAPLinkTimeout;
typedef uint16_t BluetoothL2CAPFlushTimeout;

enum {
    kBluetoothL2CAPFlushTimeoutUseExisting = 0,
    kBluetoothL2CAPFlushTimeoutImmediate = 1,
    kBluetoothL2CAPFlushTimeoutForever = 65535,
    kBluetoothL2CAPFlushTimeoutEnd
};
struct BluetoothL2CAPQualityOfServiceOptions;
typedef struct BluetoothL2CAPQualityOfServiceOptions BluetoothL2CAPQualityOfServiceOptions;

struct BluetoothL2CAPQualityOfServiceOptions {
    uint8_t flags;
    uint8_t serviceType;
    uint32_t tokenRate;
    uint32_t tokenBucketSize;
    uint32_t peakBandwidth;
    uint32_t latency;
    uint32_t delayVariation;
};
struct BluetoothL2CAPRetransmissionAndFlowControlOptions;
typedef struct BluetoothL2CAPRetransmissionAndFlowControlOptions BluetoothL2CAPRetransmissionAndFlowControlOptions;

struct BluetoothL2CAPRetransmissionAndFlowControlOptions {
    uint8_t flags;
    uint8_t txWindowSize;
    uint8_t maxTransmit;
    uint16_t retransmissionTimeout;
    uint16_t monitorTimeout;
    uint16_t maxPDUPayloadSize;
};

enum BluetoothL2CAPSegmentationAndReassembly {
    kBluetoothL2CAPSegmentationAndReassemblyUnsegmentedSDU = 0,
    kBluetoothL2CAPSegmentationAndReassemblyStartOfSDU = 1,
    kBluetoothL2CAPSegmentationAndReassemblyEndOfSDU = 2,
    kBluetoothL2CAPSegmentationAndReassemblyContinuationOfSDU = 3
};
typedef enum BluetoothL2CAPSegmentationAndReassembly BluetoothL2CAPSegmentationAndReassembly;

enum {
    kBluetoothL2CAPInfoTypeMaxConnectionlessMTUSize = 1
};

enum {
    kBluetoothL2CAPPacketHeaderSize = 4
};
typedef uint16_t BluetoothL2CAPByteCount;
typedef uint8_t BluetoothL2CAPCommandID;
typedef uint16_t BluetoothL2CAPCommandByteCount;

typedef enum {
    kBluetoothL2CAPConnectionResultSuccessful = 0,
    kBluetoothL2CAPConnectionResultPending = 1,
    kBluetoothL2CAPConnectionResultRefusedPSMNotSupported = 2,
    kBluetoothL2CAPConnectionResultRefusedSecurityBlock = 3,
    kBluetoothL2CAPConnectionResultRefusedNoResources = 4,
    kBluetoothL2CAPConnectionResultRefusedReserved = 5,
    kBluetoothL2CAPConnectionResultRefusedInvalidSourceCID = 6,
    kBluetoothL2CAPConnectionResultRefusedSourceCIDAlreadyAllocated = 7
} BluetoothL2CAPConnectionResult;

typedef enum {
    kBluetoothL2CAPConnectionStatusNoInfoAvailable = 0,
    kBluetoothL2CAPConnectionStatusAuthenticationPending = 1,
    kBluetoothL2CAPConnectionStatusAuthorizationPending = 2
} BluetoothL2CAPConnectionStatus;

typedef enum {
    kBluetoothL2CAPConfigurationResultSuccess = 0,
    kBluetoothL2CAPConfigurationResultUnacceptableParams = 1,
    kBluetoothL2CAPConfigurationResultRejected = 2,
    kBluetoothL2CAPConfigurationResultUnknownOptions = 3
} BluetoothL2CAPConfigurationResult;

typedef enum {
    kBluetoothL2CAPConfigurationOptionMTU = 1,
    kBluetoothL2CAPConfigurationOptionFlushTimeout = 2,
    kBluetoothL2CAPConfigurationOptionQoS = 3,
    kBluetoothL2CAPConfigurationOptionRetransmissionAndFlowControl = 4,
    kBluetoothL2CAPConfigurationOptionFrameCheckSequence = 5,
    kBluetoothL2CAPConfigurationOptionExtendedFlowSpecification = 6,
    kBluetoothL2CAPConfigurationOptionExtendedWindowSize = 7
} BluetoothL2CAPConfigurationOption;

enum {
    kBluetoothL2CAPConfigurationOptionMTULength = 2,
    kBluetoothL2CAPConfigurationOptionFlushTimeoutLength = 2,
    kBluetoothL2CAPConfigurationOptionQoSLength = 22,
    kBluetoothL2CAPConfigurationOptionRetransmissionAndFlowControlLength = 9
};

typedef enum {
    kBluetoothL2CAPConfigurationBasicL2CAPModeFlag = 0,
    kBluetoothL2CAPConfigurationRetransmissionModeFlag = 1,
    kBluetoothL2CAPConfigurationFlowControlModeFlag = 2,
    kBluetoothL2CAPConfigurationEnhancedRetransmissionMode = 3,
    kBluetoothL2CAPConfigurationStreamingMode = 4
} BluetoothL2CAPConfigurationRetransmissionAndFlowControlFlags;

typedef enum {
    kBluetoothL2CAPInformationTypeConnectionlessMTU = 1,
    kBluetoothL2CAPInformationTypeExtendedFeatures = 2,
    kBluetoothL2CAPInformationTypeFixedChannelsSupported = 3
} BluetoothL2CAPInformationType;

typedef enum {
    kBluetoothL2CAPInformationResultSuccess = 0,
    kBluetoothL2CAPInformationResultNotSupported = 1
} BluetoothL2CAPInformationResult;

typedef enum {
    kBluetoothL2CAPInformationNoExtendedFeatures = 0,
    kBluetoothL2CAPInformationFlowControlMode = 1,
    kBluetoothL2CAPInformationRetransmissionMode = 2,
    kBluetoothL2CAPInformationBidirectionalQoS = 4,
    kBluetoothL2CAPInformationEnhancedRetransmissionMode = 8,
    kBluetoothL2CAPInformationStreamingMode = 16,
    kBluetoothL2CAPInformationFCSOption = 32,
    kBluetoothL2CAPInformationExtendedFlowSpecification = 64,
    kBluetoothL2CAPInformationFixedChannels = 128,
    kBluetoothL2CAPInformationExtendedWindowSize = 256,
    kBluetoothL2CAPUnicastConnectionlessDataReception = 512
} BluetoothL2CAPInformationExtendedFeaturesMask;

typedef enum {
    kBluetoothL2CAPQoSTypeNoTraffic = 0,
    kBluetoothL2CAPQoSTypeBestEffort = 1,
    kBluetoothL2CAPQoSTypeGuaranteed = 2
} BluetoothL2CAPQoSType;

typedef enum {
    kBluetoothL2CAPSupervisoryFuctionTypeReceiverReady = 0,
    kBluetoothL2CAPSupervisoryFuctionTypeReject = 1,
    kBluetoothL2CAPSupervisoryFuctionTypeReceiverNotReady = 2,
    kBluetoothL2CAPSupervisoryFuctionTypeSelectiveReject = 3
} BluetoothL2CAPSupervisoryFuctionType;

enum {
    kBluetoothLETXTimeMin = 328,
    kBluetoothLETXTimeDefault = 328,
    kBluetoothLETXTimeMax = 2120,
    kBluetoothLETXOctetsMin = 27,
    kBluetoothLETXOctetsDefault = 27,
    kBluetoothLETXOctetsMax = 251
};

enum {
    kBluetoothL2CAPMTULowEnergyDefault = kBluetoothLETXOctetsMin,
    kBluetoothL2CAPMTULowEnergyMax = kBluetoothLETXOctetsMax,
    kBluetoothL2CAPMTUMinimum = 48,
    kBluetoothL2CAPMTUDefault = 1017,
    kBluetoothL2CAPMTUMaximum = 65535,
    kBluetoothL2CAPMTUStart = 32767,
    kBluetoothL2CAPMTUSIG = 48,
    kBluetoothL2CAPFlushTimeoutDefault = kBluetoothL2CAPFlushTimeoutForever,
    kBluetoothL2CAPQoSFlagsDefault = 0,
    kBluetoothL2CAPQoSTypeDefault = kBluetoothL2CAPQoSTypeBestEffort,
    kBluetoothL2CAPQoSTokenRateDefault = 0,
    kBluetoothL2CAPQoSTokenBucketSizeDefault = 0,
    kBluetoothL2CAPQoSPeakBandwidthDefault = 0,
    kBluetoothL2CAPQoSLatencyDefault = 4294967295U,
    kBluetoothL2CAPQoSDelayVariationDefault = 4294967295U
};

enum {
    kBluetoothLEMaxTXTimeMin = 328,
    kBluetoothLEMaxTXTimeDefault = kBluetoothL2CAPMTULowEnergyDefault,
    kBluetoothLEMaxTXTimeMax = 2120,
    kBluetoothLEMaxTXOctetsMin = 27,
    kBluetoothLEMaxTXOctetsDefault = 128,
    kBluetoothLEMaxTXOctetsMax = 251
};

#define kBluetoothLESMPTimeout 30
#define kBluetoothLESMPMinEncryptionKeySize 7
#define kBluetoothLESMPMaxEncryptionKeySize 16

enum BluetoothLESecurityManagerKeyDistributionFormat {
    kBluetoothLESecurityManagerEncryptionKey = (1 << 0L),
    kBluetoothLESecurityManagerIDKey = (1 << 1L),
    kBluetoothLESecurityManagerSignKey = (1 << 2L),
    kBluetoothLESecurityManagerLinkKey = (1 << 3L)
};

typedef enum {
    kBluetoothLESecurityManagerCommandCodeReserved = 0,
    kBluetoothLESecurityManagerCommandCodePairingRequest = 1,
    kBluetoothLESecurityManagerCommandCodePairingResponse = 2,
    kBluetoothLESecurityManagerCommandCodePairingConfirm = 3,
    kBluetoothLESecurityManagerCommandCodePairingRandom = 4,
    kBluetoothLESecurityManagerCommandCodePairingFailed = 5,
    kBluetoothLESecurityManagerCommandCodeEncryptionInfo = 6,
    kBluetoothLESecurityManagerCommandCodeMasterIdentification = 7,
    kBluetoothLESecurityManagerCommandCodeIdentityInfo = 8,
    kBluetoothLESecurityManagerCommandCodeIdentityAddressInfo = 9,
    kBluetoothLESecurityManagerCommandCodeSigningInfo = 10,
    kBluetoothLESecurityManagerCommandCodeSecurityRequest = 11,
    kBluetoothLESecurityManagerCommandCodePairingPublicKey = 12,
    kBluetoothLESecurityManagerCommandCodePairingDHKeyCheck = 13,
    kBluetoothLESecurityManagerCommandCodePairingKeypressNotification = 14,
    kBluetoothLESecurityManagerCommandCodeReservedStart = 15,
    kBluetoothLESecurityManagerCommandCodeReservedEnd = 255
} BluetoothLESecurityManagerCommandCode;

typedef enum {
    kBluetoothLESecurityManagerUserInputCapabilityNoInput = 1,
    kBluetoothLESecurityManagerUserInputCapabilityYesNo = 2,
    kBluetoothLESecurityManagerUserInputCapabilityKeyboard = 3
} BluetoothLESecurityManagerUserInputCapability;

typedef enum {
    kBluetoothLESecurityManagerUserOutputCapabilityNoOutput = 1,
    kBluetoothLESecurityManagerUserOutputCapabilityNumericOutput = 2
} BluetoothLESecurityManagerUserOutputCapability;

typedef enum {
    kBluetoothLESecurityManagerIOCapabilityDisplayOnly = 0,
    kBluetoothLESecurityManagerIOCapabilityDisplayYesNo = 1,
    kBluetoothLESecurityManagerIOCapabilityKeyboardOnly = 2,
    kBluetoothLESecurityManagerIOCapabilityNoInputNoOutput = 3,
    kBluetoothLESecurityManagerIOCapabilityKeyboardDisplay = 4,
    kBluetoothLESecurityManagerIOCapabilityReservedStart = 5,
    kBluetoothLESecurityManagerIOCapabilityReservedEnd = 255
} BluetoothLESecurityManagerIOCapability;

typedef enum {
    kBluetoothLESecurityManagerOOBAuthenticationDataNotPresent = 0,
    kBluetoothLESecurityManagerOOBAuthenticationDataPresent = 1,
    kBluetoothLESecurityManagerOOBDataReservedStart = 2,
    kBluetoothLESecurityManagerOOBDataReservedEnd = 255
} BluetoothLESecurityManagerOOBData;

enum {
    kBluetoothLESecurityManagerNoBonding = 0,
    kBluetoothLESecurityManagerBonding = 1,
    kBluetoothLESecurityManagerReservedStart = 2,
    kBluetoothLESecurityManagerReservedEnd = 3
};

typedef enum {
    kBluetoothLESecurityManagerReasonCodeReserved = 0,
    kBluetoothLESecurityManagerReasonCodePasskeyEntryFailed = 1,
    kBluetoothLESecurityManagerReasonCodeOOBNotAvailbale = 2,
    kBluetoothLESecurityManagerReasonCodeAuthenticationRequirements = 3,
    kBluetoothLESecurityManagerReasonCodeConfirmValueFailed = 4,
    kBluetoothLESecurityManagerReasonCodePairingNotSupported = 5,
    kBluetoothLESecurityManagerReasonCodeEncryptionKeySize = 6,
    kBluetoothLESecurityManagerReasonCodeCommandNotSupported = 7,
    kBluetoothLESecurityManagerReasonCodeUnspecifiedReason = 8,
    kBluetoothLESecurityManagerReasonCodeRepeatedAttempts = 9,
    kBluetoothLESecurityManagerReasonCodeInvalidParameters = 10,
    kBluetoothLESecurityManagerReasonCodeDHKeyCheckFailed = 11,
    kBluetoothLESecurityManagerReasonCodeNumericComparisonFailed = 12,
    kBluetoothLESecurityManagerReasonCodeBREDRPairingInProgress = 13,
    kBluetoothLESecurityManagerReasonCodeCrossTransportKeyDerivationGenerationNotAllowed = 14,
    kBluetoothLESecurityManagerReasonCodeReservedStart = 15,
    kBluetoothLESecurityManagerReasonCodeReservedEnd = 255
} BluetoothLESecurityManagerPairingFailedReasonCode;

typedef enum {
    kBluetoothLESecurityManagerNotificationTypePasskeyEntryStarted = 0,
    kBluetoothLESecurityManagerNotificationTypePasskeyDigitEntered = 1,
    kBluetoothLESecurityManagerNotificationTypePasskeyDigitErased = 2,
    kBluetoothLESecurityManagerNotificationTypePasskeyCleared = 3,
    kBluetoothLESecurityManagerNotificationTypePasskeyEntryCompleted = 4,
    kBluetoothLESecurityManagerNotificationTypeReservedStart = 5,
    kBluetoothLESecurityManagerNotificationTypeReservedEnd = 255
} BluetoothLESecurityManagerKeypressNotificationType;

typedef enum {
    kBluetoothAMPManagerCodeReserved = 0,
    kBluetoothAMPManagerCodeAMPCommandReject = 1,
    kBluetoothAMPManagerCodeAMPDiscoverRequest = 2,
    kBluetoothAMPManagerCodeAMPDiscoverResponse = 3,
    kBluetoothAMPManagerCodeAMPChangeNotify = 4,
    kBluetoothAMPManagerCodeAMPChangeResponse = 5,
    kBluetoothAMPManagerCodeAMPGetInfoRequest = 6,
    kBluetoothAMPManagerCodeAMPGetInfoResponse = 7,
    kBluetoothAMPManagerCodeAMPGetAssocRequest = 8,
    kBluetoothAMPManagerCodeAMPGetAssocResponse = 9,
    kBluetoothAMPManagerCodeAMPCreatePhysicalLinkRequest = 10,
    kBluetoothAMPManagerCodeAMPCreatePhysicalLinkResponse = 11,
    kBluetoothAMPManagerCodeAMPDisconnectPhysicalLinkRequest = 12,
    kBluetoothAMPManagerCodeAMPDisconnectPhysicalLinkResponse = 13
} BluetoothAMPManagerCode;

typedef enum {
    kBluetoothAMPManagerCommandRejectReasonCommandNotRecognized = 0
} BluetoothAMPCommandRejectReason;

typedef enum {
    kBluetoothAMPManagerDiscoverResponseControllerStatusPoweredDown = 0,
    kBluetoothAMPManagerDiscoverResponseControllerStatusBluetoothOnly = 1,
    kBluetoothAMPManagerDiscoverResponseControllerStatusNoCapacity = 2,
    kBluetoothAMPManagerDiscoverResponseControllerStatusLowCapacity = 3,
    kBluetoothAMPManagerDiscoverResponseControllerStatusMediumCapacity = 4,
    kBluetoothAMPManagerDiscoverResponseControllerStatusHighCapacity = 5,
    kBluetoothAMPManagerDiscoverResponseControllerStatusFullCapacity = 6
} BluetoothAMPDiscoverResponseControllerStatus;

typedef enum {
    kBluetoothAMPManagerGetInfoResponseSuccess = 0,
    kBluetoothAMPManagerGetInfoResponseInvalidControllerID = 1
} BluetoothAMPGetInfoResponseStatus;

typedef enum {
    kBluetoothAMPManagerGetAssocResponseSuccess = 0,
    kBluetoothAMPManagerGetAssocResponseInvalidControllerID = 1
} BluetoothAMPGetAssocResponseStatus;

typedef enum {
    kBluetoothAMPManagerCreatePhysicalLinkResponseSuccess = 0,
    kBluetoothAMPManagerCreatePhysicalLinkResponseInvalidControllerID = 1,
    kBluetoothAMPManagerCreatePhysicalLinkResponseUnableToStartLinkCreation = 2,
    kBluetoothAMPManagerCreatePhysicalLinkResponseCollisionOccurred = 3,
    kBluetoothAMPManagerCreatePhysicalLinkResponseAMPDisconnectedPhysicalLinkRequestReceived = 4,
    kBluetoothAMPManagerCreatePhysicalLinkResponsePhysicalLinkAlreadyExists = 5,
    kBluetoothAMPManagerCreatePhysicalLinkResponseSecurityViolation = 6
} BluetoothAMPCreatePhysicalLinkResponseStatus;

typedef enum {
    kBluetoothAMPManagerDisconnectPhysicalLinkResponseSuccess = 0,
    kBluetoothAMPManagerDisconnectPhysicalLinkResponseInvalidControllerID = 1,
    kBluetoothAMPManagerDisconnectPhysicalLinkResponseNoPhysicalLink = 2
} BluetoothAMPDisconnectPhysicalLinkResponseStatus;
typedef uint8_t BluetoothHCICommandOpCodeGroup;
typedef uint16_t BluetoothHCICommandOpCodeCommand;
typedef uint16_t BluetoothHCICommandOpCode;
typedef uint32_t BluetoothHCIVendorCommandSelector;

enum {
    kBluetoothHCIOpCodeNoOp = 0,
    kBluetoothHCICommandGroupNoOp = 0,
    kBluetoothHCICommandNoOp = 0,
    kBluetoothHCICommandGroupLinkControl = 1,
    kBluetoothHCICommandInquiry = 1,
    kBluetoothHCICommandInquiryCancel = 2,
    kBluetoothHCICommandPeriodicInquiryMode = 3,
    kBluetoothHCICommandExitPeriodicInquiryMode = 4,
    kBluetoothHCICommandCreateConnection = 5,
    kBluetoothHCICommandDisconnect = 6,
    kBluetoothHCICommandAddSCOConnection = 7,
    kBluetoothHCICommandCreateConnectionCancel = 8,
    kBluetoothHCICommandAcceptConnectionRequest = 9,
    kBluetoothHCICommandRejectConnectionRequest = 10,
    kBluetoothHCICommandLinkKeyRequestReply = 11,
    kBluetoothHCICommandLinkKeyRequestNegativeReply = 12,
    kBluetoothHCICommandPINCodeRequestReply = 13,
    kBluetoothHCICommandPINCodeRequestNegativeReply = 14,
    kBluetoothHCICommandChangeConnectionPacketType = 15,
    kBluetoothHCICommandAuthenticationRequested = 17,
    kBluetoothHCICommandSetConnectionEncryption = 19,
    kBluetoothHCICommandChangeConnectionLinkKey = 21,
    kBluetoothHCICommandMasterLinkKey = 23,
    kBluetoothHCICommandRemoteNameRequest = 25,
    kBluetoothHCICommandReadRemoteSupportedFeatures = 27,
    kBluetoothHCICommandReadRemoteExtendedFeatures = 28,
    kBluetoothHCICommandReadRemoteVersionInformation = 29,
    kBluetoothHCICommandReadClockOffset = 31,
    kBluetoothHCICommandRemoteNameRequestCancel = 26,
    kBluetoothHCICommandReadLMPHandle = 32,
    kBluetoothHCICommandSetupSynchronousConnection = 40,
    kBluetoothHCICommandAcceptSynchronousConnectionRequest = 41,
    kBluetoothHCICommandRejectSynchronousConnectionRequest = 42,
    kBluetoothHCICommandIOCapabilityRequestReply = 43,
    kBluetoothHCICommandUserConfirmationRequestReply = 44,
    kBluetoothHCICommandUserConfirmationRequestNegativeReply = 45,
    kBluetoothHCICommandUserPasskeyRequestReply = 46,
    kBluetoothHCICommandUserPasskeyRequestNegativeReply = 47,
    kBluetoothHCICommandRemoteOOBDataRequestReply = 48,
    kBluetoothHCICommandRemoteOOBDataRequestNegativeReply = 51,
    kBluetoothHCICommandIOCapabilityRequestNegativeReply = 52,
    kBluetoothHCICommandEnhancedSetupSynchronousConnection = 61,
    kBluetoothHCICommandEnhancedAcceptSynchronousConnectionRequest = 62,
    kBluetoothHCICommandTruncatedPage = 63,
    kBluetoothHCICommandTruncatedPageCancel = 64,
    kBluetoothHCICommandSetConnectionlessPeripheralBroadcast = 65,
    kBluetoothHCICommandSetConnectionlessPeripheralBroadcastReceive = 66,
    kBluetoothHCICommandStartSynchronizationTrain = 67,
    kBluetoothHCICommandReceiveSynchronizationTrain = 68,
    kBluetoothHCICommandRemoteOOBExtendedDataRequestReply = 69,
    kBluetoothHCICommandSetConnectionlessSlaveBroadcast __attribute__((deprecated("No longer supported."))) = kBluetoothHCICommandSetConnectionlessPeripheralBroadcast,
    kBluetoothHCICommandSetConnectionlessSlaveBroadcastReceive __attribute__((deprecated("No longer supported."))) = kBluetoothHCICommandSetConnectionlessPeripheralBroadcastReceive,
    kBluetoothHCICommandGroupLinkPolicy = 2,
    kBluetoothHCICommandHoldMode = 1,
    kBluetoothHCICommandSniffMode = 3,
    kBluetoothHCICommandExitSniffMode = 4,
    kBluetoothHCICommandParkMode = 5,
    kBluetoothHCICommandExitParkMode = 6,
    kBluetoothHCICommandQoSSetup = 7,
    kBluetoothHCICommandRoleDiscovery = 9,
    kBluetoothHCICommandSwitchRole = 11,
    kBluetoothHCICommandReadLinkPolicySettings = 12,
    kBluetoothHCICommandWriteLinkPolicySettings = 13,
    kBluetoothHCICommandReadDefaultLinkPolicySettings = 14,
    kBluetoothHCICommandWriteDefaultLinkPolicySettings = 15,
    kBluetoothHCICommandFlowSpecification = 16,
    kBluetoothHCICommandSniffSubrating = 17,
    kBluetoothHCICommandAcceptSniffRequest = 49,
    kBluetoothHCICommandRejectSniffRequest = 50,
    kBluetoothHCICommandGroupHostController = 3,
    kBluetoothHCICommandSetEventMask = 1,
    kBluetoothHCICommandReset = 3,
    kBluetoothHCICommandSetEventFilter = 5,
    kBluetoothHCICommandFlush = 8,
    kBluetoothHCICommandReadPINType = 9,
    kBluetoothHCICommandWritePINType = 10,
    kBluetoothHCICommandCreateNewUnitKey = 11,
    kBluetoothHCICommandReadStoredLinkKey = 13,
    kBluetoothHCICommandWriteStoredLinkKey = 17,
    kBluetoothHCICommandDeleteStoredLinkKey = 18,
    kBluetoothHCICommandChangeLocalName = 19,
    kBluetoothHCICommandReadLocalName = 20,
    kBluetoothHCICommandReadConnectionAcceptTimeout = 21,
    kBluetoothHCICommandWriteConnectionAcceptTimeout = 22,
    kBluetoothHCICommandReadPageTimeout = 23,
    kBluetoothHCICommandWritePageTimeout = 24,
    kBluetoothHCICommandReadScanEnable = 25,
    kBluetoothHCICommandWriteScanEnable = 26,
    kBluetoothHCICommandReadPageScanActivity = 27,
    kBluetoothHCICommandWritePageScanActivity = 28,
    kBluetoothHCICommandReadInquiryScanActivity = 29,
    kBluetoothHCICommandWriteInquiryScanActivity = 30,
    kBluetoothHCICommandReadAuthenticationEnable = 31,
    kBluetoothHCICommandWriteAuthenticationEnable = 32,
    kBluetoothHCICommandReadEncryptionMode = 33,
    kBluetoothHCICommandWriteEncryptionMode = 34,
    kBluetoothHCICommandReadClassOfDevice = 35,
    kBluetoothHCICommandWriteClassOfDevice = 36,
    kBluetoothHCICommandReadVoiceSetting = 37,
    kBluetoothHCICommandWriteVoiceSetting = 38,
    kBluetoothHCICommandReadAutomaticFlushTimeout = 39,
    kBluetoothHCICommandWriteAutomaticFlushTimeout = 40,
    kBluetoothHCICommandReadNumberOfBroadcastRetransmissions = 41,
    kBluetoothHCICommandWriteNumberOfBroadcastRetransmissions = 42,
    kBluetoothHCICommandReadHoldModeActivity = 43,
    kBluetoothHCICommandWriteHoldModeActivity = 44,
    kBluetoothHCICommandReadTransmitPowerLevel = 45,
    kBluetoothHCICommandReadSCOFlowControlEnable = 46,
    kBluetoothHCICommandWriteSCOFlowControlEnable = 47,
    kBluetoothHCICommandSetHostControllerToHostFlowControl = 49,
    kBluetoothHCICommandHostBufferSize = 51,
    kBluetoothHCICommandHostNumberOfCompletedPackets = 53,
    kBluetoothHCICommandReadLinkSupervisionTimeout = 54,
    kBluetoothHCICommandWriteLinkSupervisionTimeout = 55,
    kBluetoothHCICommandReadNumberOfSupportedIAC = 56,
    kBluetoothHCICommandReadCurrentIACLAP = 57,
    kBluetoothHCICommandWriteCurrentIACLAP = 58,
    kBluetoothHCICommandReadPageScanPeriodMode = 59,
    kBluetoothHCICommandWritePageScanPeriodMode = 60,
    kBluetoothHCICommandReadPageScanMode = 61,
    kBluetoothHCICommandWritePageScanMode = 62,
    kBluetoothHCICommandSetAFHClassification = 63,
    kBluetoothHCICommandReadInquiryScanType = 66,
    kBluetoothHCICommandWriteInquiryScanType = 67,
    kBluetoothHCICommandReadInquiryMode = 68,
    kBluetoothHCICommandWriteInquiryMode = 69,
    kBluetoothHCICommandReadPageScanType = 70,
    kBluetoothHCICommandWritePageScanType = 71,
    kBluetoothHCICommandReadAFHChannelAssessmentMode = 72,
    kBluetoothHCICommandWriteAFHChannelAssessmentMode = 73,
    kBluetoothHCICommandReadExtendedInquiryResponse = 81,
    kBluetoothHCICommandWriteExtendedInquiryResponse = 82,
    kBluetoothHCICommandRefreshEncryptionKey = 83,
    kBluetoothHCICommandReadSimplePairingMode = 85,
    kBluetoothHCICommandWriteSimplePairingMode = 86,
    kBluetoothHCICommandReadLocalOOBData = 87,
    kBluetoothHCICommandReadInquiryResponseTransmitPower = 88,
    kBluetoothHCICommandWriteInquiryResponseTransmitPower = 89,
    kBluetoothHCICommandSendKeypressNotification = 96,
    kBluetoothHCICommandReadDefaultErroneousDataReporting = 90,
    kBluetoothHCICommandWriteDefaultErroneousDataReporting = 91,
    kBluetoothHCICommandEnhancedFlush = 95,
    kBluetoothHCICommandReadLogicalLinkAcceptTimeout = 97,
    kBluetoothHCICommandWriteLogicalLinkAcceptTimeout = 98,
    kBluetoothHCICommandSetEventMaskPageTwo = 99,
    kBluetoothHCICommandReadLocationData = 100,
    kBluetoothHCICommandWriteLocationData = 101,
    kBluetoothHCICommandReadFlowControlMode = 102,
    kBluetoothHCICommandWriteFlowControlMode = 103,
    kBluetoothHCICommandReadEnhancedTransmitPowerLevel = 104,
    kBluetoothHCICommandReadBestEffortFlushTimeout = 105,
    kBluetoothHCICommandWriteBestEffortFlushTimeout = 106,
    kBluetoothHCICommandShortRangeMode = 107,
    kBluetoothHCICommandReadLEHostSupported = 108,
    kBluetoothHCICommandWriteLEHostSupported = 109,
    kBluetoothHCICommandSetMWSChannelParameters = 110,
    kBluetoothHCICommandSetExternalFrameConfiguration = 111,
    kBluetoothHCICommandSetMWSSignaling = 112,
    kBluetoothHCICommandSetMWSTransportLayer = 113,
    kBluetoothHCICommandSetMWSScanFrequencyTable = 114,
    kBluetoothHCICommandSetMWSPATTERNConfiguration = 115,
    kBluetoothHCICommandSetReservedLTADDR = 116,
    kBluetoothHCICommandDeleteReservedLTADDR = 117,
    kBluetoothHCICommandSetConnectionlessPeripheralBroadcastData = 118,
    kBluetoothHCICommandReadSynchronizationTrainParameters = 119,
    kBluetoothHCICommandWriteSynchronizationTrainParameters = 120,
    kBluetoothHCICommandReadSecureConnectionsHostSupport = 121,
    kBluetoothHCICommandWriteSecureConnectionsHostSupport = 122,
    kBluetoothHCICommandReadAuthenticatedPayloadTimeout = 123,
    kBluetoothHCICommandWriteAuthenticatedPayloadTimeout = 124,
    kBluetoothHCICommandReadLocalOOBExtendedData = 125,
    kBluetoothHCICommandReadExtendedPageTimeout = 126,
    kBluetoothHCICommandWriteExtendedPageTimeout = 127,
    kBluetoothHCICommandReadExtendedInquiryLength = 128,
    kBluetoothHCICommandWriteExtendedInquiryLength = 129,
    kBluetoothHCICommandSetConnectionlessSlaveBroadcastData __attribute__((deprecated("No longer supported."))) = kBluetoothHCICommandSetConnectionlessPeripheralBroadcastData,
    kBluetoothHCICommandGroupInformational = 4,
    kBluetoothHCICommandReadLocalVersionInformation = 1,
    kBluetoothHCICommandReadLocalSupportedCommands = 2,
    kBluetoothHCICommandReadLocalSupportedFeatures = 3,
    kBluetoothHCICommandReadLocalExtendedFeatures = 4,
    kBluetoothHCICommandReadBufferSize = 5,
    kBluetoothHCICommandReadCountryCode = 7,
    kBluetoothHCICommandReadDeviceAddress = 9,
    kBluetoothHCICommandReadDataBlockSize = 10,
    kBluetoothHCICommandReadLocalSupportedCodecs = 11,
    kBluetoothHCICommandGroupStatus = 5,
    kBluetoothHCICommandReadFailedContactCounter = 1,
    kBluetoothHCICommandResetFailedContactCounter = 2,
    kBluetoothHCICommandGetLinkQuality = 3,
    kBluetoothHCICommandReadRSSI = 5,
    kBluetoothHCICommandReadAFHMappings = 6,
    kBluetoothHCICommandReadClock = 7,
    kBluetoothHCICommandReadEncryptionKeySize = 8,
    kBluetoothHCICommandReadLocalAMPInfo = 9,
    kBluetoothHCICommandReadLocalAMPASSOC = 10,
    kBluetoothHCICommandWriteRemoteAMPASSOC = 11,
    kBluetoothHCICommandGetMWSTransportLayerConfiguration = 12,
    kBluetoothHCICommandSetTriggeredClockCapture = 13,
    kBluetoothHCICommandGroupTesting = 6,
    kBluetoothHCICommandReadLoopbackMode = 1,
    kBluetoothHCICommandWriteLoopbackMode = 2,
    kBluetoothHCICommandEnableDeviceUnderTestMode = 3,
    kBluetoothHCICommandWriteSimplePairingDebugMode = 4,
    kBluetoothHCICommandEnableAMPReceiverReports = 7,
    kBluetoothHCICommandAMPTestEnd = 8,
    kBluetoothHCICommandAMPTest = 9,
    kBluetoothHCICommandGroupLowEnergy = 8,
    kBluetoothHCICommandLESetEventMask = 1,
    kBluetoothHCICommandLEReadBufferSize = 2,
    kBluetoothHCICommandLEReadLocalSupportedFeatures = 3,
    kBluetoothHCICommandLESetRandomAddress = 5,
    kBluetoothHCICommandLESetAdvertisingParameters = 6,
    kBluetoothHCICommandLEReadAdvertisingChannelTxPower = 7,
    kBluetoothHCICommandLESetAdvertisingData = 8,
    kBluetoothHCICommandLESetScanResponseData = 9,
    kBluetoothHCICommandLESetAdvertiseEnable = 10,
    kBluetoothHCICommandLESetScanParameters = 11,
    kBluetoothHCICommandLESetScanEnable = 12,
    kBluetoothHCICommandLECreateConnection = 13,
    kBluetoothHCICommandLECreateConnectionCancel = 14,
    kBluetoothHCICommandLEReadWhiteListSize = 15,
    kBluetoothHCICommandLEClearWhiteList = 16,
    kBluetoothHCICommandLEAddDeviceToWhiteList = 17,
    kBluetoothHCICommandLERemoveDeviceFromWhiteList = 18,
    kBluetoothHCICommandLEConnectionUpdate = 19,
    kBluetoothHCICommandLESetHostChannelClassification = 20,
    kBluetoothHCICommandLEReadChannelMap = 21,
    kBluetoothHCICommandLEReadRemoteUsedFeatures = 22,
    kBluetoothHCICommandLEEncrypt = 23,
    kBluetoothHCICommandLERand = 24,
    kBluetoothHCICommandLEStartEncryption = 25,
    kBluetoothHCICommandLELongTermKeyRequestReply = 26,
    kBluetoothHCICommandLELongTermKeyRequestNegativeReply = 27,
    kBluetoothHCICommandLEReadSupportedStates = 28,
    kBluetoothHCICommandLEReceiverTest = 29,
    kBluetoothHCICommandLETransmitterTest = 30,
    kBluetoothHCICommandLETestEnd = 31,
    kBluetoothHCICommandLERemoteConnectionParameterRequestReply = 32,
    kBluetoothHCICommandLERemoteConnectionParameterRequestNegativeReply = 33,
    kBluetoothHCICommandLESetDataLength = 34,
    kBluetoothHCICommandLEReadSuggestedDefaultDataLength = 35,
    kBluetoothHCICommandLEWriteSuggestedDefaultDataLength = 36,
    kBluetoothHCICommandLEReadLocalP256PublicKey = 37,
    kBluetoothHCICommandLEGenerateDHKey = 38,
    kBluetoothHCICommandLEAddDeviceToResolvingList = 39,
    kBluetoothHCICommandLERemoveDeviceFromResolvingList = 40,
    kBluetoothHCICommandLEClearResolvingList = 41,
    kBluetoothHCICommandLEReadResolvingListSize = 42,
    kBluetoothHCICommandLEReadPeerResolvableAddress = 43,
    kBluetoothHCICommandLEReadLocalResolvableAddress = 44,
    kBluetoothHCICommandLESetAddressResolutionEnable = 45,
    kBluetoothHCICommandLESetResolvablePrivateAddressTimeout = 46,
    kBluetoothHCICommandLEReadMaximumDataLength = 47,
    kBluetoothHCICommandLEReadPhy = 48,
    kBluetoothHCICommandLESetDefaultPhy = 49,
    kBluetoothHCICommandLESetPhy = 50,
    kBluetoothHCICommandLEEnhancedReceiverTest = 51,
    kBluetoothHCICommandLEEnhancedTransmitterTest = 52,
    kBluetoothHCICommandLESetAdvertisingSetRandomAddress = 53,
    kBluetoothHCICommandLESetExtendedAdvertisingParameters = 54,
    kBluetoothHCICommandLESetExtendedAdvertisingData = 55,
    kBluetoothHCICommandLESetExtendedScanResponseData = 56,
    kBluetoothHCICommandLESetExtendedAdvertisingEnableCommand = 57,
    kBluetoothHCICommandLEReadMaximumAdvertisingDataLength = 58,
    kBluetoothHCICommandLEReadNumberofSupportedAdvertisingSets = 59,
    kBluetoothHCICommandLERemoveAdvertisingSet = 60,
    kBluetoothHCICommandLEClearAdvertisingSets = 61,
    kBluetoothHCICommandLESetPeriodicAdvertisingParameters = 62,
    kBluetoothHCICommandLESetPeriodicAdvertisingData = 63,
    kBluetoothHCICommandLESetPeriodicAdvertisingEnable = 64,
    kBluetoothHCICommandLESetExtendedScanParameters = 65,
    kBluetoothHCICommandLESetExtendedScanEnable = 66,
    kBluetoothHCICommandLEExtendedCreateConnection = 67,
    kBluetoothHCICommandLEPeriodicAdvertisingCreateSync = 68,
    kBluetoothHCICommandLEPeriodicAdvertisingCreateSyncCancel = 69,
    kBluetoothHCICommandLEPeriodicAdvertisingTerminateSync = 70,
    kBluetoothHCICommandLEAddDeviceToPeriodicAdvertiserList = 71,
    kBluetoothHCICommandLERemoveDeviceFromPeriodicAdvertiserList = 72,
    kBluetoothHCICommandLEClearPeriodicAdvertiserList = 73,
    kBluetoothHCICommandLEReadPeriodicAdvertiserListSize = 74,
    kBluetoothHCICommandLEReadTransmitPower = 75,
    kBluetoothHCICommandLEReadRFPathCompensation = 76,
    kBluetoothHCICommandLEWriteRFPathCompensation = 77,
    kBluetoothHCICommandLESetPrivacyMode = 78,
    kBluetoothHCICommandGroupLogoTesting = 62,
    kBluetoothHCICommandGroupVendorSpecific = 63,
    kBluetoothHCICommandGroupMax = 64,
    kBluetoothHCICommandMax = 1023
};
typedef uint8_t BluetoothHCIQoSFlags;
typedef uint8_t BluetoothHCIParamByteCount;
typedef uint16_t BluetoothHCIACLDataByteCount;
typedef uint8_t BluetoothHCISCODataByteCount;
typedef uint8_t BluetoothHCIInquiryLength;
typedef uint8_t BluetoothHCIResponseCount;
typedef uint8_t BluetoothHCICountryCode;
typedef uint16_t BluetoothHCIModeInterval;
typedef uint16_t BluetoothHCISniffAttemptCount;
typedef uint16_t BluetoothHCISniffTimeout;
typedef uint16_t BluetoothHCIParkModeBeaconInterval;
typedef uint8_t BluetoothMaxSlots;
typedef uint16_t BluetoothManufacturerName;
typedef uint8_t BluetoothLMPVersion;
typedef uint16_t BluetoothLMPSubversion;
typedef uint8_t BluetoothHCIConnectionMode;

enum BluetoothHCIConnectionModes {
    kConnectionActiveMode = 0,
    kConnectionHoldMode = 1,
    kConnectionSniffMode = 2,
    kConnectionParkMode = 3,
    kConnectionModeReservedForFutureUse = 4
};
struct BluetoothHCISupportedCommands;
typedef struct BluetoothHCISupportedCommands BluetoothHCISupportedCommands;

struct BluetoothHCISupportedCommands {
    uint8_t data[64];
};
struct BluetoothHCISupportedFeatures;
typedef struct BluetoothHCISupportedFeatures BluetoothHCISupportedFeatures;

struct BluetoothHCISupportedFeatures {
    uint8_t data[8];
};
typedef struct BluetoothHCISupportedFeatures BluetoothHCILESupportedFeatures;
typedef struct BluetoothHCISupportedFeatures BluetoothHCILEUsedFeatures;
typedef uint8_t BluetoothHCIPageNumber;
struct BluetoothHCIExtendedFeaturesInfo;
typedef struct BluetoothHCIExtendedFeaturesInfo BluetoothHCIExtendedFeaturesInfo;

struct BluetoothHCIExtendedFeaturesInfo {
    BluetoothHCIPageNumber page;
    BluetoothHCIPageNumber maxPage;
    uint8_t data[8];
};

enum BluetoothLEFeatureBits {
    kBluetoothLEFeatureLEEncryption = (1 << 0L),
    kBluetoothLEFeatureConnectionParamsRequestProcedure = (1 << 1L),
    kBluetoothLEFeatureExtendedRejectIndication = (1 << 2L),
    kBluetoothLEFeaturePeripheralInitiatedFeaturesExchange = (1 << 3L),
    kBluetoothLEFeatureLEPing = (1 << 4L),
    kBluetoothLEFeatureLEDataPacketLengthExtension = (1 << 5L),
    kBluetoothLEFeatureLLPrivacy = (1 << 6L),
    kBluetoothLEFeatureExtendedScannerFilterPolicies = (1 << 7L),
    kBluetoothLEFeatureSlaveInitiatedFeaturesExchange __attribute__((deprecated("No longer supported."))) = kBluetoothLEFeaturePeripheralInitiatedFeaturesExchange
};

enum BluetoothFeatureBits {
    kBluetoothFeatureThreeSlotPackets = (1 << 0L),
    kBluetoothFeatureFiveSlotPackets = (1 << 1L),
    kBluetoothFeatureEncryption = (1 << 2L),
    kBluetoothFeatureSlotOffset = (1 << 3L),
    kBluetoothFeatureTimingAccuracy = (1 << 4L),
    kBluetoothFeatureSwitchRoles = (1 << 5L),
    kBluetoothFeatureHoldMode = (1 << 6L),
    kBluetoothFeatureSniffMode = (1 << 7L),
    kBluetoothFeatureParkMode = (1 << 0L),
    kBluetoothFeatureRSSI = (1 << 1L),
    kBluetoothFeaturePowerControlRequests = (1 << 1L),
    kBluetoothFeatureChannelQuality = (1 << 2L),
    kBluetoothFeatureSCOLink = (1 << 3L),
    kBluetoothFeatureHV2Packets = (1 << 4L),
    kBluetoothFeatureHV3Packets = (1 << 5L),
    kBluetoothFeatureULawLog = (1 << 6L),
    kBluetoothFeatureALawLog = (1 << 7L),
    kBluetoothFeatureCVSD = (1 << 0L),
    kBluetoothFeaturePagingScheme = (1 << 1L),
    kBluetoothFeaturePowerControl = (1 << 2L),
    kBluetoothFeatureTransparentSCOData = (1 << 3L),
    kBluetoothFeatureFlowControlLagBit0 = (1 << 4L),
    kBluetoothFeatureFlowControlLagBit1 = (1 << 5L),
    kBluetoothFeatureFlowControlLagBit2 = (1 << 6L),
    kBluetoothFeatureBroadcastEncryption = (1 << 7L),
    kBluetoothFeatureScatterMode = (1 << 0L),
    kBluetoothFeatureEnhancedDataRateACL2MbpsMode = (1 << 1L),
    kBluetoothFeatureEnhancedDataRateACL3MbpsMode = (1 << 2L),
    kBluetoothFeatureEnhancedInquiryScan = (1 << 3L),
    kBluetoothFeatureInterlacedInquiryScan = (1 << 4L),
    kBluetoothFeatureInterlacedPageScan = (1 << 5L),
    kBluetoothFeatureRSSIWithInquiryResult = (1 << 6L),
    kBluetoothFeatureExtendedSCOLink = (1 << 7L),
    kBluetoothFeatureEV4Packets = (1 << 0L),
    kBluetoothFeatureEV5Packets = (1 << 1L),
    kBluetoothFeatureAbsenceMasks = (1 << 2L),
    kBluetoothFeatureAFHCapablePeripheral = (1 << 3L),
    kBluetoothFeatureAFHClassificationPeripheral = (1 << 4L),
    kBluetoothFeatureAliasAuhentication = (1 << 5L),
    kBluetoothFeatureLESupportedController = (1 << 6L),
    kBluetoothFeature3SlotEnhancedDataRateACLPackets = (1 << 7L),
    kBluetoothFeatureAFHCapableSlave __attribute__((deprecated("No longer supported."))) = kBluetoothFeatureAFHCapablePeripheral,
    kBluetoothFeatureAFHClassificationSlave __attribute__((deprecated("No longer supported."))) = kBluetoothFeatureAFHClassificationPeripheral,
    kBluetoothFeature5SlotEnhancedDataRateACLPackets = (1 << 0L),
    kBluetoothFeatureSniffSubrating = (1 << 1L),
    kBluetoothFeaturePauseEncryption = (1 << 2L),
    kBluetoothFeatureAFHCapableMaster = (1 << 3L),
    kBluetoothFeatureAFHClassificationMaster = (1 << 4L),
    kBluetoothFeatureEnhancedDataRateeSCO2MbpsMode = (1 << 5L),
    kBluetoothFeatureEnhancedDataRateeSCO3MbpsMode = (1 << 6L),
    kBluetoothFeature3SlotEnhancedDataRateeSCOPackets = (1 << 7L),
    kBluetoothFeatureExtendedInquiryResponse = (1 << 0L),
    kBluetoothFeatureSecureSimplePairing = (1 << 3L),
    kBluetoothFeatureEncapsulatedPDU = (1 << 4L),
    kBluetoothFeatureErroneousDataReporting = (1 << 5L),
    kBluetoothFeatureNonFlushablePacketBoundaryFlag = (1 << 6L),
    kBluetoothFeatureLinkSupervisionTimeoutChangedEvent = (1 << 0L),
    kBluetoothFeatureInquiryTransmissionPowerLevel = (1 << 1L),
    kBluetoothFeatureExtendedFeatures = (1 << 7L),
    kBluetoothExtendedFeatureSimpleSecurePairingHostMode = (1 << 0L),
    kBluetoothExtendedFeatureLESupportedHostMode = (1 << 1L),
    kBluetoothExtendedFeatureLEAndBREDRToSameDeviceHostMode = (1 << 2L),
    KBluetoothExtendedFeatureSecureConnectionsHostMode = (1 << 3L),
    kBluetoothExtendedFeatureSecureConnectionsControllerSupport = (1 << 0L),
    kBluetoothExtendedFeaturePing = (1 << 1L),
    kBluetoothExtendedFeatureReserved = (1 << 2L),
    kBluetoothExtendedFeatureTrainNudging = (1 << 3L),
    kBluetoothExtendedFeatureSlotAvailabilityMask = (1 << 4L)
};
struct BluetoothEventFilterCondition;
typedef struct BluetoothEventFilterCondition BluetoothEventFilterCondition;

struct BluetoothEventFilterCondition {
    uint8_t data[7];
};
typedef uint16_t BluetoothHCIFailedContactCount;
struct BluetoothHCIFailedContactInfo;
typedef struct BluetoothHCIFailedContactInfo BluetoothHCIFailedContactInfo;

struct BluetoothHCIFailedContactInfo {
    BluetoothHCIFailedContactCount count;
    BluetoothConnectionHandle handle;
};
typedef SInt8 BluetoothHCIRSSIValue;
struct BluetoothHCIRSSIInfo;
typedef struct BluetoothHCIRSSIInfo BluetoothHCIRSSIInfo;

struct BluetoothHCIRSSIInfo {
    BluetoothConnectionHandle handle;
    BluetoothHCIRSSIValue RSSIValue;
};
typedef uint8_t BluetoothHCILinkQuality;
struct BluetoothHCILinkQualityInfo;
typedef struct BluetoothHCILinkQualityInfo BluetoothHCILinkQualityInfo;

struct BluetoothHCILinkQualityInfo {
    BluetoothConnectionHandle handle;
    BluetoothHCILinkQuality qualityValue;
};
typedef uint8_t BluetoothHCIEncryptionKeySize;
struct BluetoothHCIEncryptionKeySizeInfo;
typedef struct BluetoothHCIEncryptionKeySizeInfo BluetoothHCIEncryptionKeySizeInfo;

struct BluetoothHCIEncryptionKeySizeInfo {
    BluetoothConnectionHandle handle;
    BluetoothHCIEncryptionKeySize keySize;
};
typedef uint8_t BluetoothHCIRole;
struct BluetoothHCIRoleInfo;
typedef struct BluetoothHCIRoleInfo BluetoothHCIRoleInfo;

struct BluetoothHCIRoleInfo {
    uint8_t role;
    BluetoothConnectionHandle handle;
};

enum BluetoothHCIRoles {
    kBluetoothHCICentralRole = 0,
    kBluetoothHCIPeripheralRole = 1,
    kBluetoothHCIMasterRole __attribute__((deprecated("No longer supported."))) = kBluetoothHCICentralRole,
    kBluetoothHCISlaveRole __attribute__((deprecated("No longer supported."))) = kBluetoothHCIPeripheralRole
};
typedef uint16_t BluetoothHCILinkPolicySettings;

enum BluetoothHCILinkPolicySettingsValues {
    kDisableAllLMModes = 0,
    kEnableCentralPeripheralSwitch = 1,
    kEnableHoldMode = 2,
    kEnableSniffMode = 4,
    kEnableParkMode = 8,
    kReservedForFutureUse = 16,
    kEnableMasterSlaveSwitch __attribute__((deprecated("No longer supported."))) = kEnableCentralPeripheralSwitch
};
struct BluetoothHCILinkPolicySettingsInfo;
typedef struct BluetoothHCILinkPolicySettingsInfo BluetoothHCILinkPolicySettingsInfo;

struct BluetoothHCILinkPolicySettingsInfo {
    BluetoothHCILinkPolicySettings settings;
    BluetoothConnectionHandle handle;
};
struct BluetoothHCIQualityOfServiceSetupParams;
typedef struct BluetoothHCIQualityOfServiceSetupParams BluetoothHCIQualityOfServiceSetupParams;

struct BluetoothHCIQualityOfServiceSetupParams {
    uint8_t flags;
    uint8_t serviceType;
    uint32_t tokenRate;
    uint32_t peakBandwidth;
    uint32_t latency;
    uint32_t delayVariation;
};
struct BluetoothHCISetupSynchronousConnectionParams;
typedef struct BluetoothHCISetupSynchronousConnectionParams BluetoothHCISetupSynchronousConnectionParams;

struct BluetoothHCISetupSynchronousConnectionParams {
    uint32_t transmitBandwidth;
    uint32_t receiveBandwidth;
    uint16_t maxLatency;
    uint16_t voiceSetting;
    uint8_t retransmissionEffort;
    uint16_t packetType;
};
struct BluetoothHCIAcceptSynchronousConnectionRequestParams;
typedef struct BluetoothHCIAcceptSynchronousConnectionRequestParams BluetoothHCIAcceptSynchronousConnectionRequestParams;

struct BluetoothHCIAcceptSynchronousConnectionRequestParams {
    uint32_t transmitBandwidth;
    uint32_t receiveBandwidth;
    uint16_t maxLatency;
    uint16_t contentFormat;
    uint8_t retransmissionEffort;
    uint16_t packetType;
};
struct BluetoothHCIEnhancedSetupSynchronousConnectionParams;
typedef struct BluetoothHCIEnhancedSetupSynchronousConnectionParams BluetoothHCIEnhancedSetupSynchronousConnectionParams;

struct BluetoothHCIEnhancedSetupSynchronousConnectionParams {
    uint32_t transmitBandwidth;
    uint32_t receiveBandwidth;
    uint64_t transmitCodingFormat;
    uint64_t receiveCodingFormat;
    uint16_t transmitCodecFrameSize;
    uint16_t receiveCodecFrameSize;
    uint32_t inputBandwidth;
    uint32_t outputBandwidth;
    uint64_t inputCodingFormat;
    uint64_t outputCodingFormat;
    uint16_t inputCodedDataSize;
    uint16_t outputCodedDataSize;
    uint8_t inputPCMDataFormat;
    uint8_t outputPCMDataFormat;
    uint8_t inputPCMSamplePayloadMSBPosition;
    uint8_t outputPCMSamplePayloadMSBPosition;
    uint8_t inputDataPath;
    uint8_t outputDataPath;
    uint8_t inputTransportUnitSize;
    uint8_t outputTransportUnitSize;
    uint16_t maxLatency;
    uint16_t packetType;
    uint8_t retransmissionEffort;
};
struct BluetoothHCIEnhancedAcceptSynchronousConnectionRequestParams;
typedef struct BluetoothHCIEnhancedAcceptSynchronousConnectionRequestParams BluetoothHCIEnhancedAcceptSynchronousConnectionRequestParams;

struct BluetoothHCIEnhancedAcceptSynchronousConnectionRequestParams {
    uint32_t transmitBandwidth;
    uint32_t receiveBandwidth;
    uint64_t transmitCodingFormat;
    uint64_t receiveCodingFormat;
    uint16_t transmitCodecFrameSize;
    uint16_t receiveCodecFrameSize;
    uint32_t inputBandwidth;
    uint32_t outputBandwidth;
    uint64_t inputCodingFormat;
    uint64_t outputCodingFormat;
    uint16_t inputCodedDataSize;
    uint16_t outputCodedDataSize;
    uint8_t inputPCMDataFormat;
    uint8_t outputPCMDataFormat;
    uint8_t inputPCMSamplePayloadMSBPosition;
    uint8_t outputPCMSamplePayloadMSBPosition;
    uint8_t inputDataPath;
    uint8_t outputDataPath;
    uint8_t inputTransportUnitSize;
    uint8_t outputTransportUnitSize;
    uint16_t maxLatency;
    uint16_t packetType;
    uint8_t retransmissionEffort;
};
typedef uint8_t BluetoothHCILoopbackMode;

enum {
    kBluetoothHCILoopbackModeOff = 0,
    kBluetoothHCILoopbackModeLocal = 1,
    kBluetoothHCILoopbackModeRemote = 2
};
struct BluetoothReadClockInfo;
typedef struct BluetoothReadClockInfo BluetoothReadClockInfo;

struct BluetoothReadClockInfo {
    BluetoothConnectionHandle handle;
    uint32_t clock;
    uint16_t accuracy;
};
struct BluetoothHCIEventFlowSpecificationData;
typedef struct BluetoothHCIEventFlowSpecificationData BluetoothHCIEventFlowSpecificationData;

struct BluetoothHCIEventFlowSpecificationData {
    BluetoothConnectionHandle connectionHandle;
    uint8_t flags;
    uint8_t flowDirection;
    uint8_t serviceType;
    uint32_t tokenRate;
    uint32_t tokenBucketSize;
    uint32_t peakBandwidth;
    uint32_t accessLatency;
};
typedef uint32_t BluetoothHCIOperationID;
typedef uint32_t BluetoothHCIEventID;
typedef uint32_t BluetoothHCIDataID;
typedef uint32_t BluetoothHCISignalID;
typedef uint32_t BluetoothHCITransportID;
typedef uint32_t BluetoothHCITransportCommandID;
typedef uint32_t BluetoothHCIRequestID;
struct BluetoothHCIVersionInfo;
typedef struct BluetoothHCIVersionInfo BluetoothHCIVersionInfo;

struct BluetoothHCIVersionInfo {
    BluetoothManufacturerName manufacturerName;
    BluetoothLMPVersion lmpVersion;
    BluetoothLMPSubversion lmpSubVersion;
    uint8_t hciVersion;
    uint16_t hciRevision;
};
struct BluetoothHCIBufferSize;
typedef struct BluetoothHCIBufferSize BluetoothHCIBufferSize;

struct BluetoothHCIBufferSize {
    uint16_t ACLDataPacketLength;
    uint8_t SCODataPacketLength;
    uint16_t totalNumACLDataPackets;
    uint16_t totalNumSCODataPackets;
};
struct BluetoothHCILEBufferSize;
typedef struct BluetoothHCILEBufferSize BluetoothHCILEBufferSize;

struct BluetoothHCILEBufferSize {
    uint16_t ACLDataPacketLength;
    uint8_t totalNumACLDataPackets;
};
typedef uint16_t BluetoothHCIConnectionAcceptTimeout;
typedef uint16_t BluetoothHCIPageTimeout;

enum BluetoothHCITimeoutValues {
    kDefaultPageTimeout = 10000
};
typedef uint16_t BluetoothHCINumLinkKeysDeleted;
typedef uint8_t BluetoothHCINumLinkKeysToWrite;
typedef uint8_t BluetoothHCIDeleteStoredLinkKeyFlag;

enum BluetoothHCIDeleteStoredLinkKeyFlags {
    kDeleteKeyForSpecifiedDeviceOnly = 0,
    kDeleteAllStoredLinkKeys = 1
};
typedef uint8_t BluetoothHCIReadStoredLinkKeysFlag;

enum BluetoothHCIReadStoredLinkKeysFlags {
    kReturnLinkKeyForSpecifiedDeviceOnly = 0,
    kReadAllStoredLinkKeys = 1
};
struct BluetoothHCIStoredLinkKeysInfo;
typedef struct BluetoothHCIStoredLinkKeysInfo BluetoothHCIStoredLinkKeysInfo;

struct BluetoothHCIStoredLinkKeysInfo {
    uint16_t numLinkKeysRead;
    uint16_t maxNumLinkKeysAllowedInDevice;
};
typedef uint8_t BluetoothHCIPageScanMode;

enum BluetoothHCIPageScanModes {
    kMandatoryPageScanMode = 0,
    kOptionalPageScanMode1 = 1,
    kOptionalPageScanMode2 = 2,
    kOptionalPageScanMode3 = 3
};
typedef uint8_t BluetoothHCIPageScanPeriodMode;

enum BluetoothHCIPageScanPeriodModes {
    kP0Mode = 0,
    kP1Mode = 1,
    kP2Mode = 2
};
typedef uint8_t BluetoothHCIPageScanEnableState;

enum BluetoothHCIPageScanEnableStates {
    kNoScansEnabled = 0,
    kInquiryScanEnabledPageScanDisabled = 1,
    kInquiryScanDisabledPageScanEnabled = 2,
    kInquiryScanEnabledPageScanEnabled = 3
};
struct BluetoothHCIScanActivity;
typedef struct BluetoothHCIScanActivity BluetoothHCIScanActivity;

struct BluetoothHCIScanActivity {
    uint16_t scanInterval;
    uint16_t scanWindow;
};
struct BluetoothHCIInquiryAccessCode;
typedef struct BluetoothHCIInquiryAccessCode BluetoothHCIInquiryAccessCode;

struct BluetoothHCIInquiryAccessCode {
    uint8_t data[3];
};
typedef uint8_t BluetoothHCIInquiryAccessCodeCount;
struct BluetoothHCICurrentInquiryAccessCodes;
typedef struct BluetoothHCICurrentInquiryAccessCodes BluetoothHCICurrentInquiryAccessCodes;

struct BluetoothHCICurrentInquiryAccessCodes {
    BluetoothHCIInquiryAccessCodeCount count;
    BluetoothHCIInquiryAccessCode *codes;
};

enum {
    kMaximumNumberOfInquiryAccessCodes = 64
};
struct BluetoothHCICurrentInquiryAccessCodesForWrite;
typedef struct BluetoothHCICurrentInquiryAccessCodesForWrite BluetoothHCICurrentInquiryAccessCodesForWrite;

struct BluetoothHCICurrentInquiryAccessCodesForWrite {
    BluetoothHCIInquiryAccessCodeCount count;
    uint8_t codes[192];
};
struct BluetoothHCILinkSupervisionTimeout;
typedef struct BluetoothHCILinkSupervisionTimeout BluetoothHCILinkSupervisionTimeout;

struct BluetoothHCILinkSupervisionTimeout {
    BluetoothConnectionHandle handle;
    uint16_t timeout;
};
typedef uint8_t BluetoothHCIFlowControlState;

enum BluetoothHCISCOFlowControlStates {
    kSCOFlowControlDisabled = 0,
    kSCOFlowControlEnabled = 1
};

enum BluetoothHCIGeneralFlowControlStates {
    kHostControllerToHostFlowControlOff = 0,
    kHCIACLDataPacketsOnHCISCODataPacketsOff = 1,
    kHCIACLDataPacketsOffHCISCODataPacketsOn = 2,
    kHCIACLDataPacketsOnHCISCODataPacketsOn = 3
};
typedef SInt8 BluetoothHCITransmitPowerLevel;
typedef uint8_t BluetoothHCITransmitPowerLevelType;

enum BluetoothHCITransmitReadPowerLevelTypes {
    kReadCurrentTransmitPowerLevel = 0,
    kReadMaximumTransmitPowerLevel = 1
};
typedef uint8_t BluetoothHCIAFHChannelAssessmentMode;

enum BluetoothHCIAFHChannelAssessmentModes {
    kAFHChannelAssessmentModeDisabled = 0,
    kAFHChannelAssessmentModeEnabled = 1
};
struct BluetoothHCITransmitPowerLevelInfo;
typedef struct BluetoothHCITransmitPowerLevelInfo BluetoothHCITransmitPowerLevelInfo;

struct BluetoothHCITransmitPowerLevelInfo {
    BluetoothConnectionHandle handle;
    BluetoothHCITransmitPowerLevel level;
};
typedef uint8_t BluetoothHCINumBroadcastRetransmissions;
typedef uint8_t BluetoothHCIHoldModeActivity;

enum BluetoothHCIHoldModeActivityStates {
    kMaintainCurrentPowerState = 0,
    kSuspendPageScan = 1,
    kSuspendInquiryScan = 2,
    kSuspendPeriodicInquiries = 3
};
typedef uint8_t BluetoothHCIAuthenticationEnable;

enum BluetoothHCIAuthentionEnableModes {
    kAuthenticationDisabled = 0,
    kAuthenticationEnabled = 1
};
typedef uint8_t BluetoothHCIEncryptionMode;

enum BluetoothHCIEncryptionModes {
    kEncryptionDisabled = 0,
    kEncryptionOnlyForPointToPointPackets = 1,
    kEncryptionForBothPointToPointAndBroadcastPackets = 2
};
typedef uint16_t BluetoothHCIAutomaticFlushTimeout;
struct BluetoothHCIAutomaticFlushTimeoutInfo;
typedef struct BluetoothHCIAutomaticFlushTimeoutInfo BluetoothHCIAutomaticFlushTimeoutInfo;

struct BluetoothHCIAutomaticFlushTimeoutInfo {
    BluetoothConnectionHandle handle;
    BluetoothHCIAutomaticFlushTimeout timeout;
};

#define kInfoStringMaxLength 35

struct BluetoothTransportInfo;
typedef struct BluetoothTransportInfo BluetoothTransportInfo;
typedef BluetoothTransportInfo *BluetoothTransportInfoPtr;

struct BluetoothTransportInfo {
    uint32_t productID;
    uint32_t vendorID;
    uint32_t type;
    char productName[35];
    char vendorName[35];
    uint64_t totalDataBytesSent;
    uint64_t totalSCOBytesSent;
    uint64_t totalDataBytesReceived;
    uint64_t totalSCOBytesReceived;
};

enum BluetoothTransportTypes {
    kBluetoothTransportTypeUSB = 1,
    kBluetoothTransportTypePCCard = 2,
    kBluetoothTransportTypePCICard = 3,
    kBluetoothTransportTypeUART = 4,
    kBluetoothTransportTypePCIe = 5
};
struct BluetoothHCIInquiryResult;
typedef struct BluetoothHCIInquiryResult BluetoothHCIInquiryResult;

struct BluetoothHCIInquiryResult {
    BluetoothDeviceAddress deviceAddress;
    BluetoothPageScanRepetitionMode pageScanRepetitionMode;
    BluetoothHCIPageScanPeriodMode pageScanPeriodMode;
    BluetoothHCIPageScanMode pageScanMode;
    BluetoothClassOfDevice classOfDevice;
    BluetoothClockOffset clockOffset;
};

#define kBluetoothHCIInquiryResultsMaxResults 50

struct BluetoothHCIInquiryResults;
typedef struct BluetoothHCIInquiryResults BluetoothHCIInquiryResults;

struct BluetoothHCIInquiryResults {
    BluetoothHCIInquiryResult results[50];
    IOItemCount count;
};
struct BluetoothHCIInquiryWithRSSIResult;
typedef struct BluetoothHCIInquiryWithRSSIResult BluetoothHCIInquiryWithRSSIResult;

struct BluetoothHCIInquiryWithRSSIResult {
    BluetoothDeviceAddress deviceAddress;
    BluetoothPageScanRepetitionMode pageScanRepetitionMode;
    uint8_t reserved;
    BluetoothClassOfDevice classOfDevice;
    BluetoothClockOffset clockOffset;
    BluetoothHCIRSSIValue RSSIValue;
};
struct BluetoothHCIInquiryWithRSSIResults;
typedef struct BluetoothHCIInquiryWithRSSIResults BluetoothHCIInquiryWithRSSIResults;

struct BluetoothHCIInquiryWithRSSIResults {
    BluetoothHCIInquiryWithRSSIResult results[50];
    IOItemCount count;
};
typedef uint8_t BluetoothHCIFECRequired;

enum BluetoothHCIFECRequiredValues {
    kBluetoothHCIFECRequired = 0,
    kBluetoothHCIFECNotRequired = 1
};
typedef uint8_t BluetoothHCIInquiryMode;

enum BluetoothHCIInquiryModes {
    kBluetoothHCIInquiryModeResultFormatStandard = 0,
    kBluetoothHCIInquiryModeResultFormatWithRSSI = 1,
    kBluetoothHCIInquiryModeResultFormatWithRSSIOrExtendedInquiryResultFormat = 2
};
typedef uint8_t BluetoothHCIInquiryScanType;

enum BluetoothHCIInquiryScanTypes {
    kBluetoothHCIInquiryScanTypeStandard = 0,
    kBluetoothHCIInquiryScanTypeInterlaced = 1,
    kBluetoothHCIInquiryScanTypeReservedStart = 2,
    kBluetoothHCIInquiryScanTypeReservedEnd = 255
};
typedef uint8_t BluetoothHCIExtendedInquiryResponseDataType;
struct BluetoothHCIExtendedInquiryResponse;
typedef struct BluetoothHCIExtendedInquiryResponse BluetoothHCIExtendedInquiryResponse;

struct BluetoothHCIExtendedInquiryResponse {
    uint8_t data[240];
};
struct BluetoothHCIReadExtendedInquiryResponseResults;
typedef struct BluetoothHCIReadExtendedInquiryResponseResults BluetoothHCIReadExtendedInquiryResponseResults;

struct BluetoothHCIReadExtendedInquiryResponseResults {
    BluetoothHCIFECRequired outFECRequired;
    BluetoothHCIExtendedInquiryResponse extendedInquiryResponse;
};
struct BluetoothHCIExtendedInquiryResult;
typedef struct BluetoothHCIExtendedInquiryResult BluetoothHCIExtendedInquiryResult;

struct BluetoothHCIExtendedInquiryResult {
    uint8_t numberOfReponses;
    BluetoothDeviceAddress deviceAddress;
    BluetoothPageScanRepetitionMode pageScanRepetitionMode;
    uint8_t reserved;
    BluetoothClassOfDevice classOfDevice;
    BluetoothClockOffset clockOffset;
    BluetoothHCIRSSIValue RSSIValue;
    BluetoothHCIExtendedInquiryResponse extendedInquiryResponse;
};
struct BluetoothHCIReadLMPHandleResults;
typedef struct BluetoothHCIReadLMPHandleResults BluetoothHCIReadLMPHandleResults;

struct BluetoothHCIReadLMPHandleResults {
    BluetoothConnectionHandle handle;
    BluetoothLMPHandle lmp_handle;
    uint32_t reserved;
};
typedef uint8_t BluetoothHCISimplePairingMode;

enum BluetoothHCISimplePairingModes {
    kBluetoothHCISimplePairingModeNotSet = 0,
    kBluetoothHCISimplePairingModeEnabled = 1
};
typedef uint8_t BluetoothSimplePairingDebugMode;

enum BluetoothSimplePairingDebugModes {
    kBluetoothHCISimplePairingDebugModeDisabled = 0,
    kBluetoothHCISimplePairingDebugModeEnabled = 1
};
struct BluetoothHCISimplePairingOOBData;
typedef struct BluetoothHCISimplePairingOOBData BluetoothHCISimplePairingOOBData;

struct BluetoothHCISimplePairingOOBData {
    uint8_t data[16];
};
struct BluetoothHCIReadLocalOOBDataResults;
typedef struct BluetoothHCIReadLocalOOBDataResults BluetoothHCIReadLocalOOBDataResults;

struct BluetoothHCIReadLocalOOBDataResults {
    BluetoothHCISimplePairingOOBData hash;
    BluetoothHCISimplePairingOOBData randomizer;
};
typedef uint8_t BluetoothIOCapability;

enum BluetoothIOCapabilities {
    kBluetoothCapabilityTypeDisplayOnly = 0,
    kBluetoothCapabilityTypeDisplayYesNo = 1,
    kBluetoothCapabilityTypeKeyboardOnly = 2,
    kBluetoothCapabilityTypeNoInputNoOutput = 3
};
typedef uint8_t BluetoothOOBDataPresence;

enum BluetoothOOBDataPresenceValues {
    kBluetoothOOBAuthenticationDataNotPresent = 0,
    kBluetoothOOBAuthenticationDataFromRemoteDevicePresent = 1
};
typedef uint8_t BluetoothAuthenticationRequirements;

enum BluetoothAuthenticationRequirementsValues {
    kBluetoothAuthenticationRequirementsMITMProtectionNotRequired = 0,
    kBluetoothAuthenticationRequirementsMITMProtectionRequired = 1,
    kBluetoothAuthenticationRequirementsMITMProtectionNotRequiredNoBonding = 0,
    kBluetoothAuthenticationRequirementsMITMProtectionRequiredNoBonding = 1,
    kBluetoothAuthenticationRequirementsMITMProtectionNotRequiredDedicatedBonding = 2,
    kBluetoothAuthenticationRequirementsMITMProtectionRequiredDedicatedBonding = 3,
    kBluetoothAuthenticationRequirementsMITMProtectionNotRequiredGeneralBonding = 4,
    kBluetoothAuthenticationRequirementsMITMProtectionRequiredGeneralBonding = 5
};
struct BluetoothIOCapabilityResponse;
typedef struct BluetoothIOCapabilityResponse BluetoothIOCapabilityResponse;

struct BluetoothIOCapabilityResponse {
    BluetoothDeviceAddress deviceAddress;
    BluetoothIOCapability ioCapability;
    BluetoothOOBDataPresence OOBDataPresence;
    BluetoothAuthenticationRequirements authenticationRequirements;
};
typedef uint32_t BluetoothPasskey;
struct BluetoothUserPasskeyNotification;
typedef struct BluetoothUserPasskeyNotification BluetoothUserPasskeyNotification;

struct BluetoothUserPasskeyNotification {
    BluetoothDeviceAddress deviceAddress;
    BluetoothPasskey passkey;
};
typedef uint8_t BluetoothKeypressNotificationType;

enum BluetoothKeypressNotificationTypes {
    kBluetoothKeypressNotificationTypePasskeyEntryStarted = 0,
    kBluetoothKeypressNotificationTypePasskeyDigitEntered = 1,
    kBluetoothKeypressNotificationTypePasskeyDigitErased = 2,
    kBluetoothKeypressNotificationTypePasskeyCleared = 3,
    kBluetoothKeypressNotificationTypePasskeyEntryCompleted = 4
};
struct BluetoothKeypressNotification;
typedef struct BluetoothKeypressNotification BluetoothKeypressNotification;

struct BluetoothKeypressNotification {
    BluetoothDeviceAddress deviceAddress;
    BluetoothKeypressNotificationType notificationType;
};
struct BluetoothRemoteHostSupportedFeaturesNotification;
typedef struct BluetoothRemoteHostSupportedFeaturesNotification BluetoothRemoteHostSupportedFeaturesNotification;

struct BluetoothRemoteHostSupportedFeaturesNotification {
    BluetoothDeviceAddress deviceAddress;
    BluetoothHCISupportedFeatures hostSupportedFeatures;
};
typedef SInt8 TransmissionPower;
struct BluetoothAFHHostChannelClassification;
typedef struct BluetoothAFHHostChannelClassification BluetoothAFHHostChannelClassification;

struct BluetoothAFHHostChannelClassification {
    uint8_t data[10];
};
typedef uint8_t BluetoothAFHMode;
struct BluetoothAFHResults;
typedef struct BluetoothAFHResults BluetoothAFHResults;

struct BluetoothAFHResults {
    BluetoothConnectionHandle handle;
    BluetoothAFHMode mode;
    uint8_t afhMap[10];
};
typedef uint32_t BluetoothNumericValue;
struct BluetoothUserConfirmationRequest;
typedef struct BluetoothUserConfirmationRequest BluetoothUserConfirmationRequest;

struct BluetoothUserConfirmationRequest {
    BluetoothDeviceAddress deviceAddress;
    BluetoothNumericValue numericValue;
};
struct BluetoothHCIEventSimplePairingCompleteResults;
typedef struct BluetoothHCIEventSimplePairingCompleteResults BluetoothHCIEventSimplePairingCompleteResults;

struct BluetoothHCIEventSimplePairingCompleteResults {
    BluetoothDeviceAddress deviceAddress;
};

enum {
    kBluetoothHCICommandPacketHeaderSize = 3,
    kBluetoothHCICommandPacketMaxDataSize = 255,
    kBluetoothHCIMaxCommandPacketSize = kBluetoothHCICommandPacketHeaderSize + kBluetoothHCICommandPacketMaxDataSize,
    kBluetoothHCIEventPacketHeaderSize = 2,
    kBluetoothHCIEventPacketMaxDataSize = 255,
    kBluetoothHCIMaxEventPacketSize = kBluetoothHCIEventPacketHeaderSize + kBluetoothHCIEventPacketMaxDataSize,
    kBluetoothHCIDataPacketHeaderSize = 4,
    kBluetoothHCIDataPacketMaxDataSize = 65535,
    kBluetoothHCIMaxDataPacketSize = kBluetoothHCIDataPacketHeaderSize + kBluetoothHCIDataPacketMaxDataSize
};
typedef uint8_t BluetoothHCIEventCode;
typedef uint8_t BluetoothLinkType;

enum BluetoothLinkTypes {
    kBluetoothSCOConnection = 0,
    kBluetoothACLConnection = 1,
    kBluetoothESCOConnection = 2,
    kBluetoothLinkTypeNone = 255
};
typedef uint16_t BluetoothHCIContentFormat;
typedef uint16_t BluetoothHCIVoiceSetting;

enum {
    kBluetoothVoiceSettingInputCodingMask = 768,
    kBluetoothVoiceSettingInputCodingLinearInputCoding = 0,
    kBluetoothVoiceSettingInputCodingULawInputCoding = 256,
    kBluetoothVoiceSettingInputCodingALawInputCoding = 512
};

enum {
    kBluetoothVoiceSettingInputDataFormatMask = 192,
    kBluetoothVoiceSettingInputDataFormat1sComplement = 0,
    kBluetoothVoiceSettingInputDataFormat2sComplement = 64,
    kBluetoothVoiceSettingInputDataFormatSignMagnitude = 128,
    kBluetoothVoiceSettingInputDataFormatUnsigned = 192
};

enum {
    kBluetoothVoiceSettingInputSampleSizeMask = 32,
    kBluetoothVoiceSettingInputSampleSize8Bit = 0,
    kBluetoothVoiceSettingInputSampleSize16Bit = 32
};

enum {
    kBluetoothVoiceSettingPCMBitPositionMask = 28
};

enum {
    kBluetoothVoiceSettingAirCodingFormatMask = 3,
    kBluetoothVoiceSettingAirCodingFormatCVSD = 0,
    kBluetoothVoiceSettingAirCodingFormatULaw = 1,
    kBluetoothVoiceSettingAirCodingFormatALaw = 2,
    kBluetoothVoiceSettingAirCodingFormatTransparentData = 3
};
typedef uint8_t BluetoothHCISupportedIAC;
typedef uint32_t BluetoothHCITransmitBandwidth;
typedef uint32_t BluetoothHCIReceiveBandwidth;
typedef uint64_t BluetoothHCITransmitCodingFormat;
typedef uint64_t BluetoothHCIReceiveCodingFormat;
typedef uint16_t BluetoothHCITransmitCodecFrameSize;
typedef uint16_t BluetoothHCIReceiveCodecFrameSize;
typedef uint32_t BluetoothHCIInputBandwidth;
typedef uint32_t BluetoothHCIOutputBandwidth;
typedef uint64_t BluetoothHCIInputCodingFormat;
typedef uint64_t BluetoothHCIOutputCodingFormat;
typedef uint16_t BluetoothHCIInputCodedDataSize;
typedef uint16_t BluetoothHCIOutputCodedDataSize;
typedef uint8_t BluetoothHCIInputPCMDataFormat;
typedef uint8_t BluetoothHCIOutputPCMDataFormat;
typedef uint8_t BluetoothHCIInputPCMSamplePayloadMSBPosition;
typedef uint8_t BluetoothHCIOutputPCMSamplePayloadMSBPosition;
typedef uint8_t BluetoothHCIInputDataPath;
typedef uint8_t BluetoothHCIOutputDataPath;
typedef uint8_t BluetoothHCIInputTransportUnitSize;
typedef uint8_t BluetoothHCIOutputTransportUnitSize;
typedef uint16_t BluetoothHCIMaxLatency;
typedef uint8_t BluetoothHCIRetransmissionEffort;

enum BluetoothHCIRetransmissionEffortTypes {
    kHCIRetransmissionEffortTypeNone = 0,
    kHCIRetransmissionEffortTypeAtLeastOneAndOptimizeForPower = 1,
    kHCIRetransmissionEffortTypeAtLeastOneAndOptimizeLinkQuality = 2,
    kHCIRetransmissionEffortTypeDontCare = 255
};
typedef uint8_t BluetoothAirMode;

enum {
    kBluetoothAirModeULawLog = 0,
    kBluetoothAirModeALawLog = 1,
    kBluetoothAirModeCVSD = 2,
    kBluetoothAirModeTransparentData = 3
};
struct BluetoothSynchronousConnectionInfo;
typedef struct BluetoothSynchronousConnectionInfo BluetoothSynchronousConnectionInfo;

struct BluetoothSynchronousConnectionInfo {
    BluetoothHCITransmitBandwidth transmitBandWidth;
    BluetoothHCIReceiveBandwidth receiveBandWidth;
    BluetoothHCIMaxLatency maxLatency;
    BluetoothHCIVoiceSetting voiceSetting;
    BluetoothHCIRetransmissionEffort retransmissionEffort;
    BluetoothPacketType packetType;
};
struct BluetoothEnhancedSynchronousConnectionInfo;
typedef struct BluetoothEnhancedSynchronousConnectionInfo BluetoothEnhancedSynchronousConnectionInfo;

struct BluetoothEnhancedSynchronousConnectionInfo {
    BluetoothHCITransmitBandwidth transmitBandWidth;
    BluetoothHCIReceiveBandwidth receiveBandWidth;
    BluetoothHCITransmitCodingFormat transmitCodingFormat;
    BluetoothHCIReceiveCodingFormat receiveCodingFormat;
    BluetoothHCITransmitCodecFrameSize transmitCodecFrameSize;
    BluetoothHCIReceiveCodecFrameSize receiveCodecFrameSize;
    BluetoothHCIInputBandwidth inputBandwidth;
    BluetoothHCIOutputBandwidth outputBandwidth;
    BluetoothHCIInputCodingFormat inputCodingFormat;
    BluetoothHCIOutputCodingFormat outputCodingFormat;
    BluetoothHCIInputCodedDataSize inputCodedDataSize;
    BluetoothHCIOutputCodedDataSize outputCodedDataSize;
    BluetoothHCIInputPCMDataFormat inputPCMDataFormat;
    BluetoothHCIOutputPCMDataFormat outputPCMDataFormat;
    BluetoothHCIInputPCMSamplePayloadMSBPosition inputPCMSampelPayloadMSBPosition;
    BluetoothHCIOutputPCMSamplePayloadMSBPosition outputPCMSampelPayloadMSBPosition;
    BluetoothHCIInputDataPath inputDataPath;
    BluetoothHCIOutputDataPath outputDataPath;
    BluetoothHCIInputTransportUnitSize inputTransportUnitSize;
    BluetoothHCIOutputTransportUnitSize outputTransportUnitSize;
    BluetoothHCIMaxLatency maxLatency;
    BluetoothHCIVoiceSetting voiceSetting;
    BluetoothHCIRetransmissionEffort retransmissionEffort;
    BluetoothPacketType packetType;
};
struct BluetoothHCIEventSynchronousConnectionCompleteResults;
typedef struct BluetoothHCIEventSynchronousConnectionCompleteResults BluetoothHCIEventSynchronousConnectionCompleteResults;

struct BluetoothHCIEventSynchronousConnectionCompleteResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothDeviceAddress deviceAddress;
    BluetoothLinkType linkType;
    uint8_t transmissionInterval;
    uint8_t retransmissionWindow;
    uint16_t receivePacketLength;
    uint16_t transmitPacketLength;
    BluetoothAirMode airMode;
};
struct BluetoothHCIEventSynchronousConnectionChangedResults;
typedef struct BluetoothHCIEventSynchronousConnectionChangedResults BluetoothHCIEventSynchronousConnectionChangedResults;

struct BluetoothHCIEventSynchronousConnectionChangedResults {
    BluetoothConnectionHandle connectionHandle;
    uint8_t transmissionInterval;
    uint8_t retransmissionWindow;
    uint16_t receivePacketLength;
    uint16_t transmitPacketLength;
};
typedef uint8_t BluetoothHCIStatus;
typedef uint8_t BluetoothHCIEventStatus;

enum {
    kBluetoothHCIEventInquiryComplete = 1,
    kBluetoothHCIEventInquiryResult = 2,
    kBluetoothHCIEventConnectionComplete = 3,
    kBluetoothHCIEventConnectionRequest = 4,
    kBluetoothHCIEventDisconnectionComplete = 5,
    kBluetoothHCIEventAuthenticationComplete = 6,
    kBluetoothHCIEventRemoteNameRequestComplete = 7,
    kBluetoothHCIEventEncryptionChange = 8,
    kBluetoothHCIEventChangeConnectionLinkKeyComplete = 9,
    kBluetoothHCIEventMasterLinkKeyComplete = 10,
    kBluetoothHCIEventReadRemoteSupportedFeaturesComplete = 11,
    kBluetoothHCIEventReadRemoteVersionInformationComplete = 12,
    kBluetoothHCIEventQoSSetupComplete = 13,
    kBluetoothHCIEventCommandComplete = 14,
    kBluetoothHCIEventCommandStatus = 15,
    kBluetoothHCIEventHardwareError = 16,
    kBluetoothHCIEventFlushOccurred = 17,
    kBluetoothHCIEventRoleChange = 18,
    kBluetoothHCIEventNumberOfCompletedPackets = 19,
    kBluetoothHCIEventModeChange = 20,
    kBluetoothHCIEventReturnLinkKeys = 21,
    kBluetoothHCIEventPINCodeRequest = 22,
    kBluetoothHCIEventLinkKeyRequest = 23,
    kBluetoothHCIEventLinkKeyNotification = 24,
    kBluetoothHCIEventLoopbackCommand = 25,
    kBluetoothHCIEventDataBufferOverflow = 26,
    kBluetoothHCIEventMaxSlotsChange = 27,
    kBluetoothHCIEventReadClockOffsetComplete = 28,
    kBluetoothHCIEventConnectionPacketType = 29,
    kBluetoothHCIEventQoSViolation = 30,
    kBluetoothHCIEventPageScanModeChange = 31,
    kBluetoothHCIEventPageScanRepetitionModeChange = 32,
    kBluetoothHCIEventFlowSpecificationComplete = 33,
    kBluetoothHCIEventInquiryResultWithRSSI = 34,
    kBluetoothHCIEventReadRemoteExtendedFeaturesComplete = 35,
    kBluetoothHCIEventSynchronousConnectionComplete = 44,
    kBluetoothHCIEventSynchronousConnectionChanged = 45,
    kBluetoothHCIEventSniffSubrating = 46,
    kBluetoothHCIEventExtendedInquiryResult = 47,
    kBluetoothHCIEventEncryptionKeyRefreshComplete = 48,
    kBluetoothHCIEventIOCapabilityRequest = 49,
    kBluetoothHCIEventIOCapabilityResponse = 50,
    kBluetoothHCIEventUserConfirmationRequest = 51,
    kBluetoothHCIEventUserPasskeyRequest = 52,
    kBluetoothHCIEventRemoteOOBDataRequest = 53,
    kBluetoothHCIEventSimplePairingComplete = 54,
    kBluetoothHCIEventLinkSupervisionTimeoutChanged = 56,
    kBluetoothHCIEventEnhancedFlushComplete = 57,
    kBluetoothHCIEventUserPasskeyNotification = 59,
    kBluetoothHCIEventKeypressNotification = 60,
    kBluetoothHCIEventRemoteHostSupportedFeaturesNotification = 61,
    kBluetoothHCIEventLEMetaEvent = 62,
    kBluetoothHCISubEventLEConnectionComplete = 1,
    kBluetoothHCISubEventLEAdvertisingReport = 2,
    kBluetoothHCISubEventLEConnectionUpdateComplete = 3,
    kBluetoothHCISubEventLEReadRemoteUsedFeaturesComplete = 4,
    kBluetoothHCISubEventLELongTermKeyRequest = 5,
    kBluetoothHCISubEventLERemoteConnectionParameterRequest = 6,
    kBluetoothHCISubEventLEDataLengthChange = 7,
    kBluetoothHCISubEventLEReadLocalP256PublicKeyComplete = 8,
    kBluetoothHCISubEventLEGenerateDHKeyComplete = 9,
    kBluetoothHCISubEventLEEnhancedConnectionComplete = 10,
    kBluetoothHCISubEventLEDirectAdvertisingReport = 11,
    kBluetoothHCISubEventLEPhyUpdateComplete = 12,
    kBluetoothHCISubEventLEExtendedAdvertising = 13,
    kBluetoothHCISubEventLEPeriodicAdvertisingSyncEstablished = 14,
    kBluetoothHCISubEventLEPeriodicAdvertisingReport = 15,
    kBluetoothHCISubEventLEPeriodicAdvertisingSyncLost = 16,
    kBluetoothHCISubEventLEScanTimeout = 17,
    kBluetoothHCISubEventLEAdvertisingSetTerminated = 18,
    kBluetoothHCISubEventLEScanRequestReceived = 19,
    kBluetoothHCISubEventLEChannelSelectionAlgorithm = 20,
    kBluetoothHCIEventPhysicalLinkComplete = 64,
    kBluetoothHCIEventChannelSelected = 65,
    kBluetoothHCIEventDisconnectionPhysicalLinkComplete = 66,
    kBluetoothHCIEventPhysicalLinkLossEarlyWarning = 67,
    kBluetoothHCIEventPhysicalLinkRecovery = 68,
    kBluetoothHCIEventLogicalLinkComplete = 69,
    kBluetoothHCIEventDisconnectionLogicalLinkComplete = 70,
    kBluetoothHCIEventFlowSpecModifyComplete = 71,
    kBluetoothHCIEventNumberOfCompletedDataBlocks = 72,
    kBluetoothHCIEventShortRangeModeChangeComplete = 76,
    kBluetoothHCIEventAMPStatusChange = 77,
    kBluetoothHCIEventAMPStartTest = 73,
    kBluetoothHCIEventAMPTestEnd = 74,
    kBluetoothHCIEventAMPReceiverReport = 75,
    kBluetoothHCIEventLogoTesting = 254,
    kBluetoothHCIEventVendorSpecific = 255
};
typedef uint64_t BluetoothHCIEventMask;

#define kBluetoothHCIEventMaskLEDefault64Bit 0x000000000000001FLL
#define kBluetoothHCIEventMaskDefault64Bit 0x00001FFFFFFFFFFFLL
#define kBluetoothHCIEventMaskAll64Bit 0xFFFFFFFFFFFFFFFFLL
#define kBluetoothHCIEventMaskFlowSpecificationCompleteEvent 0x0000000100000000LL
#define kBluetoothHCIEventMaskInquiryResultWithRSSIEvent 0x0000000200000000LL
#define kBluetoothHCIEventMaskReadRemoteExtendedFeaturesCompleteEvent 0x0000000400000000LL
#define kBluetoothHCIEventMaskSynchronousConnectionCompleteEvent 0x0000080000000000LL
#define kBluetoothHCIEventMaskSynchronousConnectionChangedEvent 0x0000100000000000LL
#define kBluetoothHCIEventMaskSniffSubratingEvent 0x0000200000000000LL
#define kBluetoothHCIEventMaskExtendedInquiryResultEvent 0x0000400000000000LL
#define kBluetoothHCIEventMaskEncryptionChangeEvent 0x0000000000000080LL
#define kBluetoothHCIEventMaskEncryptionKeyRefreshCompleteEvent 0x0000800000000000LL
#define kBluetoothHCIEventMaskLinkSupervisionTimeoutChangedEvent 0x0080000000000000LL
#define kBluetoothHCIEventMaskEnhancedFlushCompleteEvent 0x0100000000000000LL
#define kBluetoothHCIEventMaskIOCapabilityRequestEvent 0x0001000000000000LL
#define kBluetoothHCIEventMaskIOCapabilityRequestReplyEvent 0x0002000000000000LL
#define kBluetoothHCIEventMaskUserConfirmationRequestEvent 0x0004000000000000LL
#define kBluetoothHCIEventMaskUserPasskeyRequestEvent 0x0008000000000000LL
#define kBluetoothHCIEventMaskRemoteOOBDataRequestEvent 0x0010000000000000LL
#define kBluetoothHCIEventMaskSimplePairingCompleteEvent 0x0020000000000000LL
#define kBluetoothHCIEvnetMaskLinkSupervisionTimeoutChangedEvent 0x0080000000000000LL
#define kBluetoothHCIEvnetMaskEnhancedFlushCompleteEvent 0x0100000000000000LL
#define kBluetoothHCIEventMaskUserPasskeyNotificationEvent 0x0400000000000000LL
#define kBluetoothHCIEventMaskKeypressNotificationEvent 0x0800000000000000LL
#define kBluetoothHCIEventMaskRemoteHostSupportedFeaturesNotificationEvent 0x1000000000000000LL
#define kBluetoothHCIEventMaskLEMetaEvent 0x2000000000000000LL

enum {
    kBluetoothHCIEventMaskNone = 0,
    kBluetoothHCIEventMaskInquiryComplete = 1,
    kBluetoothHCIEventMaskInquiryResult = 2,
    kBluetoothHCIEventMaskConnectionComplete = 4,
    kBluetoothHCIEventMaskConnectionRequest = 8,
    kBluetoothHCIEventMaskDisconnectionComplete = 16,
    kBluetoothHCIEventMaskAuthenticationComplete = 32,
    kBluetoothHCIEventMaskRemoteNameRequestComplete = 64,
    kBluetoothHCIEventMaskEncryptionChange = 128,
    kBluetoothHCIEventMaskChangeConnectionLinkKeyComplete = 256,
    kBluetoothHCIEventMaskMasterLinkKeyComplete = 512,
    kBluetoothHCIEventMaskReadRemoteSupportedFeaturesComplete = 1024,
    kBluetoothHCIEventMaskReadRemoteVersionInformationComplete = 2048,
    kBluetoothHCIEventMaskQoSSetupComplete = 4096,
    kBluetoothHCIEventMaskCommandComplete = 8192,
    kBluetoothHCIEventMaskCommandStatus = 16384,
    kBluetoothHCIEventMaskHardwareError = 32768,
    kBluetoothHCIEventMaskFlushOccurred = 65536,
    kBluetoothHCIEventMaskRoleChange = 131072,
    kBluetoothHCIEventMaskNumberOfCompletedPackets = 262144,
    kBluetoothHCIEventMaskModeChange = 524288,
    kBluetoothHCIEventMaskReturnLinkKeys = 1048576,
    kBluetoothHCIEventMaskPINCodeRequest = 2097152,
    kBluetoothHCIEventMaskLinkKeyRequest = 4194304,
    kBluetoothHCIEventMaskLinkKeyNotification = 8388608,
    kBluetoothHCIEventMaskLoopbackCommand = 16777216,
    kBluetoothHCIEventMaskDataBufferOverflow = 33554432,
    kBluetoothHCIEventMaskMaxSlotsChange = 67108864,
    kBluetoothHCIEventMaskReadClockOffsetComplete = 134217728,
    kBluetoothHCIEventMaskConnectionPacketTypeChanged = 268435456,
    kBluetoothHCIEventMaskQoSViolation = 536870912,
    kBluetoothHCIEventMaskPageScanModeChange = 1073741824,
    kBluetoothHCIEventMaskPageScanRepetitionModeChange = 2147483648U,
    kBluetoothHCIEventMaskAll = 4294967295U,
    kBluetoothHCIEventMaskDefault = kBluetoothHCIEventMaskAll
};
struct BluetoothHCIEventConnectionCompleteResults;
typedef struct BluetoothHCIEventConnectionCompleteResults BluetoothHCIEventConnectionCompleteResults;

struct BluetoothHCIEventConnectionCompleteResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothDeviceAddress deviceAddress;
    BluetoothLinkType linkType;
    BluetoothHCIEncryptionMode encryptionMode;
};
struct BluetoothHCIEventLEConnectionCompleteResults;
typedef struct BluetoothHCIEventLEConnectionCompleteResults BluetoothHCIEventLEConnectionCompleteResults;

struct __attribute__((packed)) BluetoothHCIEventLEConnectionCompleteResults {
    BluetoothConnectionHandle connectionHandle;
    uint8_t role;
    uint8_t peerAddressType;
    BluetoothDeviceAddress peerAddress;
    uint16_t connInterval;
    uint16_t connLatency;
    uint16_t supervisionTimeout;
    uint8_t masterClockAccuracy;
};
struct BluetoothHCIEventLEEnhancedConnectionCompleteResults;
typedef struct BluetoothHCIEventLEEnhancedConnectionCompleteResults BluetoothHCIEventLEEnhancedConnectionCompleteResults;

struct __attribute__((packed)) BluetoothHCIEventLEEnhancedConnectionCompleteResults {
    BluetoothConnectionHandle connectionHandle;
    uint8_t role;
    uint8_t peerAddressType;
    BluetoothDeviceAddress peerAddress;
    BluetoothDeviceAddress localResolvablePrivateAddress;
    BluetoothDeviceAddress peerResolvablePrivateAddress;
    uint16_t connInterval;
    uint16_t connLatency;
    uint16_t supervisionTimeout;
    uint8_t masterClockAccuracy;
};
struct BluetoothHCIEventLEConnectionUpdateCompleteResults;
typedef struct BluetoothHCIEventLEConnectionUpdateCompleteResults BluetoothHCIEventLEConnectionUpdateCompleteResults;

struct __attribute__((packed)) BluetoothHCIEventLEConnectionUpdateCompleteResults {
    BluetoothConnectionHandle connectionHandle;
    uint16_t connInterval;
    uint16_t connLatency;
    uint16_t supervisionTimeout;
};
struct BluetoothHCIEventLEReadRemoteUsedFeaturesCompleteResults;
typedef struct BluetoothHCIEventLEReadRemoteUsedFeaturesCompleteResults BluetoothHCIEventLEReadRemoteUsedFeaturesCompleteResults;

struct __attribute__((packed)) BluetoothHCIEventLEReadRemoteUsedFeaturesCompleteResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothHCISupportedFeatures usedFeatures;
};
struct BluetoothHCIEventDisconnectionCompleteResults;
typedef struct BluetoothHCIEventDisconnectionCompleteResults BluetoothHCIEventDisconnectionCompleteResults;

struct BluetoothHCIEventDisconnectionCompleteResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothReasonCode reason;
};
struct BluetoothHCIEventReadSupportedFeaturesResults;
typedef struct BluetoothHCIEventReadSupportedFeaturesResults BluetoothHCIEventReadSupportedFeaturesResults;

struct BluetoothHCIEventReadSupportedFeaturesResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothHCISupportedFeatures supportedFeatures;
};
struct BluetoothHCIEventReadExtendedFeaturesResults;
typedef struct BluetoothHCIEventReadExtendedFeaturesResults BluetoothHCIEventReadExtendedFeaturesResults;

struct BluetoothHCIEventReadExtendedFeaturesResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothHCIExtendedFeaturesInfo supportedFeaturesInfo;
};
struct BluetoothHCIEventReadRemoteVersionInfoResults;
typedef struct BluetoothHCIEventReadRemoteVersionInfoResults BluetoothHCIEventReadRemoteVersionInfoResults;

struct BluetoothHCIEventReadRemoteVersionInfoResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothLMPVersion lmpVersion;
    BluetoothManufacturerName manufacturerName;
    BluetoothLMPSubversion lmpSubversion;
};
struct BluetoothHCIEventRemoteNameRequestResults;
typedef struct BluetoothHCIEventRemoteNameRequestResults BluetoothHCIEventRemoteNameRequestResults;

struct BluetoothHCIEventRemoteNameRequestResults {
    BluetoothDeviceAddress deviceAddress;
    BluetoothDeviceName deviceName;
};
struct BluetoothHCIEventReadClockOffsetResults;
typedef struct BluetoothHCIEventReadClockOffsetResults BluetoothHCIEventReadClockOffsetResults;

struct BluetoothHCIEventReadClockOffsetResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothClockOffset clockOffset;
};
struct BluetoothHCIEventConnectionRequestResults;
typedef struct BluetoothHCIEventConnectionRequestResults BluetoothHCIEventConnectionRequestResults;

struct BluetoothHCIEventConnectionRequestResults {
    BluetoothDeviceAddress deviceAddress;
    BluetoothClassOfDevice classOfDevice;
    BluetoothLinkType linkType;
};
struct BluetoothHCIEventLinkKeyNotificationResults;
typedef struct BluetoothHCIEventLinkKeyNotificationResults BluetoothHCIEventLinkKeyNotificationResults;

struct BluetoothHCIEventLinkKeyNotificationResults {
    BluetoothDeviceAddress deviceAddress;
    BluetoothKey linkKey;
    BluetoothKeyType keyType;
};
struct BluetoothHCIEventMaxSlotsChangeResults;
typedef struct BluetoothHCIEventMaxSlotsChangeResults BluetoothHCIEventMaxSlotsChangeResults;

struct BluetoothHCIEventMaxSlotsChangeResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothMaxSlots maxSlots;
};
struct BluetoothHCIEventModeChangeResults;
typedef struct BluetoothHCIEventModeChangeResults BluetoothHCIEventModeChangeResults;

struct BluetoothHCIEventModeChangeResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothHCIConnectionMode mode;
    BluetoothHCIModeInterval modeInterval;
};
struct BluetoothHCIEventReturnLinkKeysResults;
typedef struct BluetoothHCIEventReturnLinkKeysResults BluetoothHCIEventReturnLinkKeysResults;

struct BluetoothHCIEventReturnLinkKeysResults {
    uint8_t numLinkKeys;
    struct {
        BluetoothDeviceAddress deviceAddress;
        BluetoothKey linkKey;
    } linkKeys[1];
};
struct BluetoothHCIEventAuthenticationCompleteResults;
typedef struct BluetoothHCIEventAuthenticationCompleteResults BluetoothHCIEventAuthenticationCompleteResults;

struct BluetoothHCIEventAuthenticationCompleteResults {
    BluetoothConnectionHandle connectionHandle;
};
struct BluetoothHCIEventEncryptionChangeResults;
typedef struct BluetoothHCIEventEncryptionChangeResults BluetoothHCIEventEncryptionChangeResults;

struct BluetoothHCIEventEncryptionChangeResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothEncryptionEnable enable;
};
struct BluetoothHCIEventChangeConnectionLinkKeyCompleteResults;
typedef struct BluetoothHCIEventChangeConnectionLinkKeyCompleteResults BluetoothHCIEventChangeConnectionLinkKeyCompleteResults;

struct BluetoothHCIEventChangeConnectionLinkKeyCompleteResults {
    BluetoothConnectionHandle connectionHandle;
};
struct BluetoothHCIEventMasterLinkKeyCompleteResults;
typedef struct BluetoothHCIEventMasterLinkKeyCompleteResults BluetoothHCIEventMasterLinkKeyCompleteResults;

struct BluetoothHCIEventMasterLinkKeyCompleteResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothKeyFlag keyFlag;
};
struct BluetoothHCIEventQoSSetupCompleteResults;
typedef struct BluetoothHCIEventQoSSetupCompleteResults BluetoothHCIEventQoSSetupCompleteResults;

struct BluetoothHCIEventQoSSetupCompleteResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothHCIQualityOfServiceSetupParams setupParams;
};
struct BluetoothHCIEventHardwareErrorResults;
typedef struct BluetoothHCIEventHardwareErrorResults BluetoothHCIEventHardwareErrorResults;

struct BluetoothHCIEventHardwareErrorResults {
    BluetoothHCIStatus error;
};
struct BluetoothHCIEventFlushOccurredResults;
typedef struct BluetoothHCIEventFlushOccurredResults BluetoothHCIEventFlushOccurredResults;

struct BluetoothHCIEventFlushOccurredResults {
    BluetoothConnectionHandle connectionHandle;
};
struct BluetoothHCIEventRoleChangeResults;
typedef struct BluetoothHCIEventRoleChangeResults BluetoothHCIEventRoleChangeResults;

struct BluetoothHCIEventRoleChangeResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothDeviceAddress deviceAddress;
    BluetoothRole role;
};
struct BluetoothHCIEventDataBufferOverflowResults;
typedef struct BluetoothHCIEventDataBufferOverflowResults BluetoothHCIEventDataBufferOverflowResults;

struct BluetoothHCIEventDataBufferOverflowResults {
    BluetoothLinkType linkType;
};
struct BluetoothHCIEventConnectionPacketTypeResults;
typedef struct BluetoothHCIEventConnectionPacketTypeResults BluetoothHCIEventConnectionPacketTypeResults;

struct BluetoothHCIEventConnectionPacketTypeResults {
    BluetoothConnectionHandle connectionHandle;
    BluetoothPacketType packetType;
};
struct BluetoothHCIEventReadRemoteSupportedFeaturesResults;
typedef struct BluetoothHCIEventReadRemoteSupportedFeaturesResults BluetoothHCIEventReadRemoteSupportedFeaturesResults;

struct BluetoothHCIEventReadRemoteSupportedFeaturesResults {
    BluetoothHCIStatus error;
    BluetoothConnectionHandle connectionHandle;
    BluetoothHCISupportedFeatures lmpFeatures;
};
struct BluetoothHCIEventReadRemoteExtendedFeaturesResults;
typedef struct BluetoothHCIEventReadRemoteExtendedFeaturesResults BluetoothHCIEventReadRemoteExtendedFeaturesResults;

struct BluetoothHCIEventReadRemoteExtendedFeaturesResults {
    BluetoothHCIStatus error;
    BluetoothConnectionHandle connectionHandle;
    BluetoothHCIPageNumber page;
    BluetoothHCIPageNumber maxPage;
    BluetoothHCISupportedFeatures lmpFeatures;
};
struct BluetoothHCIEventQoSViolationResults;
typedef struct BluetoothHCIEventQoSViolationResults BluetoothHCIEventQoSViolationResults;

struct BluetoothHCIEventQoSViolationResults {
    BluetoothConnectionHandle connectionHandle;
};
struct BluetoothHCIEventPageScanModeChangeResults;
typedef struct BluetoothHCIEventPageScanModeChangeResults BluetoothHCIEventPageScanModeChangeResults;

struct BluetoothHCIEventPageScanModeChangeResults {
    BluetoothDeviceAddress deviceAddress;
    BluetoothPageScanMode pageScanMode;
};
struct BluetoothHCIEventPageScanRepetitionModeChangeResults;
typedef struct BluetoothHCIEventPageScanRepetitionModeChangeResults BluetoothHCIEventPageScanRepetitionModeChangeResults;

struct BluetoothHCIEventPageScanRepetitionModeChangeResults {
    BluetoothDeviceAddress deviceAddress;
    BluetoothPageScanRepetitionMode pageScanRepetitionMode;
};
struct BluetoothHCIEventVendorSpecificResults;
typedef struct BluetoothHCIEventVendorSpecificResults BluetoothHCIEventVendorSpecificResults;

struct BluetoothHCIEventVendorSpecificResults {
    uint8_t length;
    uint8_t data[255];
};
struct BluetoothHCIEventEncryptionKeyRefreshCompleteResults;
typedef struct BluetoothHCIEventEncryptionKeyRefreshCompleteResults BluetoothHCIEventEncryptionKeyRefreshCompleteResults;

struct BluetoothHCIEventEncryptionKeyRefreshCompleteResults {
    BluetoothConnectionHandle connectionHandle;
};
struct BluetoothHCIEventSniffSubratingResults;
typedef struct BluetoothHCIEventSniffSubratingResults BluetoothHCIEventSniffSubratingResults;

struct BluetoothHCIEventSniffSubratingResults {
    BluetoothConnectionHandle connectionHandle;
    uint16_t maxTransmitLatency;
    uint16_t maxReceiveLatency;
    uint16_t minRemoteTimeout;
    uint16_t minLocalTimeout;
};
struct BluetoothHCIEventLEMetaResults;
typedef struct BluetoothHCIEventLEMetaResults BluetoothHCIEventLEMetaResults;

struct BluetoothHCIEventLEMetaResults {
    uint8_t length;
    uint8_t data[255];
};
struct BluetoothHCIEventLELongTermKeyRequestResults;
typedef struct BluetoothHCIEventLELongTermKeyRequestResults BluetoothHCIEventLELongTermKeyRequestResults;

struct BluetoothHCIEventLELongTermKeyRequestResults {
    BluetoothConnectionHandle connectionHandle;
    uint8_t randomNumber[8];
    uint16_t ediv;
};

#define kNoNotifyProc NULL
#define kNoUserRefCon NULL

struct BluetoothHCIRequestCallbackInfo;
typedef struct BluetoothHCIRequestCallbackInfo BluetoothHCIRequestCallbackInfo;

struct BluetoothHCIRequestCallbackInfo {
    mach_vm_address_t userCallback;
    mach_vm_address_t userRefCon;
    mach_vm_address_t internalRefCon;
    mach_vm_address_t asyncIDRefCon;
    mach_vm_address_t reserved;
};

enum {
    kBluetoothHCIErrorSuccess = 0,
    kBluetoothHCIErrorUnknownHCICommand = 1,
    kBluetoothHCIErrorNoConnection = 2,
    kBluetoothHCIErrorHardwareFailure = 3,
    kBluetoothHCIErrorPageTimeout = 4,
    kBluetoothHCIErrorAuthenticationFailure = 5,
    kBluetoothHCIErrorKeyMissing = 6,
    kBluetoothHCIErrorMemoryFull = 7,
    kBluetoothHCIErrorConnectionTimeout = 8,
    kBluetoothHCIErrorMaxNumberOfConnections = 9,
    kBluetoothHCIErrorMaxNumberOfSCOConnectionsToADevice = 10,
    kBluetoothHCIErrorACLConnectionAlreadyExists = 11,
    kBluetoothHCIErrorCommandDisallowed = 12,
    kBluetoothHCIErrorHostRejectedLimitedResources = 13,
    kBluetoothHCIErrorHostRejectedSecurityReasons = 14,
    kBluetoothHCIErrorHostRejectedRemoteDeviceIsPersonal = 15,
    kBluetoothHCIErrorHostTimeout = 16,
    kBluetoothHCIErrorUnsupportedFeatureOrParameterValue = 17,
    kBluetoothHCIErrorInvalidHCICommandParameters = 18,
    kBluetoothHCIErrorOtherEndTerminatedConnectionUserEnded = 19,
    kBluetoothHCIErrorOtherEndTerminatedConnectionLowResources = 20,
    kBluetoothHCIErrorOtherEndTerminatedConnectionAboutToPowerOff = 21,
    kBluetoothHCIErrorConnectionTerminatedByLocalHost = 22,
    kBluetoothHCIErrorRepeatedAttempts = 23,
    kBluetoothHCIErrorPairingNotAllowed = 24,
    kBluetoothHCIErrorUnknownLMPPDU = 25,
    kBluetoothHCIErrorUnsupportedRemoteFeature = 26,
    kBluetoothHCIErrorSCOOffsetRejected = 27,
    kBluetoothHCIErrorSCOIntervalRejected = 28,
    kBluetoothHCIErrorSCOAirModeRejected = 29,
    kBluetoothHCIErrorInvalidLMPParameters = 30,
    kBluetoothHCIErrorUnspecifiedError = 31,
    kBluetoothHCIErrorUnsupportedLMPParameterValue = 32,
    kBluetoothHCIErrorRoleChangeNotAllowed = 33,
    kBluetoothHCIErrorLMPResponseTimeout = 34,
    kBluetoothHCIErrorLMPErrorTransactionCollision = 35,
    kBluetoothHCIErrorLMPPDUNotAllowed = 36,
    kBluetoothHCIErrorEncryptionModeNotAcceptable = 37,
    kBluetoothHCIErrorUnitKeyUsed = 38,
    kBluetoothHCIErrorQoSNotSupported = 39,
    kBluetoothHCIErrorInstantPassed = 40,
    kBluetoothHCIErrorPairingWithUnitKeyNotSupported = 41,
    kBluetoothHCIErrorHostRejectedUnacceptableDeviceAddress = 15,
    kBluetoothHCIErrorDifferentTransactionCollision = 42,
    kBluetoothHCIErrorQoSUnacceptableParameter = 44,
    kBluetoothHCIErrorQoSRejected = 45,
    kBluetoothHCIErrorChannelClassificationNotSupported = 46,
    kBluetoothHCIErrorInsufficientSecurity = 47,
    kBluetoothHCIErrorParameterOutOfMandatoryRange = 48,
    kBluetoothHCIErrorRoleSwitchPending = 49,
    kBluetoothHCIErrorReservedSlotViolation = 52,
    kBluetoothHCIErrorRoleSwitchFailed = 53,
    kBluetoothHCIErrorExtendedInquiryResponseTooLarge = 54,
    kBluetoothHCIErrorSecureSimplePairingNotSupportedByHost = 55,
    kBluetoothHCIErrorHostBusyPairing = 56,
    kBluetoothHCIErrorConnectionRejectedDueToNoSuitableChannelFound = 57,
    kBluetoothHCIErrorControllerBusy = 58,
    kBluetoothHCIErrorUnacceptableConnectionInterval = 59,
    kBluetoothHCIErrorDirectedAdvertisingTimeout = 60,
    kBluetoothHCIErrorConnectionTerminatedDueToMICFailure = 61,
    kBluetoothHCIErrorConnectionFailedToBeEstablished = 62,
    kBluetoothHCIErrorMACConnectionFailed = 63,
    kBluetoothHCIErrorCoarseClockAdjustmentRejected = 64,
    kBluetoothHCIErrorMax = 64
};

typedef enum {
    kBluetoothHCIPowerStateON = 1,
    kBluetoothHCIPowerStateOFF = 0,
    kBluetoothHCIPowerStateUnintialized = 255
} BluetoothHCIPowerState;

enum {
    kBluetoothHCIErrorPowerIsOFF = (kBluetoothHCIErrorMax + 1)
};

enum {
    kBluetoothHCITransportUSBClassCode = 224,
    kBluetoothHCITransportUSBSubClassCode = 1,
    kBluetoothHCITransportUSBProtocolCode = 1
};

enum {
    kBluetoothL2CAPTCIEventIDReserved = 0,
    kBluetoothL2CAPTCIEventIDL2CA_ConnectInd = 1,
    kBluetoothL2CAPTCIEventIDL2CA_ConfigInd = 2,
    kBluetoothL2CAPTCIEventIDL2CA_DisconnectInd = 3,
    kBluetoothL2CAPTCIEventIDL2CA_QoSViolationInd = 4,
    kBluetoothL2CAPTCIEventIDL2CA_TimeOutInd = 5
};

enum {
    kBluetoothL2CAPTCICommandReserved = 0,
    kBluetoothL2CAPTCICommandL2CA_ConnectReq = 1,
    kBluetoothL2CAPTCICommandL2CA_DisconnectReq = 2,
    kBluetoothL2CAPTCICommandL2CA_ConfigReq = 3,
    kBluetoothL2CAPTCICommandL2CA_DisableCLT = 4,
    kBluetoothL2CAPTCICommandL2CA_EnableCLT = 5,
    kBluetoothL2CAPTCICommandL2CA_GroupCreate = 6,
    kBluetoothL2CAPTCICommandL2CA_GroupClose = 7,
    kBluetoothL2CAPTCICommandL2CA_GroupAddMember = 8,
    kBluetoothL2CAPTCICommandL2CA_GroupRemoveMember = 9,
    kBluetoothL2CAPTCICommandL2CA_GroupMembership = 10,
    kBluetoothL2CAPTCICommandL2CA_WriteData = 11,
    kBluetoothL2CAPTCICommandL2CA_ReadData = 12,
    kBluetoothL2CAPTCICommandL2CA_Ping = 13,
    kBluetoothL2CAPTCICommandL2CA_GetInfo = 14,
    kBluetoothL2CAPTCICommandL2CA_Reserved1 = 15,
    kBluetoothL2CAPTCICommandL2CA_Reserved2 = 16,
    kBluetoothL2CAPTCICommandL2CA_ConnectResp = 17,
    kBluetoothL2CAPTCICommandL2CA_DisconnectResp = 18,
    kBluetoothL2CAPTCICommandL2CA_ConfigResp = 19
};

#define kMaxChannelIDPerSide 31

typedef uint8_t BluetoothRFCOMMChannelID;
typedef uint16_t BluetoothRFCOMMMTU;

enum BluetoothRFCOMMParityType {
    kBluetoothRFCOMMParityTypeNoParity = 0,
    kBluetoothRFCOMMParityTypeOddParity,
    kBluetoothRFCOMMParityTypeEvenParity,
    kBluetoothRFCOMMParityTypeMaxParity
};
typedef enum BluetoothRFCOMMParityType BluetoothRFCOMMParityType;

enum BluetoothRFCOMMLineStatus {
    BluetoothRFCOMMLineStatusNoError = 0,
    BluetoothRFCOMMLineStatusOverrunError,
    BluetoothRFCOMMLineStatusParityError,
    BluetoothRFCOMMLineStatusFramingError
};
typedef enum BluetoothRFCOMMLineStatus BluetoothRFCOMMLineStatus;
typedef uint8_t BluetoothSDPPDUID;

enum {
    kBluetoothSDPPDUIDReserved = 0,
    kBluetoothSDPPDUIDErrorResponse = 1,
    kBluetoothSDPPDUIDServiceSearchRequest = 2,
    kBluetoothSDPPDUIDServiceSearchResponse = 3,
    kBluetoothSDPPDUIDServiceAttributeRequest = 4,
    kBluetoothSDPPDUIDServiceAttributeResponse = 5,
    kBluetoothSDPPDUIDServiceSearchAttributeRequest = 6,
    kBluetoothSDPPDUIDServiceSearchAttributeResponse = 7
};
typedef uint16_t BluetoothSDPErrorCode;

enum {
    kBluetoothSDPErrorCodeSuccess = 0,
    kBluetoothSDPErrorCodeReserved = 0,
    kBluetoothSDPErrorCodeInvalidSDPVersion = 1,
    kBluetoothSDPErrorCodeInvalidServiceRecordHandle = 2,
    kBluetoothSDPErrorCodeInvalidRequestSyntax = 3,
    kBluetoothSDPErrorCodeInvalidPDUSize = 4,
    kBluetoothSDPErrorCodeInvalidContinuationState = 5,
    kBluetoothSDPErrorCodeInsufficientResources = 6,
    kBluetoothSDPErrorCodeReservedStart = 7,
    kBluetoothSDPErrorCodeReservedEnd = 65535
};
typedef uint16_t BluetoothSDPTransactionID;
typedef uint32_t BluetoothSDPServiceRecordHandle;

enum {
    kBluetoothSDPDataElementTypeNil = 0,
    kBluetoothSDPDataElementTypeUnsignedInt = 1,
    kBluetoothSDPDataElementTypeSignedInt = 2,
    kBluetoothSDPDataElementTypeUUID = 3,
    kBluetoothSDPDataElementTypeString = 4,
    kBluetoothSDPDataElementTypeBoolean = 5,
    kBluetoothSDPDataElementTypeDataElementSequence = 6,
    kBluetoothSDPDataElementTypeDataElementAlternative = 7,
    kBluetoothSDPDataElementTypeURL = 8,
    kBluetoothSDPDataElementTypeReservedStart = 9,
    kBluetoothSDPDataElementTypeReservedEnd = 31
};
typedef uint16_t BluetoothSDPUUID16;
typedef uint32_t BluetoothSDPUUID32;
typedef uint8_t BluetoothSDPDataElementTypeDescriptor;
typedef uint8_t BluetoothSDPDataElementSizeDescriptor;
typedef uint16_t BluetoothSDPServiceAttributeID;

typedef enum {
    BluetoothLEScanTypePassive = 0,
    BluetoothLEScanTypeActive = 1
} BluetoothLEScanType;

typedef enum {
    BluetoothLEAddressTypePublic = 0,
    BluetoothLEAddressTypeRandom = 1
} BluetoothLEAddressType;

typedef enum {
    BluetoothLEScanFilterNone = 0,
    BluetoothLEScanFilterSafelist = 1,
    BluetoothLEScanFilterWhitelist __attribute__((deprecated("No longer supported."))) = BluetoothLEScanFilterSafelist
} BluetoothLEScanFilter;

typedef enum {
    BluetoothLEScanDisable = 0,
    BluetoothLEScanEnable = 1
} BluetoothLEScan;

typedef enum {
    BluetoothLEConnectionIntervalMin = 6,
    BluetoothLEConnectionIntervalMax = 3200
} BluetoothLEConnectionInterval;

typedef enum {
    BluetoothLEScanDuplicateFilterDisable = 0,
    BluetoothLEScanDuplicateFilterEnable = 1
} BluetoothLEScanDuplicateFilter;

typedef enum {
    BluetoothLEAdvertisingTypeConnectableUndirected = 0,
    BluetoothLEAdvertisingTypeConnectableDirected = 1,
    BluetoothLEAdvertisingTypeDiscoverableUndirected = 2,
    BluetoothLEAdvertisingTypeNonConnectableUndirected = 3,
    BluetoothLEAdvertisingTypeScanResponse = 4
} BluetoothLEAdvertisingType;

#ifdef __cplusplus
}
#endif
