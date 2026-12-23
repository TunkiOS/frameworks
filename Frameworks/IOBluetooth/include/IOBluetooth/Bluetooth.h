#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <IOBluetooth/BluetoothAssignedNumbers.h>
#include <IOKit/IOTypes.h>
#include <libkern/OSByteOrder.h>

/// The connection handle.
typedef uint16_t BluetoothConnectionHandle;
/// The LMP handle.
typedef uint8_t BluetoothLMPHandle;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    /// Stands for a serial device.
    kBluetoothConnectionHandleSerialDeviceReserved = 4095,
    /// Stands for no connection.
    kBluetoothConnectionHandleNone = 65535
};
/// The reason code.
typedef uint8_t BluetoothReasonCode;
/// The encryption enable.
typedef uint8_t BluetoothEncryptionEnable;

/// How a connection can be encrypted.
enum {
    /// How a connection is encrypted: off.
    kBluetoothEncryptionEnableOff = 0,
    /// How a connection is encrypted: on.
    kBluetoothEncryptionEnableOn = 1,
    /// How a connection is encrypted: BREDRE0.
    kBluetoothEncryptionEnableBREDRE0 = 1,
    /// How a connection is encrypted: LEAESCCM.
    kBluetoothEncryptionEnableLEAESCCM = 1,
    /// How a connection is encrypted: BREDRAESCCM.
    kBluetoothEncryptionEnableBREDRAESCCM = 2
};
/// The key flag.
typedef uint8_t BluetoothKeyFlag;

/// How long a key can be good.
enum {
    /// How long a key is good: semi permanent.
    kBluetoothKeyFlagSemiPermanent = 0,
    /// How long a key is good: temporary.
    kBluetoothKeyFlagTemporary = 1
};
/// The key type.
typedef uint8_t BluetoothKeyType;

/// The kinds of keys.
enum {
    /// A kind of key: combination.
    kBluetoothKeyTypeCombination = 0,
    /// A kind of key: local unit.
    kBluetoothKeyTypeLocalUnit = 1,
    /// A kind of key: remote unit.
    kBluetoothKeyTypeRemoteUnit = 2,
    /// A kind of key: debug combination.
    kBluetoothKeyTypeDebugCombination = 3,
    /// A kind of key: unauthenticated combination.
    kBluetoothKeyTypeUnauthenticatedCombination = 4,
    /// A kind of key: authenticated combination.
    kBluetoothKeyTypeAuthenticatedCombination = 5,
    /// A kind of key: changed combination.
    kBluetoothKeyTypeChangedCombination = 6,
    /// A kind of key: unauthenticated combination P256.
    kBluetoothKeyTypeUnauthenticatedCombinationP256 = 7,
    /// A kind of key: authenticated combination P256.
    kBluetoothKeyTypeAuthenticatedCombinationP256 = 8
};
/// The packet type.
typedef uint16_t BluetoothPacketType;

/// The packets a connection can use, as bits.
enum {
    /// Not used.
    kBluetoothPacketTypeReserved1 = 1,
    /// Don't use packets of the type 2DH1.
    kBluetoothPacketType2DH1Omit = 2,
    /// Don't use packets of the type 3DH1.
    kBluetoothPacketType3DH1Omit = 4,
    /// Packets of the type DM1.
    kBluetoothPacketTypeDM1 = 8,
    /// Packets of the type DH1.
    kBluetoothPacketTypeDH1 = 16,
    /// Packets of the type HV1.
    kBluetoothPacketTypeHV1 = 32,
    /// Packets of the type HV2.
    kBluetoothPacketTypeHV2 = 64,
    /// Packets of the type HV3.
    kBluetoothPacketTypeHV3 = 128,
    /// Packets of the type DV.
    kBluetoothPacketTypeDV = 256,
    /// Don't use packets of the type 2DH3.
    kBluetoothPacketType2DH3Omit = 256,
    /// Don't use packets of the type 3DH3.
    kBluetoothPacketType3DH3Omit = 512,
    /// Packets of the type AUX.
    kBluetoothPacketTypeAUX = 512,
    /// Packets of the type DM3.
    kBluetoothPacketTypeDM3 = 1024,
    /// Packets of the type DH3.
    kBluetoothPacketTypeDH3 = 2048,
    /// Don't use packets of the type 2DH5.
    kBluetoothPacketType2DH5Omit = 4096,
    /// Don't use packets of the type 3DM5.
    kBluetoothPacketType3DM5Omit = 8192,
    /// Packets of the type DM5.
    kBluetoothPacketTypeDM5 = 16384,
    /// Packets of the type DH5.
    kBluetoothPacketTypeDH5 = 32768,
    /// The end of the values.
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
/// The LAP.
typedef uint32_t BluetoothLAP;

/// The addresses that inquiries are sent to.
enum {
    /// The general inquiry access code: index.
    kBluetoothGeneralInquiryAccessCodeIndex = 0,
    /// The general inquiry access code: LAP value.
    kBluetoothGeneralInquiryAccessCodeLAPValue = 10390323,
    /// The limited inquiry access code: index.
    kBluetoothLimitedInquiryAccessCodeIndex = 1,
    /// The limited inquiry access code: LAP value.
    kBluetoothLimitedInquiryAccessCodeLAPValue = 10390272,
    /// The limited inquiry access code: end.
    kBluetoothLimitedInquiryAccessCodeEnd
};
/// The page scan repetition mode.
typedef uint8_t BluetoothPageScanRepetitionMode;

/// How often a device can listen for calls.
enum {
    /// How often a device listens for calls: mode R0.
    kBluetoothPageScanRepetitionModeR0 = 0,
    /// How often a device listens for calls: mode R1.
    kBluetoothPageScanRepetitionModeR1 = 1,
    /// How often a device listens for calls: mode R2.
    kBluetoothPageScanRepetitionModeR2 = 2
};
/// The page scan period mode.
typedef uint8_t BluetoothPageScanPeriodMode;

/// How long a device can listen after an inquiry.
enum {
    /// How long a device listens after an inquiry: mode P0.
    kBluetoothPageScanPeriodModeP0 = 0,
    /// How long a device listens after an inquiry: mode P1.
    kBluetoothPageScanPeriodModeP1 = 1,
    /// How long a device listens after an inquiry: mode P2.
    kBluetoothPageScanPeriodModeP2 = 2
};
/// The page scan mode.
typedef uint8_t BluetoothPageScanMode;

/// How a device can listen for calls.
enum {
    /// A way to listen for calls: mandatory.
    kBluetoothPageScanModeMandatory = 0,
    /// A way to listen for calls: optional1.
    kBluetoothPageScanModeOptional1 = 1,
    /// A way to listen for calls: optional2.
    kBluetoothPageScanModeOptional2 = 2,
    /// A way to listen for calls: optional3.
    kBluetoothPageScanModeOptional3 = 3
};
/// How a device listens for calls.
typedef uint8_t BluetoothHCIPageScanType;

/// How a device can listen for calls.
enum BluetoothHCIPageScanTypes {
    /// How a device listens for calls: standard.
    kBluetoothHCIPageScanTypeStandard = 0,
    /// How a device listens for calls: interlaced.
    kBluetoothHCIPageScanTypeInterlaced = 1,
    /// How a device listens for calls: reserved start.
    kBluetoothHCIPageScanTypeReservedStart = 2,
    /// How a device listens for calls: reserved end.
    kBluetoothHCIPageScanTypeReservedEnd = 255
};
/// For the controller, the erroneous data reporting.
typedef uint8_t BluetoothHCIErroneousDataReporting;

/// Whether damaged audio is passed on.
enum {
    /// Whether damaged audio is passed on: disabled.
    kBluetoothHCIErroneousDataReportingDisabled = 0,
    /// Whether damaged audio is passed on: enabled.
    kBluetoothHCIErroneousDataReportingEnabled = 1,
    /// Whether damaged audio is passed on: reserved start.
    kBluetoothHCIErroneousDataReportingReservedStart = 2,
    /// Whether damaged audio is passed on: reserved end.
    kBluetoothHCIErroneousDataReportingReservedEnd = 255
};
struct BluetoothDeviceAddress;
typedef struct BluetoothDeviceAddress BluetoothDeviceAddress;

/// A device's address, of 6 bytes.
struct BluetoothDeviceAddress {
    /// The bytes.
    uint8_t data[6];
};
struct BluetoothKey;
typedef struct BluetoothKey BluetoothKey;

/// A key of 16 bytes.
struct BluetoothKey {
    /// The bytes.
    uint8_t data[16];
};
struct BluetoothIRK;
typedef struct BluetoothIRK BluetoothIRK;

/// The key that private addresses are made with.
struct BluetoothIRK {
    /// The bytes.
    uint8_t data[16];
};
struct BluetoothPINCode;
typedef struct BluetoothPINCode BluetoothPINCode;

/// A code of up to 16 bytes.
struct BluetoothPINCode {
    /// The bytes.
    uint8_t data[16];
};
/// What kind of device it is, as 24 bits.
typedef uint32_t BluetoothClassOfDevice;
/// The service class major.
typedef uint32_t BluetoothServiceClassMajor;
/// The device class major.
typedef uint32_t BluetoothDeviceClassMajor;
/// The device class minor.
typedef uint32_t BluetoothDeviceClassMinor;

/// How long a name can be.
enum {
    /// How many bytes a name can have.
    kBluetoothDeviceNameMaxLength = 248
};
/// The device name.
typedef uint8_t BluetoothDeviceName[248];
/// The clock offset.
typedef uint16_t BluetoothClockOffset;
/// The role.
typedef uint8_t BluetoothRole;
/// The allow role switch.
typedef uint8_t BluetoothAllowRoleSwitch;

/// Whether the roles may be changed while connecting.
enum {
    /// The roles stay as they are.
    kBluetoothDontAllowRoleSwitch = 0,
    /// The other device may change the roles.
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

/// Which events to send.
struct BluetoothSetEventMask {
    /// The bytes.
    uint8_t data[8];
};
/// The PIN type.
typedef uint8_t BluetoothPINType;

/// Limits and logical channels.
enum {
    /// How many bytes a packet can have.
    kBluetoothL2CAPMaxPacketSize = 65535,
    /// The logical channel for reserved.
    kBluetoothACLLogicalChannelReserved = 0,
    /// The logical channel for L2 CAP continue.
    kBluetoothACLLogicalChannelL2CAPContinue = 1,
    /// The logical channel for L2 CAP start.
    kBluetoothACLLogicalChannelL2CAPStart = 2,
    /// The logical channel for LMP.
    kBluetoothACLLogicalChannelLMP = 3
};
/// For channels, the channel ID.
typedef uint16_t BluetoothL2CAPChannelID;

/// The channel numbers that have a meaning.
enum {
    /// The channel number for null.
    kBluetoothL2CAPChannelNull = 0,
    /// The channel number for signalling.
    kBluetoothL2CAPChannelSignalling = 1,
    /// The channel number for connection less data.
    kBluetoothL2CAPChannelConnectionLessData = 2,
    /// The channel number for AMP manager protocol.
    kBluetoothL2CAPChannelAMPManagerProtocol = 3,
    /// The channel number for attribute protocol.
    kBluetoothL2CAPChannelAttributeProtocol = 4,
    /// The channel number for LE signalling.
    kBluetoothL2CAPChannelLESignalling = 5,
    /// The channel number for security manager.
    kBluetoothL2CAPChannelSecurityManager = 6,
    /// The channel number for BREDR security manager.
    kBluetoothL2CAPChannelBREDRSecurityManager = 7,
    /// The channel number for reserved start.
    kBluetoothL2CAPChannelReservedStart = 8,
    /// The channel number for LEAP.
    kBluetoothL2CAPChannelLEAP = 42,
    /// The channel number for LEAS.
    kBluetoothL2CAPChannelLEAS = 43,
    /// The channel number for magic pairing.
    kBluetoothL2CAPChannelMagicPairing = 48,
    /// The channel number for magnet.
    kBluetoothL2CAPChannelMagnet = 58,
    /// The channel number for reserved end.
    kBluetoothL2CAPChannelReservedEnd = 62,
    /// The channel number for AMP test manager.
    kBluetoothL2CAPChannelAMPTestManager = 63,
    /// The channel number for dynamic start.
    kBluetoothL2CAPChannelDynamicStart = 64,
    /// The channel number for dynamic end.
    kBluetoothL2CAPChannelDynamicEnd = 65535,
    /// The channel number for end.
    kBluetoothL2CAPChannelEnd = 65535
};
/// For channels, the group ID.
typedef BluetoothL2CAPChannelID BluetoothL2CAPGroupID;
/// The number of a protocol.
typedef uint16_t BluetoothL2CAPPSM;

/// The packets that open, change and close channels.
typedef enum {
    /// A signalling packet: reserved.
    kBluetoothL2CAPCommandCodeReserved = 0,
    /// A signalling packet: command reject.
    kBluetoothL2CAPCommandCodeCommandReject = 1,
    /// A signalling packet: connection request.
    kBluetoothL2CAPCommandCodeConnectionRequest = 2,
    /// A signalling packet: connection response.
    kBluetoothL2CAPCommandCodeConnectionResponse = 3,
    /// A signalling packet: configure request.
    kBluetoothL2CAPCommandCodeConfigureRequest = 4,
    /// A signalling packet: configure response.
    kBluetoothL2CAPCommandCodeConfigureResponse = 5,
    /// A signalling packet: disconnection request.
    kBluetoothL2CAPCommandCodeDisconnectionRequest = 6,
    /// A signalling packet: disconnection response.
    kBluetoothL2CAPCommandCodeDisconnectionResponse = 7,
    /// A signalling packet: echo request.
    kBluetoothL2CAPCommandCodeEchoRequest = 8,
    /// A signalling packet: echo response.
    kBluetoothL2CAPCommandCodeEchoResponse = 9,
    /// A signalling packet: information request.
    kBluetoothL2CAPCommandCodeInformationRequest = 10,
    /// A signalling packet: information response.
    kBluetoothL2CAPCommandCodeInformationResponse = 11,
    /// A signalling packet: create channel request.
    kBluetoothL2CAPCommandCodeCreateChannelRequest = 12,
    /// A signalling packet: create channel response.
    kBluetoothL2CAPCommandCodeCreateChannelResponse = 13,
    /// A signalling packet: move channel request.
    kBluetoothL2CAPCommandCodeMoveChannelRequest = 14,
    /// A signalling packet: move channel response.
    kBluetoothL2CAPCommandCodeMoveChannelResponse = 15,
    /// A signalling packet: move channel confirmation.
    kBluetoothL2CAPCommandCodeMoveChannelConfirmation = 16,
    /// A signalling packet: move channel confirmation response.
    kBluetoothL2CAPCommandCodeMoveChannelConfirmationResponse = 17,
    /// A signalling packet: connection parameter update request.
    kBluetoothL2CAPCommandCodeConnectionParameterUpdateRequest = 18,
    /// A signalling packet: connection parameter update response.
    kBluetoothL2CAPCommandCodeConnectionParameterUpdateResponse = 19,
    /// A signalling packet: LE credit based connection request.
    kBluetoothL2CAPCommandCodeLECreditBasedConnectionRequest = 20,
    /// A signalling packet: LE credit based connection response.
    kBluetoothL2CAPCommandCodeLECreditBasedConnectionResponse = 21,
    /// A signalling packet: LE flow control credit.
    kBluetoothL2CAPCommandCodeLEFlowControlCredit = 22
} BluetoothL2CAPCommandCode;

/// Why such a packet can be rejected.
typedef enum {
    /// Why a packet was rejected: command not understood.
    kBluetoothL2CAPCommandRejectReasonCommandNotUnderstood = 0,
    /// Why a packet was rejected: signalling MTU exceeded.
    kBluetoothL2CAPCommandRejectReasonSignallingMTUExceeded = 1,
    /// Why a packet was rejected: invalid CID in request.
    kBluetoothL2CAPCommandRejectReasonInvalidCIDInRequest = 2
} BluetoothL2CAPCommandRejectReason;
/// How many bytes can be sent at once.
typedef uint16_t BluetoothL2CAPMTU;
/// For channels, the link timeout.
typedef uint16_t BluetoothL2CAPLinkTimeout;
/// For channels, the flush timeout.
typedef uint16_t BluetoothL2CAPFlushTimeout;

/// After what time packets that weren't sent are dropped.
enum {
    /// A time after which packets are dropped: use existing.
    kBluetoothL2CAPFlushTimeoutUseExisting = 0,
    /// A time after which packets are dropped: immediate.
    kBluetoothL2CAPFlushTimeoutImmediate = 1,
    /// A time after which packets are dropped: forever.
    kBluetoothL2CAPFlushTimeoutForever = 65535,
    /// A time after which packets are dropped: end.
    kBluetoothL2CAPFlushTimeoutEnd
};
struct BluetoothL2CAPQualityOfServiceOptions;
typedef struct BluetoothL2CAPQualityOfServiceOptions BluetoothL2CAPQualityOfServiceOptions;

/// What quality a channel wants.
struct BluetoothL2CAPQualityOfServiceOptions {
    /// Flags.
    uint8_t flags;
    /// What quality is wanted.
    uint8_t serviceType;
    /// How many bytes a second.
    uint32_t tokenRate;
    /// How many bytes at once.
    uint32_t tokenBucketSize;
    /// The most bytes a second.
    uint32_t peakBandwidth;
    /// The longest delay, in microseconds.
    uint32_t latency;
    /// How much the delay may differ, in microseconds.
    uint32_t delayVariation;
};
struct BluetoothL2CAPRetransmissionAndFlowControlOptions;
typedef struct BluetoothL2CAPRetransmissionAndFlowControlOptions BluetoothL2CAPRetransmissionAndFlowControlOptions;

/// How a channel sends lost frames again.
struct BluetoothL2CAPRetransmissionAndFlowControlOptions {
    /// Flags.
    uint8_t flags;
    /// How many frames can be under way.
    uint8_t txWindowSize;
    /// How often a frame is sent.
    uint8_t maxTransmit;
    /// When a frame is sent again, in milliseconds.
    uint16_t retransmissionTimeout;
    /// When to ask again, in milliseconds.
    uint16_t monitorTimeout;
    /// How many bytes a frame can have.
    uint16_t maxPDUPayloadSize;
};

/// Which part of a message a frame can have.
enum BluetoothL2CAPSegmentationAndReassembly {
    /// Which part of a message a frame has: unsegmented SDU.
    kBluetoothL2CAPSegmentationAndReassemblyUnsegmentedSDU = 0,
    /// Which part of a message a frame has: start of SDU.
    kBluetoothL2CAPSegmentationAndReassemblyStartOfSDU = 1,
    /// Which part of a message a frame has: end of SDU.
    kBluetoothL2CAPSegmentationAndReassemblyEndOfSDU = 2,
    /// Which part of a message a frame has: continuation of SDU.
    kBluetoothL2CAPSegmentationAndReassemblyContinuationOfSDU = 3
};
typedef enum BluetoothL2CAPSegmentationAndReassembly BluetoothL2CAPSegmentationAndReassembly;

enum {
    kBluetoothL2CAPInfoTypeMaxConnectionlessMTUSize = 1
};

enum {
    kBluetoothL2CAPPacketHeaderSize = 4
};
/// For channels, the byte count.
typedef uint16_t BluetoothL2CAPByteCount;
/// For channels, the command ID.
typedef uint8_t BluetoothL2CAPCommandID;
/// For channels, the command byte count.
typedef uint16_t BluetoothL2CAPCommandByteCount;

/// What can become of a connection.
typedef enum {
    /// What became of a connection: successful.
    kBluetoothL2CAPConnectionResultSuccessful = 0,
    /// What became of a connection: pending.
    kBluetoothL2CAPConnectionResultPending = 1,
    /// What became of a connection: refused PSM not supported.
    kBluetoothL2CAPConnectionResultRefusedPSMNotSupported = 2,
    /// What became of a connection: refused security block.
    kBluetoothL2CAPConnectionResultRefusedSecurityBlock = 3,
    /// What became of a connection: refused no resources.
    kBluetoothL2CAPConnectionResultRefusedNoResources = 4,
    /// What became of a connection: refused reserved.
    kBluetoothL2CAPConnectionResultRefusedReserved = 5,
    /// What became of a connection: refused invalid source CID.
    kBluetoothL2CAPConnectionResultRefusedInvalidSourceCID = 6,
    /// What became of a connection: refused source CID already allocated.
    kBluetoothL2CAPConnectionResultRefusedSourceCIDAlreadyAllocated = 7
} BluetoothL2CAPConnectionResult;

/// What a connection can wait for.
typedef enum {
    /// What a connection waits for: no info available.
    kBluetoothL2CAPConnectionStatusNoInfoAvailable = 0,
    /// What a connection waits for: authentication pending.
    kBluetoothL2CAPConnectionStatusAuthenticationPending = 1,
    /// What a connection waits for: authorization pending.
    kBluetoothL2CAPConnectionStatusAuthorizationPending = 2
} BluetoothL2CAPConnectionStatus;

/// What can become of a configuration.
typedef enum {
    /// What became of a configuration: success.
    kBluetoothL2CAPConfigurationResultSuccess = 0,
    /// What became of a configuration: unacceptable params.
    kBluetoothL2CAPConfigurationResultUnacceptableParams = 1,
    /// What became of a configuration: rejected.
    kBluetoothL2CAPConfigurationResultRejected = 2,
    /// What became of a configuration: unknown options.
    kBluetoothL2CAPConfigurationResultUnknownOptions = 3
} BluetoothL2CAPConfigurationResult;

/// What can be configured.
typedef enum {
    /// The option for MTU.
    kBluetoothL2CAPConfigurationOptionMTU = 1,
    /// The option for flush timeout.
    kBluetoothL2CAPConfigurationOptionFlushTimeout = 2,
    /// The option for qo s.
    kBluetoothL2CAPConfigurationOptionQoS = 3,
    /// The option for retransmission and flow control.
    kBluetoothL2CAPConfigurationOptionRetransmissionAndFlowControl = 4,
    /// The option for frame check sequence.
    kBluetoothL2CAPConfigurationOptionFrameCheckSequence = 5,
    /// The option for extended flow specification.
    kBluetoothL2CAPConfigurationOptionExtendedFlowSpecification = 6,
    /// The option for extended window size.
    kBluetoothL2CAPConfigurationOptionExtendedWindowSize = 7
} BluetoothL2CAPConfigurationOption;

enum {
    kBluetoothL2CAPConfigurationOptionMTULength = 2,
    kBluetoothL2CAPConfigurationOptionFlushTimeoutLength = 2,
    kBluetoothL2CAPConfigurationOptionQoSLength = 22,
    kBluetoothL2CAPConfigurationOptionRetransmissionAndFlowControlLength = 9
};

/// How a channel can send lost frames again.
typedef enum {
    /// The bit for basic L2 CAP mode.
    kBluetoothL2CAPConfigurationBasicL2CAPModeFlag = 0,
    /// The bit for retransmission mode.
    kBluetoothL2CAPConfigurationRetransmissionModeFlag = 1,
    /// The bit for flow control mode.
    kBluetoothL2CAPConfigurationFlowControlModeFlag = 2,
    /// The bit for enhanced retransmission mode.
    kBluetoothL2CAPConfigurationEnhancedRetransmissionMode = 3,
    /// The bit for streaming mode.
    kBluetoothL2CAPConfigurationStreamingMode = 4
} BluetoothL2CAPConfigurationRetransmissionAndFlowControlFlags;

/// What the other device can be asked.
typedef enum {
    /// Asks for connectionless MTU.
    kBluetoothL2CAPInformationTypeConnectionlessMTU = 1,
    /// Asks for extended features.
    kBluetoothL2CAPInformationTypeExtendedFeatures = 2,
    /// Asks for fixed channels supported.
    kBluetoothL2CAPInformationTypeFixedChannelsSupported = 3
} BluetoothL2CAPInformationType;

/// What such a question can lead to.
typedef enum {
    /// The answer to a question: success.
    kBluetoothL2CAPInformationResultSuccess = 0,
    /// The answer to a question: not supported.
    kBluetoothL2CAPInformationResultNotSupported = 1
} BluetoothL2CAPInformationResult;

/// What a device can do with channels, as bits.
typedef enum {
    /// The bit for no extended features.
    kBluetoothL2CAPInformationNoExtendedFeatures = 0,
    /// The bit for flow control mode.
    kBluetoothL2CAPInformationFlowControlMode = 1,
    /// The bit for retransmission mode.
    kBluetoothL2CAPInformationRetransmissionMode = 2,
    /// The bit for bidirectional qo s.
    kBluetoothL2CAPInformationBidirectionalQoS = 4,
    /// The bit for enhanced retransmission mode.
    kBluetoothL2CAPInformationEnhancedRetransmissionMode = 8,
    /// The bit for streaming mode.
    kBluetoothL2CAPInformationStreamingMode = 16,
    /// The bit for FCS option.
    kBluetoothL2CAPInformationFCSOption = 32,
    /// The bit for extended flow specification.
    kBluetoothL2CAPInformationExtendedFlowSpecification = 64,
    /// The bit for fixed channels.
    kBluetoothL2CAPInformationFixedChannels = 128,
    /// The bit for extended window size.
    kBluetoothL2CAPInformationExtendedWindowSize = 256,
    /// The bit for data without a connection.
    kBluetoothL2CAPUnicastConnectionlessDataReception = 512
} BluetoothL2CAPInformationExtendedFeaturesMask;

/// How firmly quality can be promised.
typedef enum {
    /// A promise of quality: no traffic.
    kBluetoothL2CAPQoSTypeNoTraffic = 0,
    /// A promise of quality: best effort.
    kBluetoothL2CAPQoSTypeBestEffort = 1,
    /// A promise of quality: guaranteed.
    kBluetoothL2CAPQoSTypeGuaranteed = 2
} BluetoothL2CAPQoSType;

/// The frames that carry no data.
typedef enum {
    /// A supervisory frame: receiver ready.
    kBluetoothL2CAPSupervisoryFuctionTypeReceiverReady = 0,
    /// A supervisory frame: reject.
    kBluetoothL2CAPSupervisoryFuctionTypeReject = 1,
    /// A supervisory frame: receiver not ready.
    kBluetoothL2CAPSupervisoryFuctionTypeReceiverNotReady = 2,
    /// A supervisory frame: selective reject.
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

/// The keys that are given while pairing, as bits.
enum BluetoothLESecurityManagerKeyDistributionFormat {
    /// The bit for the encryption key.
    kBluetoothLESecurityManagerEncryptionKey = (1 << 0L),
    /// The bit for the ID key.
    kBluetoothLESecurityManagerIDKey = (1 << 1L),
    /// The bit for the sign key.
    kBluetoothLESecurityManagerSignKey = (1 << 2L),
    /// The bit for the link key.
    kBluetoothLESecurityManagerLinkKey = (1 << 3L)
};

/// The packets for pairing over low energy.
typedef enum {
    /// A packet of the security manager: reserved.
    kBluetoothLESecurityManagerCommandCodeReserved = 0,
    /// A packet of the security manager: pairing request.
    kBluetoothLESecurityManagerCommandCodePairingRequest = 1,
    /// A packet of the security manager: pairing response.
    kBluetoothLESecurityManagerCommandCodePairingResponse = 2,
    /// A packet of the security manager: pairing confirm.
    kBluetoothLESecurityManagerCommandCodePairingConfirm = 3,
    /// A packet of the security manager: pairing random.
    kBluetoothLESecurityManagerCommandCodePairingRandom = 4,
    /// A packet of the security manager: pairing failed.
    kBluetoothLESecurityManagerCommandCodePairingFailed = 5,
    /// A packet of the security manager: encryption info.
    kBluetoothLESecurityManagerCommandCodeEncryptionInfo = 6,
    /// A packet of the security manager: master identification.
    kBluetoothLESecurityManagerCommandCodeMasterIdentification = 7,
    /// A packet of the security manager: identity info.
    kBluetoothLESecurityManagerCommandCodeIdentityInfo = 8,
    /// A packet of the security manager: identity address info.
    kBluetoothLESecurityManagerCommandCodeIdentityAddressInfo = 9,
    /// A packet of the security manager: signing info.
    kBluetoothLESecurityManagerCommandCodeSigningInfo = 10,
    /// A packet of the security manager: security request.
    kBluetoothLESecurityManagerCommandCodeSecurityRequest = 11,
    /// A packet of the security manager: pairing public key.
    kBluetoothLESecurityManagerCommandCodePairingPublicKey = 12,
    /// A packet of the security manager: pairing DH key check.
    kBluetoothLESecurityManagerCommandCodePairingDHKeyCheck = 13,
    /// A packet of the security manager: pairing keypress notification.
    kBluetoothLESecurityManagerCommandCodePairingKeypressNotification = 14,
    /// A packet of the security manager: reserved start.
    kBluetoothLESecurityManagerCommandCodeReservedStart = 15,
    /// A packet of the security manager: reserved end.
    kBluetoothLESecurityManagerCommandCodeReservedEnd = 255
} BluetoothLESecurityManagerCommandCode;

/// What a user can enter.
typedef enum {
    /// What a user can enter: no input.
    kBluetoothLESecurityManagerUserInputCapabilityNoInput = 1,
    /// What a user can enter: yes no.
    kBluetoothLESecurityManagerUserInputCapabilityYesNo = 2,
    /// What a user can enter: keyboard.
    kBluetoothLESecurityManagerUserInputCapabilityKeyboard = 3
} BluetoothLESecurityManagerUserInputCapability;

/// What a user can be shown.
typedef enum {
    /// What a user can be shown: no output.
    kBluetoothLESecurityManagerUserOutputCapabilityNoOutput = 1,
    /// What a user can be shown: numeric output.
    kBluetoothLESecurityManagerUserOutputCapabilityNumericOutput = 2
} BluetoothLESecurityManagerUserOutputCapability;

/// What a device can have for the user.
typedef enum {
    /// What the device has for the user: display only.
    kBluetoothLESecurityManagerIOCapabilityDisplayOnly = 0,
    /// What the device has for the user: display yes no.
    kBluetoothLESecurityManagerIOCapabilityDisplayYesNo = 1,
    /// What the device has for the user: keyboard only.
    kBluetoothLESecurityManagerIOCapabilityKeyboardOnly = 2,
    /// What the device has for the user: no input no output.
    kBluetoothLESecurityManagerIOCapabilityNoInputNoOutput = 3,
    /// What the device has for the user: keyboard display.
    kBluetoothLESecurityManagerIOCapabilityKeyboardDisplay = 4,
    /// What the device has for the user: reserved start.
    kBluetoothLESecurityManagerIOCapabilityReservedStart = 5,
    /// What the device has for the user: reserved end.
    kBluetoothLESecurityManagerIOCapabilityReservedEnd = 255
} BluetoothLESecurityManagerIOCapability;

/// Whether there is data from another way, such as a tag.
typedef enum {
    /// Whether there is data from another way: authentication data not present.
    kBluetoothLESecurityManagerOOBAuthenticationDataNotPresent = 0,
    /// Whether there is data from another way: authentication data present.
    kBluetoothLESecurityManagerOOBAuthenticationDataPresent = 1,
    /// Whether there is data from another way: data reserved start.
    kBluetoothLESecurityManagerOOBDataReservedStart = 2,
    /// Whether there is data from another way: data reserved end.
    kBluetoothLESecurityManagerOOBDataReservedEnd = 255
} BluetoothLESecurityManagerOOBData;

enum {
    kBluetoothLESecurityManagerNoBonding = 0,
    kBluetoothLESecurityManagerBonding = 1,
    kBluetoothLESecurityManagerReservedStart = 2,
    kBluetoothLESecurityManagerReservedEnd = 3
};

/// Why pairing can fail.
typedef enum {
    /// Why pairing failed: reserved.
    kBluetoothLESecurityManagerReasonCodeReserved = 0,
    /// Why pairing failed: passkey entry failed.
    kBluetoothLESecurityManagerReasonCodePasskeyEntryFailed = 1,
    /// Why pairing failed: OOB not availbale.
    kBluetoothLESecurityManagerReasonCodeOOBNotAvailbale = 2,
    /// Why pairing failed: authentication requirements.
    kBluetoothLESecurityManagerReasonCodeAuthenticationRequirements = 3,
    /// Why pairing failed: confirm value failed.
    kBluetoothLESecurityManagerReasonCodeConfirmValueFailed = 4,
    /// Why pairing failed: pairing not supported.
    kBluetoothLESecurityManagerReasonCodePairingNotSupported = 5,
    /// Why pairing failed: encryption key size.
    kBluetoothLESecurityManagerReasonCodeEncryptionKeySize = 6,
    /// Why pairing failed: command not supported.
    kBluetoothLESecurityManagerReasonCodeCommandNotSupported = 7,
    /// Why pairing failed: unspecified reason.
    kBluetoothLESecurityManagerReasonCodeUnspecifiedReason = 8,
    /// Why pairing failed: repeated attempts.
    kBluetoothLESecurityManagerReasonCodeRepeatedAttempts = 9,
    /// Why pairing failed: invalid parameters.
    kBluetoothLESecurityManagerReasonCodeInvalidParameters = 10,
    /// Why pairing failed: DH key check failed.
    kBluetoothLESecurityManagerReasonCodeDHKeyCheckFailed = 11,
    /// Why pairing failed: numeric comparison failed.
    kBluetoothLESecurityManagerReasonCodeNumericComparisonFailed = 12,
    /// Why pairing failed: BREDR pairing in progress.
    kBluetoothLESecurityManagerReasonCodeBREDRPairingInProgress = 13,
    /// Why pairing failed: cross transport key derivation generation not allowed.
    kBluetoothLESecurityManagerReasonCodeCrossTransportKeyDerivationGenerationNotAllowed = 14,
    /// Why pairing failed: reserved start.
    kBluetoothLESecurityManagerReasonCodeReservedStart = 15,
    /// Why pairing failed: reserved end.
    kBluetoothLESecurityManagerReasonCodeReservedEnd = 255
} BluetoothLESecurityManagerPairingFailedReasonCode;

/// What a user can do while typing a number.
typedef enum {
    /// What the user did while typing: passkey entry started.
    kBluetoothLESecurityManagerNotificationTypePasskeyEntryStarted = 0,
    /// What the user did while typing: passkey digit entered.
    kBluetoothLESecurityManagerNotificationTypePasskeyDigitEntered = 1,
    /// What the user did while typing: passkey digit erased.
    kBluetoothLESecurityManagerNotificationTypePasskeyDigitErased = 2,
    /// What the user did while typing: passkey cleared.
    kBluetoothLESecurityManagerNotificationTypePasskeyCleared = 3,
    /// What the user did while typing: passkey entry completed.
    kBluetoothLESecurityManagerNotificationTypePasskeyEntryCompleted = 4,
    /// What the user did while typing: reserved start.
    kBluetoothLESecurityManagerNotificationTypeReservedStart = 5,
    /// What the user did while typing: reserved end.
    kBluetoothLESecurityManagerNotificationTypeReservedEnd = 255
} BluetoothLESecurityManagerKeypressNotificationType;

/// The packets for using other radios, such as Wi-Fi.
typedef enum {
    /// A packet of the manager of other radios: reserved.
    kBluetoothAMPManagerCodeReserved = 0,
    /// A packet of the manager of other radios: AMP command reject.
    kBluetoothAMPManagerCodeAMPCommandReject = 1,
    /// A packet of the manager of other radios: AMP discover request.
    kBluetoothAMPManagerCodeAMPDiscoverRequest = 2,
    /// A packet of the manager of other radios: AMP discover response.
    kBluetoothAMPManagerCodeAMPDiscoverResponse = 3,
    /// A packet of the manager of other radios: AMP change notify.
    kBluetoothAMPManagerCodeAMPChangeNotify = 4,
    /// A packet of the manager of other radios: AMP change response.
    kBluetoothAMPManagerCodeAMPChangeResponse = 5,
    /// A packet of the manager of other radios: AMP get info request.
    kBluetoothAMPManagerCodeAMPGetInfoRequest = 6,
    /// A packet of the manager of other radios: AMP get info response.
    kBluetoothAMPManagerCodeAMPGetInfoResponse = 7,
    /// A packet of the manager of other radios: AMP get assoc request.
    kBluetoothAMPManagerCodeAMPGetAssocRequest = 8,
    /// A packet of the manager of other radios: AMP get assoc response.
    kBluetoothAMPManagerCodeAMPGetAssocResponse = 9,
    /// A packet of the manager of other radios: AMP create physical link request.
    kBluetoothAMPManagerCodeAMPCreatePhysicalLinkRequest = 10,
    /// A packet of the manager of other radios: AMP create physical link response.
    kBluetoothAMPManagerCodeAMPCreatePhysicalLinkResponse = 11,
    /// A packet of the manager of other radios: AMP disconnect physical link request.
    kBluetoothAMPManagerCodeAMPDisconnectPhysicalLinkRequest = 12,
    /// A packet of the manager of other radios: AMP disconnect physical link response.
    kBluetoothAMPManagerCodeAMPDisconnectPhysicalLinkResponse = 13
} BluetoothAMPManagerCode;

/// Why such a packet can be rejected.
typedef enum {
    /// Why a packet was rejected: command not recognized.
    kBluetoothAMPManagerCommandRejectReasonCommandNotRecognized = 0
} BluetoothAMPCommandRejectReason;

/// How another radio can be.
typedef enum {
    /// How a radio is: powered down.
    kBluetoothAMPManagerDiscoverResponseControllerStatusPoweredDown = 0,
    /// How a radio is: bluetooth only.
    kBluetoothAMPManagerDiscoverResponseControllerStatusBluetoothOnly = 1,
    /// How a radio is: no capacity.
    kBluetoothAMPManagerDiscoverResponseControllerStatusNoCapacity = 2,
    /// How a radio is: low capacity.
    kBluetoothAMPManagerDiscoverResponseControllerStatusLowCapacity = 3,
    /// How a radio is: medium capacity.
    kBluetoothAMPManagerDiscoverResponseControllerStatusMediumCapacity = 4,
    /// How a radio is: high capacity.
    kBluetoothAMPManagerDiscoverResponseControllerStatusHighCapacity = 5,
    /// How a radio is: full capacity.
    kBluetoothAMPManagerDiscoverResponseControllerStatusFullCapacity = 6
} BluetoothAMPDiscoverResponseControllerStatus;

/// Whether asking about a radio worked.
typedef enum {
    /// The answer to get info: success.
    kBluetoothAMPManagerGetInfoResponseSuccess = 0,
    /// The answer to get info: invalid controller ID.
    kBluetoothAMPManagerGetInfoResponseInvalidControllerID = 1
} BluetoothAMPGetInfoResponseStatus;

/// Whether asking how to reach a radio worked.
typedef enum {
    /// The answer to get assoc: success.
    kBluetoothAMPManagerGetAssocResponseSuccess = 0,
    /// The answer to get assoc: invalid controller ID.
    kBluetoothAMPManagerGetAssocResponseInvalidControllerID = 1
} BluetoothAMPGetAssocResponseStatus;

/// Whether connecting over a radio worked.
typedef enum {
    /// The answer to create physical link: success.
    kBluetoothAMPManagerCreatePhysicalLinkResponseSuccess = 0,
    /// The answer to create physical link: invalid controller ID.
    kBluetoothAMPManagerCreatePhysicalLinkResponseInvalidControllerID = 1,
    /// The answer to create physical link: unable to start link creation.
    kBluetoothAMPManagerCreatePhysicalLinkResponseUnableToStartLinkCreation = 2,
    /// The answer to create physical link: collision occurred.
    kBluetoothAMPManagerCreatePhysicalLinkResponseCollisionOccurred = 3,
    /// The answer to create physical link: AMP disconnected physical link request received.
    kBluetoothAMPManagerCreatePhysicalLinkResponseAMPDisconnectedPhysicalLinkRequestReceived = 4,
    /// The answer to create physical link: physical link already exists.
    kBluetoothAMPManagerCreatePhysicalLinkResponsePhysicalLinkAlreadyExists = 5,
    /// The answer to create physical link: security violation.
    kBluetoothAMPManagerCreatePhysicalLinkResponseSecurityViolation = 6
} BluetoothAMPCreatePhysicalLinkResponseStatus;

/// Whether ending such a connection worked.
typedef enum {
    /// The answer to disconnect physical link: success.
    kBluetoothAMPManagerDisconnectPhysicalLinkResponseSuccess = 0,
    /// The answer to disconnect physical link: invalid controller ID.
    kBluetoothAMPManagerDisconnectPhysicalLinkResponseInvalidControllerID = 1,
    /// The answer to disconnect physical link: no physical link.
    kBluetoothAMPManagerDisconnectPhysicalLinkResponseNoPhysicalLink = 2
} BluetoothAMPDisconnectPhysicalLinkResponseStatus;
/// For the controller, the command op code group.
typedef uint8_t BluetoothHCICommandOpCodeGroup;
/// For the controller, the command op code command.
typedef uint16_t BluetoothHCICommandOpCodeCommand;
/// For the controller, the command op code.
typedef uint16_t BluetoothHCICommandOpCode;
/// For the controller, the vendor command selector.
typedef uint32_t BluetoothHCIVendorCommandSelector;

/// The numbers of the commands and their groups.
enum {
    /// No command.
    kBluetoothHCIOpCodeNoOp = 0,
    /// The group of commands for no op.
    kBluetoothHCICommandGroupNoOp = 0,
    /// The command: no op.
    kBluetoothHCICommandNoOp = 0,
    /// The group of commands for link control.
    kBluetoothHCICommandGroupLinkControl = 1,
    /// The command: inquiry.
    kBluetoothHCICommandInquiry = 1,
    /// The command: inquiry cancel.
    kBluetoothHCICommandInquiryCancel = 2,
    /// The command: periodic inquiry mode.
    kBluetoothHCICommandPeriodicInquiryMode = 3,
    /// The command: exit periodic inquiry mode.
    kBluetoothHCICommandExitPeriodicInquiryMode = 4,
    /// The command: create connection.
    kBluetoothHCICommandCreateConnection = 5,
    /// The command: disconnect.
    kBluetoothHCICommandDisconnect = 6,
    /// The command: add SCO connection.
    kBluetoothHCICommandAddSCOConnection = 7,
    /// The command: create connection cancel.
    kBluetoothHCICommandCreateConnectionCancel = 8,
    /// The command: accept connection request.
    kBluetoothHCICommandAcceptConnectionRequest = 9,
    /// The command: reject connection request.
    kBluetoothHCICommandRejectConnectionRequest = 10,
    /// The command: link key request reply.
    kBluetoothHCICommandLinkKeyRequestReply = 11,
    /// The command: link key request negative reply.
    kBluetoothHCICommandLinkKeyRequestNegativeReply = 12,
    /// The command: PIN code request reply.
    kBluetoothHCICommandPINCodeRequestReply = 13,
    /// The command: PIN code request negative reply.
    kBluetoothHCICommandPINCodeRequestNegativeReply = 14,
    /// The command: change connection packet type.
    kBluetoothHCICommandChangeConnectionPacketType = 15,
    /// The command: authentication requested.
    kBluetoothHCICommandAuthenticationRequested = 17,
    /// The command: set connection encryption.
    kBluetoothHCICommandSetConnectionEncryption = 19,
    /// The command: change connection link key.
    kBluetoothHCICommandChangeConnectionLinkKey = 21,
    /// The command: master link key.
    kBluetoothHCICommandMasterLinkKey = 23,
    /// The command: remote name request.
    kBluetoothHCICommandRemoteNameRequest = 25,
    /// The command: read remote supported features.
    kBluetoothHCICommandReadRemoteSupportedFeatures = 27,
    /// The command: read remote extended features.
    kBluetoothHCICommandReadRemoteExtendedFeatures = 28,
    /// The command: read remote version information.
    kBluetoothHCICommandReadRemoteVersionInformation = 29,
    /// The command: read clock offset.
    kBluetoothHCICommandReadClockOffset = 31,
    /// The command: remote name request cancel.
    kBluetoothHCICommandRemoteNameRequestCancel = 26,
    /// The command: read LMP handle.
    kBluetoothHCICommandReadLMPHandle = 32,
    /// The command: setup synchronous connection.
    kBluetoothHCICommandSetupSynchronousConnection = 40,
    /// The command: accept synchronous connection request.
    kBluetoothHCICommandAcceptSynchronousConnectionRequest = 41,
    /// The command: reject synchronous connection request.
    kBluetoothHCICommandRejectSynchronousConnectionRequest = 42,
    /// The command: IO capability request reply.
    kBluetoothHCICommandIOCapabilityRequestReply = 43,
    /// The command: user confirmation request reply.
    kBluetoothHCICommandUserConfirmationRequestReply = 44,
    /// The command: user confirmation request negative reply.
    kBluetoothHCICommandUserConfirmationRequestNegativeReply = 45,
    /// The command: user passkey request reply.
    kBluetoothHCICommandUserPasskeyRequestReply = 46,
    /// The command: user passkey request negative reply.
    kBluetoothHCICommandUserPasskeyRequestNegativeReply = 47,
    /// The command: remote OOB data request reply.
    kBluetoothHCICommandRemoteOOBDataRequestReply = 48,
    /// The command: remote OOB data request negative reply.
    kBluetoothHCICommandRemoteOOBDataRequestNegativeReply = 51,
    /// The command: IO capability request negative reply.
    kBluetoothHCICommandIOCapabilityRequestNegativeReply = 52,
    /// The command: enhanced setup synchronous connection.
    kBluetoothHCICommandEnhancedSetupSynchronousConnection = 61,
    /// The command: enhanced accept synchronous connection request.
    kBluetoothHCICommandEnhancedAcceptSynchronousConnectionRequest = 62,
    /// The command: truncated page.
    kBluetoothHCICommandTruncatedPage = 63,
    /// The command: truncated page cancel.
    kBluetoothHCICommandTruncatedPageCancel = 64,
    /// The command: set connectionless peripheral broadcast.
    kBluetoothHCICommandSetConnectionlessPeripheralBroadcast = 65,
    /// The command: set connectionless peripheral broadcast receive.
    kBluetoothHCICommandSetConnectionlessPeripheralBroadcastReceive = 66,
    /// The command: start synchronization train.
    kBluetoothHCICommandStartSynchronizationTrain = 67,
    /// The command: receive synchronization train.
    kBluetoothHCICommandReceiveSynchronizationTrain = 68,
    /// The command: remote OOB extended data request reply.
    kBluetoothHCICommandRemoteOOBExtendedDataRequestReply = 69,
    /// The command: set connectionless slave broadcast.
    kBluetoothHCICommandSetConnectionlessSlaveBroadcast __attribute__((deprecated("No longer supported."))) = kBluetoothHCICommandSetConnectionlessPeripheralBroadcast,
    /// The command: set connectionless slave broadcast receive.
    kBluetoothHCICommandSetConnectionlessSlaveBroadcastReceive __attribute__((deprecated("No longer supported."))) = kBluetoothHCICommandSetConnectionlessPeripheralBroadcastReceive,
    /// The group of commands for link policy.
    kBluetoothHCICommandGroupLinkPolicy = 2,
    /// The command: hold mode.
    kBluetoothHCICommandHoldMode = 1,
    /// The command: sniff mode.
    kBluetoothHCICommandSniffMode = 3,
    /// The command: exit sniff mode.
    kBluetoothHCICommandExitSniffMode = 4,
    /// The command: park mode.
    kBluetoothHCICommandParkMode = 5,
    /// The command: exit park mode.
    kBluetoothHCICommandExitParkMode = 6,
    /// The command: qo s setup.
    kBluetoothHCICommandQoSSetup = 7,
    /// The command: role discovery.
    kBluetoothHCICommandRoleDiscovery = 9,
    /// The command: switch role.
    kBluetoothHCICommandSwitchRole = 11,
    /// The command: read link policy settings.
    kBluetoothHCICommandReadLinkPolicySettings = 12,
    /// The command: write link policy settings.
    kBluetoothHCICommandWriteLinkPolicySettings = 13,
    /// The command: read default link policy settings.
    kBluetoothHCICommandReadDefaultLinkPolicySettings = 14,
    /// The command: write default link policy settings.
    kBluetoothHCICommandWriteDefaultLinkPolicySettings = 15,
    /// The command: flow specification.
    kBluetoothHCICommandFlowSpecification = 16,
    /// The command: sniff subrating.
    kBluetoothHCICommandSniffSubrating = 17,
    /// The command: accept sniff request.
    kBluetoothHCICommandAcceptSniffRequest = 49,
    /// The command: reject sniff request.
    kBluetoothHCICommandRejectSniffRequest = 50,
    /// The group of commands for host controller.
    kBluetoothHCICommandGroupHostController = 3,
    /// The command: set event mask.
    kBluetoothHCICommandSetEventMask = 1,
    /// The command: reset.
    kBluetoothHCICommandReset = 3,
    /// The command: set event filter.
    kBluetoothHCICommandSetEventFilter = 5,
    /// The command: flush.
    kBluetoothHCICommandFlush = 8,
    /// The command: read PIN type.
    kBluetoothHCICommandReadPINType = 9,
    /// The command: write PIN type.
    kBluetoothHCICommandWritePINType = 10,
    /// The command: create new unit key.
    kBluetoothHCICommandCreateNewUnitKey = 11,
    /// The command: read stored link key.
    kBluetoothHCICommandReadStoredLinkKey = 13,
    /// The command: write stored link key.
    kBluetoothHCICommandWriteStoredLinkKey = 17,
    /// The command: delete stored link key.
    kBluetoothHCICommandDeleteStoredLinkKey = 18,
    /// The command: change local name.
    kBluetoothHCICommandChangeLocalName = 19,
    /// The command: read local name.
    kBluetoothHCICommandReadLocalName = 20,
    /// The command: read connection accept timeout.
    kBluetoothHCICommandReadConnectionAcceptTimeout = 21,
    /// The command: write connection accept timeout.
    kBluetoothHCICommandWriteConnectionAcceptTimeout = 22,
    /// The command: read page timeout.
    kBluetoothHCICommandReadPageTimeout = 23,
    /// The command: write page timeout.
    kBluetoothHCICommandWritePageTimeout = 24,
    /// The command: read scan enable.
    kBluetoothHCICommandReadScanEnable = 25,
    /// The command: write scan enable.
    kBluetoothHCICommandWriteScanEnable = 26,
    /// The command: read page scan activity.
    kBluetoothHCICommandReadPageScanActivity = 27,
    /// The command: write page scan activity.
    kBluetoothHCICommandWritePageScanActivity = 28,
    /// The command: read inquiry scan activity.
    kBluetoothHCICommandReadInquiryScanActivity = 29,
    /// The command: write inquiry scan activity.
    kBluetoothHCICommandWriteInquiryScanActivity = 30,
    /// The command: read authentication enable.
    kBluetoothHCICommandReadAuthenticationEnable = 31,
    /// The command: write authentication enable.
    kBluetoothHCICommandWriteAuthenticationEnable = 32,
    /// The command: read encryption mode.
    kBluetoothHCICommandReadEncryptionMode = 33,
    /// The command: write encryption mode.
    kBluetoothHCICommandWriteEncryptionMode = 34,
    /// The command: read class of device.
    kBluetoothHCICommandReadClassOfDevice = 35,
    /// The command: write class of device.
    kBluetoothHCICommandWriteClassOfDevice = 36,
    /// The command: read voice setting.
    kBluetoothHCICommandReadVoiceSetting = 37,
    /// The command: write voice setting.
    kBluetoothHCICommandWriteVoiceSetting = 38,
    /// The command: read automatic flush timeout.
    kBluetoothHCICommandReadAutomaticFlushTimeout = 39,
    /// The command: write automatic flush timeout.
    kBluetoothHCICommandWriteAutomaticFlushTimeout = 40,
    /// The command: read number of broadcast retransmissions.
    kBluetoothHCICommandReadNumberOfBroadcastRetransmissions = 41,
    /// The command: write number of broadcast retransmissions.
    kBluetoothHCICommandWriteNumberOfBroadcastRetransmissions = 42,
    /// The command: read hold mode activity.
    kBluetoothHCICommandReadHoldModeActivity = 43,
    /// The command: write hold mode activity.
    kBluetoothHCICommandWriteHoldModeActivity = 44,
    /// The command: read transmit power level.
    kBluetoothHCICommandReadTransmitPowerLevel = 45,
    /// The command: read SCO flow control enable.
    kBluetoothHCICommandReadSCOFlowControlEnable = 46,
    /// The command: write SCO flow control enable.
    kBluetoothHCICommandWriteSCOFlowControlEnable = 47,
    /// The command: set host controller to host flow control.
    kBluetoothHCICommandSetHostControllerToHostFlowControl = 49,
    /// The command: host buffer size.
    kBluetoothHCICommandHostBufferSize = 51,
    /// The command: host number of completed packets.
    kBluetoothHCICommandHostNumberOfCompletedPackets = 53,
    /// The command: read link supervision timeout.
    kBluetoothHCICommandReadLinkSupervisionTimeout = 54,
    /// The command: write link supervision timeout.
    kBluetoothHCICommandWriteLinkSupervisionTimeout = 55,
    /// The command: read number of supported IAC.
    kBluetoothHCICommandReadNumberOfSupportedIAC = 56,
    /// The command: read current IACLAP.
    kBluetoothHCICommandReadCurrentIACLAP = 57,
    /// The command: write current IACLAP.
    kBluetoothHCICommandWriteCurrentIACLAP = 58,
    /// The command: read page scan period mode.
    kBluetoothHCICommandReadPageScanPeriodMode = 59,
    /// The command: write page scan period mode.
    kBluetoothHCICommandWritePageScanPeriodMode = 60,
    /// The command: read page scan mode.
    kBluetoothHCICommandReadPageScanMode = 61,
    /// The command: write page scan mode.
    kBluetoothHCICommandWritePageScanMode = 62,
    /// The command: set AFH classification.
    kBluetoothHCICommandSetAFHClassification = 63,
    /// The command: read inquiry scan type.
    kBluetoothHCICommandReadInquiryScanType = 66,
    /// The command: write inquiry scan type.
    kBluetoothHCICommandWriteInquiryScanType = 67,
    /// The command: read inquiry mode.
    kBluetoothHCICommandReadInquiryMode = 68,
    /// The command: write inquiry mode.
    kBluetoothHCICommandWriteInquiryMode = 69,
    /// The command: read page scan type.
    kBluetoothHCICommandReadPageScanType = 70,
    /// The command: write page scan type.
    kBluetoothHCICommandWritePageScanType = 71,
    /// The command: read AFH channel assessment mode.
    kBluetoothHCICommandReadAFHChannelAssessmentMode = 72,
    /// The command: write AFH channel assessment mode.
    kBluetoothHCICommandWriteAFHChannelAssessmentMode = 73,
    /// The command: read extended inquiry response.
    kBluetoothHCICommandReadExtendedInquiryResponse = 81,
    /// The command: write extended inquiry response.
    kBluetoothHCICommandWriteExtendedInquiryResponse = 82,
    /// The command: refresh encryption key.
    kBluetoothHCICommandRefreshEncryptionKey = 83,
    /// The command: read simple pairing mode.
    kBluetoothHCICommandReadSimplePairingMode = 85,
    /// The command: write simple pairing mode.
    kBluetoothHCICommandWriteSimplePairingMode = 86,
    /// The command: read local OOB data.
    kBluetoothHCICommandReadLocalOOBData = 87,
    /// The command: read inquiry response transmit power.
    kBluetoothHCICommandReadInquiryResponseTransmitPower = 88,
    /// The command: write inquiry response transmit power.
    kBluetoothHCICommandWriteInquiryResponseTransmitPower = 89,
    /// The command: send keypress notification.
    kBluetoothHCICommandSendKeypressNotification = 96,
    /// The command: read default erroneous data reporting.
    kBluetoothHCICommandReadDefaultErroneousDataReporting = 90,
    /// The command: write default erroneous data reporting.
    kBluetoothHCICommandWriteDefaultErroneousDataReporting = 91,
    /// The command: enhanced flush.
    kBluetoothHCICommandEnhancedFlush = 95,
    /// The command: read logical link accept timeout.
    kBluetoothHCICommandReadLogicalLinkAcceptTimeout = 97,
    /// The command: write logical link accept timeout.
    kBluetoothHCICommandWriteLogicalLinkAcceptTimeout = 98,
    /// The command: set event mask page two.
    kBluetoothHCICommandSetEventMaskPageTwo = 99,
    /// The command: read location data.
    kBluetoothHCICommandReadLocationData = 100,
    /// The command: write location data.
    kBluetoothHCICommandWriteLocationData = 101,
    /// The command: read flow control mode.
    kBluetoothHCICommandReadFlowControlMode = 102,
    /// The command: write flow control mode.
    kBluetoothHCICommandWriteFlowControlMode = 103,
    /// The command: read enhanced transmit power level.
    kBluetoothHCICommandReadEnhancedTransmitPowerLevel = 104,
    /// The command: read best effort flush timeout.
    kBluetoothHCICommandReadBestEffortFlushTimeout = 105,
    /// The command: write best effort flush timeout.
    kBluetoothHCICommandWriteBestEffortFlushTimeout = 106,
    /// The command: short range mode.
    kBluetoothHCICommandShortRangeMode = 107,
    /// The command: read LE host supported.
    kBluetoothHCICommandReadLEHostSupported = 108,
    /// The command: write LE host supported.
    kBluetoothHCICommandWriteLEHostSupported = 109,
    /// The command: set MWS channel parameters.
    kBluetoothHCICommandSetMWSChannelParameters = 110,
    /// The command: set external frame configuration.
    kBluetoothHCICommandSetExternalFrameConfiguration = 111,
    /// The command: set MWS signaling.
    kBluetoothHCICommandSetMWSSignaling = 112,
    /// The command: set MWS transport layer.
    kBluetoothHCICommandSetMWSTransportLayer = 113,
    /// The command: set MWS scan frequency table.
    kBluetoothHCICommandSetMWSScanFrequencyTable = 114,
    /// The command: set MWSPATTERN configuration.
    kBluetoothHCICommandSetMWSPATTERNConfiguration = 115,
    /// The command: set reserved LTADDR.
    kBluetoothHCICommandSetReservedLTADDR = 116,
    /// The command: delete reserved LTADDR.
    kBluetoothHCICommandDeleteReservedLTADDR = 117,
    /// The command: set connectionless peripheral broadcast data.
    kBluetoothHCICommandSetConnectionlessPeripheralBroadcastData = 118,
    /// The command: read synchronization train parameters.
    kBluetoothHCICommandReadSynchronizationTrainParameters = 119,
    /// The command: write synchronization train parameters.
    kBluetoothHCICommandWriteSynchronizationTrainParameters = 120,
    /// The command: read secure connections host support.
    kBluetoothHCICommandReadSecureConnectionsHostSupport = 121,
    /// The command: write secure connections host support.
    kBluetoothHCICommandWriteSecureConnectionsHostSupport = 122,
    /// The command: read authenticated payload timeout.
    kBluetoothHCICommandReadAuthenticatedPayloadTimeout = 123,
    /// The command: write authenticated payload timeout.
    kBluetoothHCICommandWriteAuthenticatedPayloadTimeout = 124,
    /// The command: read local OOB extended data.
    kBluetoothHCICommandReadLocalOOBExtendedData = 125,
    /// The command: read extended page timeout.
    kBluetoothHCICommandReadExtendedPageTimeout = 126,
    /// The command: write extended page timeout.
    kBluetoothHCICommandWriteExtendedPageTimeout = 127,
    /// The command: read extended inquiry length.
    kBluetoothHCICommandReadExtendedInquiryLength = 128,
    /// The command: write extended inquiry length.
    kBluetoothHCICommandWriteExtendedInquiryLength = 129,
    /// The command: set connectionless slave broadcast data.
    kBluetoothHCICommandSetConnectionlessSlaveBroadcastData __attribute__((deprecated("No longer supported."))) = kBluetoothHCICommandSetConnectionlessPeripheralBroadcastData,
    /// The group of commands for informational.
    kBluetoothHCICommandGroupInformational = 4,
    /// The command: read local version information.
    kBluetoothHCICommandReadLocalVersionInformation = 1,
    /// The command: read local supported commands.
    kBluetoothHCICommandReadLocalSupportedCommands = 2,
    /// The command: read local supported features.
    kBluetoothHCICommandReadLocalSupportedFeatures = 3,
    /// The command: read local extended features.
    kBluetoothHCICommandReadLocalExtendedFeatures = 4,
    /// The command: read buffer size.
    kBluetoothHCICommandReadBufferSize = 5,
    /// The command: read country code.
    kBluetoothHCICommandReadCountryCode = 7,
    /// The command: read device address.
    kBluetoothHCICommandReadDeviceAddress = 9,
    /// The command: read data block size.
    kBluetoothHCICommandReadDataBlockSize = 10,
    /// The command: read local supported codecs.
    kBluetoothHCICommandReadLocalSupportedCodecs = 11,
    /// The group of commands for status.
    kBluetoothHCICommandGroupStatus = 5,
    /// The command: read failed contact counter.
    kBluetoothHCICommandReadFailedContactCounter = 1,
    /// The command: reset failed contact counter.
    kBluetoothHCICommandResetFailedContactCounter = 2,
    /// The command: get link quality.
    kBluetoothHCICommandGetLinkQuality = 3,
    /// The command: read RSSI.
    kBluetoothHCICommandReadRSSI = 5,
    /// The command: read AFH mappings.
    kBluetoothHCICommandReadAFHMappings = 6,
    /// The command: read clock.
    kBluetoothHCICommandReadClock = 7,
    /// The command: read encryption key size.
    kBluetoothHCICommandReadEncryptionKeySize = 8,
    /// The command: read local AMP info.
    kBluetoothHCICommandReadLocalAMPInfo = 9,
    /// The command: read local AMPASSOC.
    kBluetoothHCICommandReadLocalAMPASSOC = 10,
    /// The command: write remote AMPASSOC.
    kBluetoothHCICommandWriteRemoteAMPASSOC = 11,
    /// The command: get MWS transport layer configuration.
    kBluetoothHCICommandGetMWSTransportLayerConfiguration = 12,
    /// The command: set triggered clock capture.
    kBluetoothHCICommandSetTriggeredClockCapture = 13,
    /// The group of commands for testing.
    kBluetoothHCICommandGroupTesting = 6,
    /// The command: read loopback mode.
    kBluetoothHCICommandReadLoopbackMode = 1,
    /// The command: write loopback mode.
    kBluetoothHCICommandWriteLoopbackMode = 2,
    /// The command: enable device under test mode.
    kBluetoothHCICommandEnableDeviceUnderTestMode = 3,
    /// The command: write simple pairing debug mode.
    kBluetoothHCICommandWriteSimplePairingDebugMode = 4,
    /// The command: enable AMP receiver reports.
    kBluetoothHCICommandEnableAMPReceiverReports = 7,
    /// The command: AMP test end.
    kBluetoothHCICommandAMPTestEnd = 8,
    /// The command: AMP test.
    kBluetoothHCICommandAMPTest = 9,
    /// The group of commands for low energy.
    kBluetoothHCICommandGroupLowEnergy = 8,
    /// The low energy command: set event mask.
    kBluetoothHCICommandLESetEventMask = 1,
    /// The low energy command: read buffer size.
    kBluetoothHCICommandLEReadBufferSize = 2,
    /// The low energy command: read local supported features.
    kBluetoothHCICommandLEReadLocalSupportedFeatures = 3,
    /// The low energy command: set random address.
    kBluetoothHCICommandLESetRandomAddress = 5,
    /// The low energy command: set advertising parameters.
    kBluetoothHCICommandLESetAdvertisingParameters = 6,
    /// The low energy command: read advertising channel tx power.
    kBluetoothHCICommandLEReadAdvertisingChannelTxPower = 7,
    /// The low energy command: set advertising data.
    kBluetoothHCICommandLESetAdvertisingData = 8,
    /// The low energy command: set scan response data.
    kBluetoothHCICommandLESetScanResponseData = 9,
    /// The low energy command: set advertise enable.
    kBluetoothHCICommandLESetAdvertiseEnable = 10,
    /// The low energy command: set scan parameters.
    kBluetoothHCICommandLESetScanParameters = 11,
    /// The low energy command: set scan enable.
    kBluetoothHCICommandLESetScanEnable = 12,
    /// The low energy command: create connection.
    kBluetoothHCICommandLECreateConnection = 13,
    /// The low energy command: create connection cancel.
    kBluetoothHCICommandLECreateConnectionCancel = 14,
    /// The low energy command: read white list size.
    kBluetoothHCICommandLEReadWhiteListSize = 15,
    /// The low energy command: clear white list.
    kBluetoothHCICommandLEClearWhiteList = 16,
    /// The low energy command: add device to white list.
    kBluetoothHCICommandLEAddDeviceToWhiteList = 17,
    /// The low energy command: remove device from white list.
    kBluetoothHCICommandLERemoveDeviceFromWhiteList = 18,
    /// The low energy command: connection update.
    kBluetoothHCICommandLEConnectionUpdate = 19,
    /// The low energy command: set host channel classification.
    kBluetoothHCICommandLESetHostChannelClassification = 20,
    /// The low energy command: read channel map.
    kBluetoothHCICommandLEReadChannelMap = 21,
    /// The low energy command: read remote used features.
    kBluetoothHCICommandLEReadRemoteUsedFeatures = 22,
    /// The low energy command: encrypt.
    kBluetoothHCICommandLEEncrypt = 23,
    /// The low energy command: rand.
    kBluetoothHCICommandLERand = 24,
    /// The low energy command: start encryption.
    kBluetoothHCICommandLEStartEncryption = 25,
    /// The low energy command: long term key request reply.
    kBluetoothHCICommandLELongTermKeyRequestReply = 26,
    /// The low energy command: long term key request negative reply.
    kBluetoothHCICommandLELongTermKeyRequestNegativeReply = 27,
    /// The low energy command: read supported states.
    kBluetoothHCICommandLEReadSupportedStates = 28,
    /// The low energy command: receiver test.
    kBluetoothHCICommandLEReceiverTest = 29,
    /// The low energy command: transmitter test.
    kBluetoothHCICommandLETransmitterTest = 30,
    /// The low energy command: test end.
    kBluetoothHCICommandLETestEnd = 31,
    /// The low energy command: remote connection parameter request reply.
    kBluetoothHCICommandLERemoteConnectionParameterRequestReply = 32,
    /// The low energy command: remote connection parameter request negative reply.
    kBluetoothHCICommandLERemoteConnectionParameterRequestNegativeReply = 33,
    /// The low energy command: set data length.
    kBluetoothHCICommandLESetDataLength = 34,
    /// The low energy command: read suggested default data length.
    kBluetoothHCICommandLEReadSuggestedDefaultDataLength = 35,
    /// The low energy command: write suggested default data length.
    kBluetoothHCICommandLEWriteSuggestedDefaultDataLength = 36,
    /// The low energy command: read local P256 public key.
    kBluetoothHCICommandLEReadLocalP256PublicKey = 37,
    /// The low energy command: generate DH key.
    kBluetoothHCICommandLEGenerateDHKey = 38,
    /// The low energy command: add device to resolving list.
    kBluetoothHCICommandLEAddDeviceToResolvingList = 39,
    /// The low energy command: remove device from resolving list.
    kBluetoothHCICommandLERemoveDeviceFromResolvingList = 40,
    /// The low energy command: clear resolving list.
    kBluetoothHCICommandLEClearResolvingList = 41,
    /// The low energy command: read resolving list size.
    kBluetoothHCICommandLEReadResolvingListSize = 42,
    /// The low energy command: read peer resolvable address.
    kBluetoothHCICommandLEReadPeerResolvableAddress = 43,
    /// The low energy command: read local resolvable address.
    kBluetoothHCICommandLEReadLocalResolvableAddress = 44,
    /// The low energy command: set address resolution enable.
    kBluetoothHCICommandLESetAddressResolutionEnable = 45,
    /// The low energy command: set resolvable private address timeout.
    kBluetoothHCICommandLESetResolvablePrivateAddressTimeout = 46,
    /// The low energy command: read maximum data length.
    kBluetoothHCICommandLEReadMaximumDataLength = 47,
    /// The low energy command: read phy.
    kBluetoothHCICommandLEReadPhy = 48,
    /// The low energy command: set default phy.
    kBluetoothHCICommandLESetDefaultPhy = 49,
    /// The low energy command: set phy.
    kBluetoothHCICommandLESetPhy = 50,
    /// The low energy command: enhanced receiver test.
    kBluetoothHCICommandLEEnhancedReceiverTest = 51,
    /// The low energy command: enhanced transmitter test.
    kBluetoothHCICommandLEEnhancedTransmitterTest = 52,
    /// The low energy command: set advertising set random address.
    kBluetoothHCICommandLESetAdvertisingSetRandomAddress = 53,
    /// The low energy command: set extended advertising parameters.
    kBluetoothHCICommandLESetExtendedAdvertisingParameters = 54,
    /// The low energy command: set extended advertising data.
    kBluetoothHCICommandLESetExtendedAdvertisingData = 55,
    /// The low energy command: set extended scan response data.
    kBluetoothHCICommandLESetExtendedScanResponseData = 56,
    /// The low energy command: set extended advertising enable command.
    kBluetoothHCICommandLESetExtendedAdvertisingEnableCommand = 57,
    /// The low energy command: read maximum advertising data length.
    kBluetoothHCICommandLEReadMaximumAdvertisingDataLength = 58,
    /// The low energy command: read numberof supported advertising sets.
    kBluetoothHCICommandLEReadNumberofSupportedAdvertisingSets = 59,
    /// The low energy command: remove advertising set.
    kBluetoothHCICommandLERemoveAdvertisingSet = 60,
    /// The low energy command: clear advertising sets.
    kBluetoothHCICommandLEClearAdvertisingSets = 61,
    /// The low energy command: set periodic advertising parameters.
    kBluetoothHCICommandLESetPeriodicAdvertisingParameters = 62,
    /// The low energy command: set periodic advertising data.
    kBluetoothHCICommandLESetPeriodicAdvertisingData = 63,
    /// The low energy command: set periodic advertising enable.
    kBluetoothHCICommandLESetPeriodicAdvertisingEnable = 64,
    /// The low energy command: set extended scan parameters.
    kBluetoothHCICommandLESetExtendedScanParameters = 65,
    /// The low energy command: set extended scan enable.
    kBluetoothHCICommandLESetExtendedScanEnable = 66,
    /// The low energy command: extended create connection.
    kBluetoothHCICommandLEExtendedCreateConnection = 67,
    /// The low energy command: periodic advertising create sync.
    kBluetoothHCICommandLEPeriodicAdvertisingCreateSync = 68,
    /// The low energy command: periodic advertising create sync cancel.
    kBluetoothHCICommandLEPeriodicAdvertisingCreateSyncCancel = 69,
    /// The low energy command: periodic advertising terminate sync.
    kBluetoothHCICommandLEPeriodicAdvertisingTerminateSync = 70,
    /// The low energy command: add device to periodic advertiser list.
    kBluetoothHCICommandLEAddDeviceToPeriodicAdvertiserList = 71,
    /// The low energy command: remove device from periodic advertiser list.
    kBluetoothHCICommandLERemoveDeviceFromPeriodicAdvertiserList = 72,
    /// The low energy command: clear periodic advertiser list.
    kBluetoothHCICommandLEClearPeriodicAdvertiserList = 73,
    /// The low energy command: read periodic advertiser list size.
    kBluetoothHCICommandLEReadPeriodicAdvertiserListSize = 74,
    /// The low energy command: read transmit power.
    kBluetoothHCICommandLEReadTransmitPower = 75,
    /// The low energy command: read RF path compensation.
    kBluetoothHCICommandLEReadRFPathCompensation = 76,
    /// The low energy command: write RF path compensation.
    kBluetoothHCICommandLEWriteRFPathCompensation = 77,
    /// The low energy command: set privacy mode.
    kBluetoothHCICommandLESetPrivacyMode = 78,
    /// The group of commands for logo testing.
    kBluetoothHCICommandGroupLogoTesting = 62,
    /// The group of commands for vendor specific.
    kBluetoothHCICommandGroupVendorSpecific = 63,
    /// The group of commands for max.
    kBluetoothHCICommandGroupMax = 64,
    /// The command: max.
    kBluetoothHCICommandMax = 1023
};
/// For the controller, the qo s flags.
typedef uint8_t BluetoothHCIQoSFlags;
/// For the controller, the param byte count.
typedef uint8_t BluetoothHCIParamByteCount;
/// For the controller, the ACL data byte count.
typedef uint16_t BluetoothHCIACLDataByteCount;
/// For the controller, the SCO data byte count.
typedef uint8_t BluetoothHCISCODataByteCount;
/// For the controller, the inquiry length.
typedef uint8_t BluetoothHCIInquiryLength;
/// For the controller, the response count.
typedef uint8_t BluetoothHCIResponseCount;
/// For the controller, the country code.
typedef uint8_t BluetoothHCICountryCode;
/// For the controller, the mode interval.
typedef uint16_t BluetoothHCIModeInterval;
/// For the controller, the sniff attempt count.
typedef uint16_t BluetoothHCISniffAttemptCount;
/// For the controller, the sniff timeout.
typedef uint16_t BluetoothHCISniffTimeout;
/// For the controller, the park mode beacon interval.
typedef uint16_t BluetoothHCIParkModeBeaconInterval;
/// The max slots.
typedef uint8_t BluetoothMaxSlots;
/// The manufacturer name.
typedef uint16_t BluetoothManufacturerName;
/// The LMP version.
typedef uint8_t BluetoothLMPVersion;
/// The LMP subversion.
typedef uint16_t BluetoothLMPSubversion;
/// For the controller, the connection mode.
typedef uint8_t BluetoothHCIConnectionMode;

/// How a connection can be.
enum BluetoothHCIConnectionModes {
    /// How a connection is: active mode.
    kConnectionActiveMode = 0,
    /// How a connection is: hold mode.
    kConnectionHoldMode = 1,
    /// How a connection is: sniff mode.
    kConnectionSniffMode = 2,
    /// How a connection is: park mode.
    kConnectionParkMode = 3,
    /// How a connection is: mode reserved for future use.
    kConnectionModeReservedForFutureUse = 4
};
struct BluetoothHCISupportedCommands;
typedef struct BluetoothHCISupportedCommands BluetoothHCISupportedCommands;

/// The commands that a controller knows, as bits.
struct BluetoothHCISupportedCommands {
    /// The bytes.
    uint8_t data[64];
};
struct BluetoothHCISupportedFeatures;
typedef struct BluetoothHCISupportedFeatures BluetoothHCISupportedFeatures;

/// What a controller can do, as bits.
struct BluetoothHCISupportedFeatures {
    /// The bytes.
    uint8_t data[8];
};
/// For the controller, the LE supported features.
typedef struct BluetoothHCISupportedFeatures BluetoothHCILESupportedFeatures;
/// For the controller, the LE used features.
typedef struct BluetoothHCISupportedFeatures BluetoothHCILEUsedFeatures;
/// For the controller, the page number.
typedef uint8_t BluetoothHCIPageNumber;
struct BluetoothHCIExtendedFeaturesInfo;
typedef struct BluetoothHCIExtendedFeaturesInfo BluetoothHCIExtendedFeaturesInfo;

/// One page of what a device can do.
struct BluetoothHCIExtendedFeaturesInfo {
    /// The page of features.
    BluetoothHCIPageNumber page;
    /// The last page there is.
    BluetoothHCIPageNumber maxPage;
    /// The bytes.
    uint8_t data[8];
};

/// What a device can do over low energy.
enum BluetoothLEFeatureBits {
    /// The device supports LE encryption.
    kBluetoothLEFeatureLEEncryption = (1 << 0L),
    /// The device supports connection params request procedure.
    kBluetoothLEFeatureConnectionParamsRequestProcedure = (1 << 1L),
    /// The device supports extended reject indication.
    kBluetoothLEFeatureExtendedRejectIndication = (1 << 2L),
    /// The device supports peripheral initiated features exchange.
    kBluetoothLEFeaturePeripheralInitiatedFeaturesExchange = (1 << 3L),
    /// The device supports LE ping.
    kBluetoothLEFeatureLEPing = (1 << 4L),
    /// The device supports LE data packet length extension.
    kBluetoothLEFeatureLEDataPacketLengthExtension = (1 << 5L),
    /// The device supports LL privacy.
    kBluetoothLEFeatureLLPrivacy = (1 << 6L),
    /// The device supports extended scanner filter policies.
    kBluetoothLEFeatureExtendedScannerFilterPolicies = (1 << 7L),
    /// The device supports slave initiated features exchange.
    kBluetoothLEFeatureSlaveInitiatedFeaturesExchange __attribute__((deprecated("No longer supported."))) = kBluetoothLEFeaturePeripheralInitiatedFeaturesExchange
};

/// What a device can do. Each number is a bit in a byte.
enum BluetoothFeatureBits {
    /// The device supports three slot packets.
    kBluetoothFeatureThreeSlotPackets = (1 << 0L),
    /// The device supports five slot packets.
    kBluetoothFeatureFiveSlotPackets = (1 << 1L),
    /// The device supports encryption.
    kBluetoothFeatureEncryption = (1 << 2L),
    /// The device supports slot offset.
    kBluetoothFeatureSlotOffset = (1 << 3L),
    /// The device supports timing accuracy.
    kBluetoothFeatureTimingAccuracy = (1 << 4L),
    /// The device supports switch roles.
    kBluetoothFeatureSwitchRoles = (1 << 5L),
    /// The device supports hold mode.
    kBluetoothFeatureHoldMode = (1 << 6L),
    /// The device supports sniff mode.
    kBluetoothFeatureSniffMode = (1 << 7L),
    /// The device supports park mode.
    kBluetoothFeatureParkMode = (1 << 0L),
    /// The device supports RSSI.
    kBluetoothFeatureRSSI = (1 << 1L),
    /// The device supports power control requests.
    kBluetoothFeaturePowerControlRequests = (1 << 1L),
    /// The device supports channel quality.
    kBluetoothFeatureChannelQuality = (1 << 2L),
    /// The device supports SCO link.
    kBluetoothFeatureSCOLink = (1 << 3L),
    /// The device supports HV2 packets.
    kBluetoothFeatureHV2Packets = (1 << 4L),
    /// The device supports HV3 packets.
    kBluetoothFeatureHV3Packets = (1 << 5L),
    /// The device supports u law log.
    kBluetoothFeatureULawLog = (1 << 6L),
    /// The device supports a law log.
    kBluetoothFeatureALawLog = (1 << 7L),
    /// The device supports CVSD.
    kBluetoothFeatureCVSD = (1 << 0L),
    /// The device supports paging scheme.
    kBluetoothFeaturePagingScheme = (1 << 1L),
    /// The device supports power control.
    kBluetoothFeaturePowerControl = (1 << 2L),
    /// The device supports transparent SCO data.
    kBluetoothFeatureTransparentSCOData = (1 << 3L),
    /// The device supports flow control lag bit0.
    kBluetoothFeatureFlowControlLagBit0 = (1 << 4L),
    /// The device supports flow control lag bit1.
    kBluetoothFeatureFlowControlLagBit1 = (1 << 5L),
    /// The device supports flow control lag bit2.
    kBluetoothFeatureFlowControlLagBit2 = (1 << 6L),
    /// The device supports broadcast encryption.
    kBluetoothFeatureBroadcastEncryption = (1 << 7L),
    /// The device supports scatter mode.
    kBluetoothFeatureScatterMode = (1 << 0L),
    /// The device supports enhanced data rate ACL2 mbps mode.
    kBluetoothFeatureEnhancedDataRateACL2MbpsMode = (1 << 1L),
    /// The device supports enhanced data rate ACL3 mbps mode.
    kBluetoothFeatureEnhancedDataRateACL3MbpsMode = (1 << 2L),
    /// The device supports enhanced inquiry scan.
    kBluetoothFeatureEnhancedInquiryScan = (1 << 3L),
    /// The device supports interlaced inquiry scan.
    kBluetoothFeatureInterlacedInquiryScan = (1 << 4L),
    /// The device supports interlaced page scan.
    kBluetoothFeatureInterlacedPageScan = (1 << 5L),
    /// The device supports RSSI with inquiry result.
    kBluetoothFeatureRSSIWithInquiryResult = (1 << 6L),
    /// The device supports extended SCO link.
    kBluetoothFeatureExtendedSCOLink = (1 << 7L),
    /// The device supports EV4 packets.
    kBluetoothFeatureEV4Packets = (1 << 0L),
    /// The device supports EV5 packets.
    kBluetoothFeatureEV5Packets = (1 << 1L),
    /// The device supports absence masks.
    kBluetoothFeatureAbsenceMasks = (1 << 2L),
    /// The device supports AFH capable peripheral.
    kBluetoothFeatureAFHCapablePeripheral = (1 << 3L),
    /// The device supports AFH classification peripheral.
    kBluetoothFeatureAFHClassificationPeripheral = (1 << 4L),
    /// The device supports alias auhentication.
    kBluetoothFeatureAliasAuhentication = (1 << 5L),
    /// The device supports LE supported controller.
    kBluetoothFeatureLESupportedController = (1 << 6L),
    /// The device supports 3 slot enhanced data rate ACL packets.
    kBluetoothFeature3SlotEnhancedDataRateACLPackets = (1 << 7L),
    /// The device supports AFH capable slave.
    kBluetoothFeatureAFHCapableSlave __attribute__((deprecated("No longer supported."))) = kBluetoothFeatureAFHCapablePeripheral,
    /// The device supports AFH classification slave.
    kBluetoothFeatureAFHClassificationSlave __attribute__((deprecated("No longer supported."))) = kBluetoothFeatureAFHClassificationPeripheral,
    /// The device supports 5 slot enhanced data rate ACL packets.
    kBluetoothFeature5SlotEnhancedDataRateACLPackets = (1 << 0L),
    /// The device supports sniff subrating.
    kBluetoothFeatureSniffSubrating = (1 << 1L),
    /// The device supports pause encryption.
    kBluetoothFeaturePauseEncryption = (1 << 2L),
    /// The device supports AFH capable master.
    kBluetoothFeatureAFHCapableMaster = (1 << 3L),
    /// The device supports AFH classification master.
    kBluetoothFeatureAFHClassificationMaster = (1 << 4L),
    /// The device supports enhanced data ratee SCO2 mbps mode.
    kBluetoothFeatureEnhancedDataRateeSCO2MbpsMode = (1 << 5L),
    /// The device supports enhanced data ratee SCO3 mbps mode.
    kBluetoothFeatureEnhancedDataRateeSCO3MbpsMode = (1 << 6L),
    /// The device supports 3 slot enhanced data ratee SCO packets.
    kBluetoothFeature3SlotEnhancedDataRateeSCOPackets = (1 << 7L),
    /// The device supports extended inquiry response.
    kBluetoothFeatureExtendedInquiryResponse = (1 << 0L),
    /// The device supports secure simple pairing.
    kBluetoothFeatureSecureSimplePairing = (1 << 3L),
    /// The device supports encapsulated PDU.
    kBluetoothFeatureEncapsulatedPDU = (1 << 4L),
    /// The device supports erroneous data reporting.
    kBluetoothFeatureErroneousDataReporting = (1 << 5L),
    /// The device supports non flushable packet boundary flag.
    kBluetoothFeatureNonFlushablePacketBoundaryFlag = (1 << 6L),
    /// The device supports link supervision timeout changed event.
    kBluetoothFeatureLinkSupervisionTimeoutChangedEvent = (1 << 0L),
    /// The device supports inquiry transmission power level.
    kBluetoothFeatureInquiryTransmissionPowerLevel = (1 << 1L),
    /// The device supports extended features.
    kBluetoothFeatureExtendedFeatures = (1 << 7L),
    /// The device supports simple secure pairing host mode.
    kBluetoothExtendedFeatureSimpleSecurePairingHostMode = (1 << 0L),
    /// The device supports LE supported host mode.
    kBluetoothExtendedFeatureLESupportedHostMode = (1 << 1L),
    /// The device supports LE and BREDR to same device host mode.
    kBluetoothExtendedFeatureLEAndBREDRToSameDeviceHostMode = (1 << 2L),
    /// The device supports secure connections host mode.
    KBluetoothExtendedFeatureSecureConnectionsHostMode = (1 << 3L),
    /// The device supports secure connections controller support.
    kBluetoothExtendedFeatureSecureConnectionsControllerSupport = (1 << 0L),
    /// The device supports ping.
    kBluetoothExtendedFeaturePing = (1 << 1L),
    /// The device supports reserved.
    kBluetoothExtendedFeatureReserved = (1 << 2L),
    /// The device supports train nudging.
    kBluetoothExtendedFeatureTrainNudging = (1 << 3L),
    /// The device supports slot availability mask.
    kBluetoothExtendedFeatureSlotAvailabilityMask = (1 << 4L)
};
struct BluetoothEventFilterCondition;
typedef struct BluetoothEventFilterCondition BluetoothEventFilterCondition;

/// Which devices to send events about.
struct BluetoothEventFilterCondition {
    /// The bytes.
    uint8_t data[7];
};
/// For the controller, the failed contact count.
typedef uint16_t BluetoothHCIFailedContactCount;
struct BluetoothHCIFailedContactInfo;
typedef struct BluetoothHCIFailedContactInfo BluetoothHCIFailedContactInfo;

/// How often a device didn't answer.
struct BluetoothHCIFailedContactInfo {
    /// How many there are.
    BluetoothHCIFailedContactCount count;
    /// The connection.
    BluetoothConnectionHandle handle;
};
/// For the controller, the RSSI value.
typedef SInt8 BluetoothHCIRSSIValue;
struct BluetoothHCIRSSIInfo;
typedef struct BluetoothHCIRSSIInfo BluetoothHCIRSSIInfo;

/// How strong the signal of a connection is.
struct BluetoothHCIRSSIInfo {
    /// The connection.
    BluetoothConnectionHandle handle;
    /// How strong the signal is.
    BluetoothHCIRSSIValue RSSIValue;
};
/// For the controller, the link quality.
typedef uint8_t BluetoothHCILinkQuality;
struct BluetoothHCILinkQualityInfo;
typedef struct BluetoothHCILinkQualityInfo BluetoothHCILinkQualityInfo;

/// How good a connection is.
struct BluetoothHCILinkQualityInfo {
    /// The connection.
    BluetoothConnectionHandle handle;
    /// How good the connection is, up to 255.
    BluetoothHCILinkQuality qualityValue;
};
/// For the controller, the encryption key size.
typedef uint8_t BluetoothHCIEncryptionKeySize;
struct BluetoothHCIEncryptionKeySizeInfo;
typedef struct BluetoothHCIEncryptionKeySizeInfo BluetoothHCIEncryptionKeySizeInfo;

/// How long the key of a connection is.
struct BluetoothHCIEncryptionKeySizeInfo {
    /// The connection.
    BluetoothConnectionHandle handle;
    /// How many bytes the key has.
    BluetoothHCIEncryptionKeySize keySize;
};
/// For the controller, the role.
typedef uint8_t BluetoothHCIRole;
struct BluetoothHCIRoleInfo;
typedef struct BluetoothHCIRoleInfo BluetoothHCIRoleInfo;

/// The role in a connection.
struct BluetoothHCIRoleInfo {
    /// The role.
    uint8_t role;
    /// The connection.
    BluetoothConnectionHandle handle;
};

/// The roles in a connection.
enum BluetoothHCIRoles {
    /// The device is the central.
    kBluetoothHCICentralRole = 0,
    /// The device is the peripheral.
    kBluetoothHCIPeripheralRole = 1,
    /// The device is the master.
    kBluetoothHCIMasterRole __attribute__((deprecated("No longer supported."))) = kBluetoothHCICentralRole,
    /// The device is the slave.
    kBluetoothHCISlaveRole __attribute__((deprecated("No longer supported."))) = kBluetoothHCIPeripheralRole
};
/// For the controller, the link policy settings.
typedef uint16_t BluetoothHCILinkPolicySettings;

/// What can be allowed on a connection, as bits.
enum BluetoothHCILinkPolicySettingsValues {
    /// Nothing is allowed.
    kDisableAllLMModes = 0,
    /// The roles may be changed.
    kEnableCentralPeripheralSwitch = 1,
    /// The connection may pause.
    kEnableHoldMode = 2,
    /// The connection may listen now and then only.
    kEnableSniffMode = 4,
    /// The connection may be parked.
    kEnableParkMode = 8,
    /// Not used.
    kReservedForFutureUse = 16,
    /// The roles may be changed, under an older name.
    kEnableMasterSlaveSwitch __attribute__((deprecated("No longer supported."))) = kEnableCentralPeripheralSwitch
};
struct BluetoothHCILinkPolicySettingsInfo;
typedef struct BluetoothHCILinkPolicySettingsInfo BluetoothHCILinkPolicySettingsInfo;

/// What is allowed on a connection.
struct BluetoothHCILinkPolicySettingsInfo {
    /// What is allowed.
    BluetoothHCILinkPolicySettings settings;
    /// The connection.
    BluetoothConnectionHandle handle;
};
struct BluetoothHCIQualityOfServiceSetupParams;
typedef struct BluetoothHCIQualityOfServiceSetupParams BluetoothHCIQualityOfServiceSetupParams;

/// What quality a connection wants.
struct BluetoothHCIQualityOfServiceSetupParams {
    /// Flags.
    uint8_t flags;
    /// What quality is wanted.
    uint8_t serviceType;
    /// How many bytes a second.
    uint32_t tokenRate;
    /// The most bytes a second.
    uint32_t peakBandwidth;
    /// The longest delay, in microseconds.
    uint32_t latency;
    /// How much the delay may differ, in microseconds.
    uint32_t delayVariation;
};
struct BluetoothHCISetupSynchronousConnectionParams;
typedef struct BluetoothHCISetupSynchronousConnectionParams BluetoothHCISetupSynchronousConnectionParams;

/// How to open an audio connection.
struct BluetoothHCISetupSynchronousConnectionParams {
    /// For what is transmit: the bandwidth.
    uint32_t transmitBandwidth;
    /// For what is receive: the bandwidth.
    uint32_t receiveBandwidth;
    /// The longest delay, in milliseconds.
    uint16_t maxLatency;
    /// How audio is coded.
    uint16_t voiceSetting;
    /// How often lost audio is sent again.
    uint8_t retransmissionEffort;
    /// Which packets can be used.
    uint16_t packetType;
};
struct BluetoothHCIAcceptSynchronousConnectionRequestParams;
typedef struct BluetoothHCIAcceptSynchronousConnectionRequestParams BluetoothHCIAcceptSynchronousConnectionRequestParams;

/// How to take an audio connection.
struct BluetoothHCIAcceptSynchronousConnectionRequestParams {
    /// For what is transmit: the bandwidth.
    uint32_t transmitBandwidth;
    /// For what is receive: the bandwidth.
    uint32_t receiveBandwidth;
    /// The longest delay, in milliseconds.
    uint16_t maxLatency;
    /// How audio is coded.
    uint16_t contentFormat;
    /// How often lost audio is sent again.
    uint8_t retransmissionEffort;
    /// Which packets can be used.
    uint16_t packetType;
};
struct BluetoothHCIEnhancedSetupSynchronousConnectionParams;
typedef struct BluetoothHCIEnhancedSetupSynchronousConnectionParams BluetoothHCIEnhancedSetupSynchronousConnectionParams;

/// How to open an audio connection, with its codecs.
struct BluetoothHCIEnhancedSetupSynchronousConnectionParams {
    /// For what is transmit: the bandwidth.
    uint32_t transmitBandwidth;
    /// For what is receive: the bandwidth.
    uint32_t receiveBandwidth;
    /// For what is transmit: the coding format.
    uint64_t transmitCodingFormat;
    /// For what is receive: the coding format.
    uint64_t receiveCodingFormat;
    /// For what is transmit: the codec frame size.
    uint16_t transmitCodecFrameSize;
    /// For what is receive: the codec frame size.
    uint16_t receiveCodecFrameSize;
    /// For what is input: the bandwidth.
    uint32_t inputBandwidth;
    /// For what is output: the bandwidth.
    uint32_t outputBandwidth;
    /// For what is input: the coding format.
    uint64_t inputCodingFormat;
    /// For what is output: the coding format.
    uint64_t outputCodingFormat;
    /// For what is input: the coded data size.
    uint16_t inputCodedDataSize;
    /// For what is output: the coded data size.
    uint16_t outputCodedDataSize;
    /// For what is input: the PCM data format.
    uint8_t inputPCMDataFormat;
    /// For what is output: the PCM data format.
    uint8_t outputPCMDataFormat;
    /// For what is input: the PCM sample payload MSB position.
    uint8_t inputPCMSamplePayloadMSBPosition;
    /// For what is output: the PCM sample payload MSB position.
    uint8_t outputPCMSamplePayloadMSBPosition;
    /// For what is input: the data path.
    uint8_t inputDataPath;
    /// For what is output: the data path.
    uint8_t outputDataPath;
    /// For what is input: the transport unit size.
    uint8_t inputTransportUnitSize;
    /// For what is output: the transport unit size.
    uint8_t outputTransportUnitSize;
    /// The longest delay, in milliseconds.
    uint16_t maxLatency;
    /// Which packets can be used.
    uint16_t packetType;
    /// How often lost audio is sent again.
    uint8_t retransmissionEffort;
};
struct BluetoothHCIEnhancedAcceptSynchronousConnectionRequestParams;
typedef struct BluetoothHCIEnhancedAcceptSynchronousConnectionRequestParams BluetoothHCIEnhancedAcceptSynchronousConnectionRequestParams;

/// How to take an audio connection, with its codecs.
struct BluetoothHCIEnhancedAcceptSynchronousConnectionRequestParams {
    /// For what is transmit: the bandwidth.
    uint32_t transmitBandwidth;
    /// For what is receive: the bandwidth.
    uint32_t receiveBandwidth;
    /// For what is transmit: the coding format.
    uint64_t transmitCodingFormat;
    /// For what is receive: the coding format.
    uint64_t receiveCodingFormat;
    /// For what is transmit: the codec frame size.
    uint16_t transmitCodecFrameSize;
    /// For what is receive: the codec frame size.
    uint16_t receiveCodecFrameSize;
    /// For what is input: the bandwidth.
    uint32_t inputBandwidth;
    /// For what is output: the bandwidth.
    uint32_t outputBandwidth;
    /// For what is input: the coding format.
    uint64_t inputCodingFormat;
    /// For what is output: the coding format.
    uint64_t outputCodingFormat;
    /// For what is input: the coded data size.
    uint16_t inputCodedDataSize;
    /// For what is output: the coded data size.
    uint16_t outputCodedDataSize;
    /// For what is input: the PCM data format.
    uint8_t inputPCMDataFormat;
    /// For what is output: the PCM data format.
    uint8_t outputPCMDataFormat;
    /// For what is input: the PCM sample payload MSB position.
    uint8_t inputPCMSamplePayloadMSBPosition;
    /// For what is output: the PCM sample payload MSB position.
    uint8_t outputPCMSamplePayloadMSBPosition;
    /// For what is input: the data path.
    uint8_t inputDataPath;
    /// For what is output: the data path.
    uint8_t outputDataPath;
    /// For what is input: the transport unit size.
    uint8_t inputTransportUnitSize;
    /// For what is output: the transport unit size.
    uint8_t outputTransportUnitSize;
    /// The longest delay, in milliseconds.
    uint16_t maxLatency;
    /// Which packets can be used.
    uint16_t packetType;
    /// How often lost audio is sent again.
    uint8_t retransmissionEffort;
};
/// For the controller, the loopback mode.
typedef uint8_t BluetoothHCILoopbackMode;

/// Where data can be sent back for a test.
enum {
    /// Where data is sent back for a test: off.
    kBluetoothHCILoopbackModeOff = 0,
    /// Where data is sent back for a test: local.
    kBluetoothHCILoopbackModeLocal = 1,
    /// Where data is sent back for a test: remote.
    kBluetoothHCILoopbackModeRemote = 2
};
struct BluetoothReadClockInfo;
typedef struct BluetoothReadClockInfo BluetoothReadClockInfo;

/// The time of a connection.
struct BluetoothReadClockInfo {
    /// The connection.
    BluetoothConnectionHandle handle;
    /// The time, in units of the radio's clock.
    uint32_t clock;
    /// How far off that can be.
    uint16_t accuracy;
};
struct BluetoothHCIEventFlowSpecificationData;
typedef struct BluetoothHCIEventFlowSpecificationData BluetoothHCIEventFlowSpecificationData;

/// What quality a connection got.
struct BluetoothHCIEventFlowSpecificationData {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// Flags.
    uint8_t flags;
    /// Whether sending or receiving is meant.
    uint8_t flowDirection;
    /// What quality is wanted.
    uint8_t serviceType;
    /// How many bytes a second.
    uint32_t tokenRate;
    /// How many bytes at once.
    uint32_t tokenBucketSize;
    /// The most bytes a second.
    uint32_t peakBandwidth;
    /// The longest delay, in microseconds.
    uint32_t accessLatency;
};
/// For the controller, the operation ID.
typedef uint32_t BluetoothHCIOperationID;
/// For the controller, the event ID.
typedef uint32_t BluetoothHCIEventID;
/// For the controller, the data ID.
typedef uint32_t BluetoothHCIDataID;
/// For the controller, the signal ID.
typedef uint32_t BluetoothHCISignalID;
/// For the controller, the transport ID.
typedef uint32_t BluetoothHCITransportID;
/// For the controller, the transport command ID.
typedef uint32_t BluetoothHCITransportCommandID;
/// For the controller, the request ID.
typedef uint32_t BluetoothHCIRequestID;
struct BluetoothHCIVersionInfo;
typedef struct BluetoothHCIVersionInfo BluetoothHCIVersionInfo;

/// The versions of a controller.
struct BluetoothHCIVersionInfo {
    /// Who made it, as a company number.
    BluetoothManufacturerName manufacturerName;
    /// The version of its link manager.
    BluetoothLMPVersion lmpVersion;
    /// The closer version of its link manager.
    BluetoothLMPSubversion lmpSubVersion;
    /// The version of its commands.
    uint8_t hciVersion;
    /// The closer version of its commands.
    uint16_t hciRevision;
};
struct BluetoothHCIBufferSize;
typedef struct BluetoothHCIBufferSize BluetoothHCIBufferSize;

/// How much a controller can keep.
struct BluetoothHCIBufferSize {
    /// How many bytes a packet of data can have.
    uint16_t ACLDataPacketLength;
    /// How many bytes a packet of audio can have.
    uint8_t SCODataPacketLength;
    /// How many packets of data it can keep.
    uint16_t totalNumACLDataPackets;
    /// How many packets of audio it can keep.
    uint16_t totalNumSCODataPackets;
};
struct BluetoothHCILEBufferSize;
typedef struct BluetoothHCILEBufferSize BluetoothHCILEBufferSize;

/// How much a controller can keep for low energy.
struct BluetoothHCILEBufferSize {
    /// How many bytes a packet of data can have.
    uint16_t ACLDataPacketLength;
    /// How many packets of data it can keep.
    uint8_t totalNumACLDataPackets;
};
/// For the controller, the connection accept timeout.
typedef uint16_t BluetoothHCIConnectionAcceptTimeout;
/// For the controller, the page timeout.
typedef uint16_t BluetoothHCIPageTimeout;

/// Times to wait.
enum BluetoothHCITimeoutValues {
    /// How long to call a device if nothing else is said.
    kDefaultPageTimeout = 10000
};
/// For the controller, the num link keys deleted.
typedef uint16_t BluetoothHCINumLinkKeysDeleted;
/// For the controller, the num link keys to write.
typedef uint8_t BluetoothHCINumLinkKeysToWrite;
/// For the controller, the delete stored link key flag.
typedef uint8_t BluetoothHCIDeleteStoredLinkKeyFlag;

/// Which keys to delete.
enum BluetoothHCIDeleteStoredLinkKeyFlags {
    /// Delete the key of one device.
    kDeleteKeyForSpecifiedDeviceOnly = 0,
    /// Delete all keys.
    kDeleteAllStoredLinkKeys = 1
};
/// For the controller, the read stored link keys flag.
typedef uint8_t BluetoothHCIReadStoredLinkKeysFlag;

/// Which keys to read.
enum BluetoothHCIReadStoredLinkKeysFlags {
    /// Read the key of one device.
    kReturnLinkKeyForSpecifiedDeviceOnly = 0,
    /// Read all keys.
    kReadAllStoredLinkKeys = 1
};
struct BluetoothHCIStoredLinkKeysInfo;
typedef struct BluetoothHCIStoredLinkKeysInfo BluetoothHCIStoredLinkKeysInfo;

/// How many keys a controller keeps.
struct BluetoothHCIStoredLinkKeysInfo {
    /// How many keys were read.
    uint16_t numLinkKeysRead;
    /// How many keys it can keep.
    uint16_t maxNumLinkKeysAllowedInDevice;
};
/// For the controller, the page scan mode.
typedef uint8_t BluetoothHCIPageScanMode;

/// How a device can listen for calls.
enum BluetoothHCIPageScanModes {
    /// The way that all devices know.
    kMandatoryPageScanMode = 0,
    /// Way 1 that some devices know.
    kOptionalPageScanMode1 = 1,
    /// Way 2 that some devices know.
    kOptionalPageScanMode2 = 2,
    /// Way 3 that some devices know.
    kOptionalPageScanMode3 = 3
};
/// For the controller, the page scan period mode.
typedef uint8_t BluetoothHCIPageScanPeriodMode;

/// How long a device can listen after an inquiry.
enum BluetoothHCIPageScanPeriodModes {
    /// Period 0.
    kP0Mode = 0,
    /// Period 1.
    kP1Mode = 1,
    /// Period 2.
    kP2Mode = 2
};
/// For the controller, the page scan enable state.
typedef uint8_t BluetoothHCIPageScanEnableState;

/// Whether a device can be found and called.
enum BluetoothHCIPageScanEnableStates {
    /// The device can't be found or called.
    kNoScansEnabled = 0,
    /// The device can be found, but not called.
    kInquiryScanEnabledPageScanDisabled = 1,
    /// The device can be called, but not found.
    kInquiryScanDisabledPageScanEnabled = 2,
    /// The device can be found and called.
    kInquiryScanEnabledPageScanEnabled = 3
};
struct BluetoothHCIScanActivity;
typedef struct BluetoothHCIScanActivity BluetoothHCIScanActivity;

/// How often and how long a device listens.
struct BluetoothHCIScanActivity {
    /// How often it listens.
    uint16_t scanInterval;
    /// How long it listens each time.
    uint16_t scanWindow;
};
struct BluetoothHCIInquiryAccessCode;
typedef struct BluetoothHCIInquiryAccessCode BluetoothHCIInquiryAccessCode;

/// An address that inquiries are sent to, of 3 bytes.
struct BluetoothHCIInquiryAccessCode {
    /// The bytes.
    uint8_t data[3];
};
/// For the controller, the inquiry access code count.
typedef uint8_t BluetoothHCIInquiryAccessCodeCount;
struct BluetoothHCICurrentInquiryAccessCodes;
typedef struct BluetoothHCICurrentInquiryAccessCodes BluetoothHCICurrentInquiryAccessCodes;

/// The inquiries that a controller answers.
struct BluetoothHCICurrentInquiryAccessCodes {
    /// How many there are.
    BluetoothHCIInquiryAccessCodeCount count;
    /// The codes.
    BluetoothHCIInquiryAccessCode *codes;
};

enum {
    kMaximumNumberOfInquiryAccessCodes = 64
};
struct BluetoothHCICurrentInquiryAccessCodesForWrite;
typedef struct BluetoothHCICurrentInquiryAccessCodesForWrite BluetoothHCICurrentInquiryAccessCodesForWrite;

/// The inquiries that a controller is to answer.
struct BluetoothHCICurrentInquiryAccessCodesForWrite {
    /// How many there are.
    BluetoothHCIInquiryAccessCodeCount count;
    /// The codes.
    uint8_t codes[192];
};
struct BluetoothHCILinkSupervisionTimeout;
typedef struct BluetoothHCILinkSupervisionTimeout BluetoothHCILinkSupervisionTimeout;

/// After what silence a connection is lost.
struct BluetoothHCILinkSupervisionTimeout {
    /// The connection.
    BluetoothConnectionHandle handle;
    /// The time.
    uint16_t timeout;
};
/// For the controller, the flow control state.
typedef uint8_t BluetoothHCIFlowControlState;

/// Whether audio is held back.
enum BluetoothHCISCOFlowControlStates {
    /// Audio isn't held back.
    kSCOFlowControlDisabled = 0,
    /// Audio is held back when there is too much.
    kSCOFlowControlEnabled = 1
};

/// What is held back when there is too much.
enum BluetoothHCIGeneralFlowControlStates {
    /// Nothing is held back.
    kHostControllerToHostFlowControlOff = 0,
    /// Only data is held back.
    kHCIACLDataPacketsOnHCISCODataPacketsOff = 1,
    /// Only audio is held back.
    kHCIACLDataPacketsOffHCISCODataPacketsOn = 2,
    /// Data and audio are held back.
    kHCIACLDataPacketsOnHCISCODataPacketsOn = 3
};
/// For the controller, the transmit power level.
typedef SInt8 BluetoothHCITransmitPowerLevel;
/// For the controller, the transmit power level type.
typedef uint8_t BluetoothHCITransmitPowerLevelType;

/// Which power to read.
enum BluetoothHCITransmitReadPowerLevelTypes {
    /// The power now.
    kReadCurrentTransmitPowerLevel = 0,
    /// The most power there can be.
    kReadMaximumTransmitPowerLevel = 1
};
/// For the controller, the AFH channel assessment mode.
typedef uint8_t BluetoothHCIAFHChannelAssessmentMode;

/// Whether a controller looks for bad channels.
enum BluetoothHCIAFHChannelAssessmentModes {
    /// The controller doesn't look for bad channels.
    kAFHChannelAssessmentModeDisabled = 0,
    /// The controller looks for bad channels.
    kAFHChannelAssessmentModeEnabled = 1
};
struct BluetoothHCITransmitPowerLevelInfo;
typedef struct BluetoothHCITransmitPowerLevelInfo BluetoothHCITransmitPowerLevelInfo;

/// How strongly a connection sends.
struct BluetoothHCITransmitPowerLevelInfo {
    /// The connection.
    BluetoothConnectionHandle handle;
    /// The power.
    BluetoothHCITransmitPowerLevel level;
};
/// For the controller, the num broadcast retransmissions.
typedef uint8_t BluetoothHCINumBroadcastRetransmissions;
/// For the controller, the hold mode activity.
typedef uint8_t BluetoothHCIHoldModeActivity;

/// What to leave out while a connection pauses.
enum BluetoothHCIHoldModeActivityStates {
    /// Go on as before.
    kMaintainCurrentPowerState = 0,
    /// Don't listen for calls.
    kSuspendPageScan = 1,
    /// Don't listen for inquiries.
    kSuspendInquiryScan = 2,
    /// Don't look for devices.
    kSuspendPeriodicInquiries = 3
};
/// For the controller, the authentication enable.
typedef uint8_t BluetoothHCIAuthenticationEnable;

/// Whether connections need a key.
enum BluetoothHCIAuthentionEnableModes {
    /// Connections need no key.
    kAuthenticationDisabled = 0,
    /// Connections need a key.
    kAuthenticationEnabled = 1
};
/// For the controller, the encryption mode.
typedef uint8_t BluetoothHCIEncryptionMode;

/// What can be encrypted.
enum BluetoothHCIEncryptionModes {
    /// Nothing is encrypted.
    kEncryptionDisabled = 0,
    /// What goes to one device is encrypted.
    kEncryptionOnlyForPointToPointPackets = 1,
    /// Everything is encrypted.
    kEncryptionForBothPointToPointAndBroadcastPackets = 2
};
/// For the controller, the automatic flush timeout.
typedef uint16_t BluetoothHCIAutomaticFlushTimeout;
struct BluetoothHCIAutomaticFlushTimeoutInfo;
typedef struct BluetoothHCIAutomaticFlushTimeoutInfo BluetoothHCIAutomaticFlushTimeoutInfo;

/// After what time a connection drops packets.
struct BluetoothHCIAutomaticFlushTimeoutInfo {
    /// The connection.
    BluetoothConnectionHandle handle;
    /// The time.
    BluetoothHCIAutomaticFlushTimeout timeout;
};

#define kInfoStringMaxLength 35

struct BluetoothTransportInfo;
typedef struct BluetoothTransportInfo BluetoothTransportInfo;
/// The transport info ptr.
typedef BluetoothTransportInfo *BluetoothTransportInfoPtr;

/// How the controller is connected.
struct BluetoothTransportInfo {
    /// The number of the product.
    uint32_t productID;
    /// The number of the maker.
    uint32_t vendorID;
    /// What kind it is.
    uint32_t type;
    /// The name of the product.
    char productName[35];
    /// The name of the maker.
    char vendorName[35];
    /// How many bytes of data were sent.
    uint64_t totalDataBytesSent;
    /// How many bytes of SCO were sent.
    uint64_t totalSCOBytesSent;
    /// How many bytes of data were received.
    uint64_t totalDataBytesReceived;
    /// How many bytes of SCO were received.
    uint64_t totalSCOBytesReceived;
};

/// How a controller can be connected.
enum BluetoothTransportTypes {
    /// A controller on USB.
    kBluetoothTransportTypeUSB = 1,
    /// A controller on PCCard.
    kBluetoothTransportTypePCCard = 2,
    /// A controller on PCICard.
    kBluetoothTransportTypePCICard = 3,
    /// A controller on UART.
    kBluetoothTransportTypeUART = 4,
    /// A controller on PCIe.
    kBluetoothTransportTypePCIe = 5
};
struct BluetoothHCIInquiryResult;
typedef struct BluetoothHCIInquiryResult BluetoothHCIInquiryResult;

/// A device that was found.
struct BluetoothHCIInquiryResult {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// How often it listens for calls.
    BluetoothPageScanRepetitionMode pageScanRepetitionMode;
    /// How long it listens after an inquiry.
    BluetoothHCIPageScanPeriodMode pageScanPeriodMode;
    /// How it listens for calls.
    BluetoothHCIPageScanMode pageScanMode;
    /// What kind of device it is.
    BluetoothClassOfDevice classOfDevice;
    /// How far its clock is from this one's.
    BluetoothClockOffset clockOffset;
};

#define kBluetoothHCIInquiryResultsMaxResults 50

struct BluetoothHCIInquiryResults;
typedef struct BluetoothHCIInquiryResults BluetoothHCIInquiryResults;

/// Devices that were found.
struct BluetoothHCIInquiryResults {
    /// The devices.
    BluetoothHCIInquiryResult results[50];
    /// How many there are.
    IOItemCount count;
};
struct BluetoothHCIInquiryWithRSSIResult;
typedef struct BluetoothHCIInquiryWithRSSIResult BluetoothHCIInquiryWithRSSIResult;

/// A device that was found, and how strong its signal is.
struct BluetoothHCIInquiryWithRSSIResult {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// How often it listens for calls.
    BluetoothPageScanRepetitionMode pageScanRepetitionMode;
    /// Not used.
    uint8_t reserved;
    /// What kind of device it is.
    BluetoothClassOfDevice classOfDevice;
    /// How far its clock is from this one's.
    BluetoothClockOffset clockOffset;
    /// How strong the signal is.
    BluetoothHCIRSSIValue RSSIValue;
};
struct BluetoothHCIInquiryWithRSSIResults;
typedef struct BluetoothHCIInquiryWithRSSIResults BluetoothHCIInquiryWithRSSIResults;

/// Devices that were found, and how strong their signals are.
struct BluetoothHCIInquiryWithRSSIResults {
    /// The devices.
    BluetoothHCIInquiryWithRSSIResult results[50];
    /// How many there are.
    IOItemCount count;
};
/// For the controller, the FEC required.
typedef uint8_t BluetoothHCIFECRequired;

/// Whether errors have to be corrected.
enum BluetoothHCIFECRequiredValues {
    /// Whether errors have to be corrected: required.
    kBluetoothHCIFECRequired = 0,
    /// Whether errors have to be corrected: not required.
    kBluetoothHCIFECNotRequired = 1
};
/// For the controller, the inquiry mode.
typedef uint8_t BluetoothHCIInquiryMode;

/// What an inquiry can tell of a device.
enum BluetoothHCIInquiryModes {
    /// What an inquiry tells of a device: standard.
    kBluetoothHCIInquiryModeResultFormatStandard = 0,
    /// What an inquiry tells of a device: with RSSI.
    kBluetoothHCIInquiryModeResultFormatWithRSSI = 1,
    /// What an inquiry tells of a device: with RSSI or extended inquiry result format.
    kBluetoothHCIInquiryModeResultFormatWithRSSIOrExtendedInquiryResultFormat = 2
};
/// For the controller, the inquiry scan type.
typedef uint8_t BluetoothHCIInquiryScanType;

/// How a device can listen for inquiries.
enum BluetoothHCIInquiryScanTypes {
    /// How a device listens for inquiries: standard.
    kBluetoothHCIInquiryScanTypeStandard = 0,
    /// How a device listens for inquiries: interlaced.
    kBluetoothHCIInquiryScanTypeInterlaced = 1,
    /// How a device listens for inquiries: reserved start.
    kBluetoothHCIInquiryScanTypeReservedStart = 2,
    /// How a device listens for inquiries: reserved end.
    kBluetoothHCIInquiryScanTypeReservedEnd = 255
};
/// For the controller, the extended inquiry response data type.
typedef uint8_t BluetoothHCIExtendedInquiryResponseDataType;
struct BluetoothHCIExtendedInquiryResponse;
typedef struct BluetoothHCIExtendedInquiryResponse BluetoothHCIExtendedInquiryResponse;

/// What a device tells of itself, in up to 240 bytes.
struct BluetoothHCIExtendedInquiryResponse {
    /// The bytes.
    uint8_t data[240];
};
struct BluetoothHCIReadExtendedInquiryResponseResults;
typedef struct BluetoothHCIReadExtendedInquiryResponseResults BluetoothHCIReadExtendedInquiryResponseResults;

/// What this device tells of itself.
struct BluetoothHCIReadExtendedInquiryResponseResults {
    /// Whether errors have to be corrected.
    BluetoothHCIFECRequired outFECRequired;
    /// What it tells of itself.
    BluetoothHCIExtendedInquiryResponse extendedInquiryResponse;
};
struct BluetoothHCIExtendedInquiryResult;
typedef struct BluetoothHCIExtendedInquiryResult BluetoothHCIExtendedInquiryResult;

/// A device that was found, and what it tells of itself.
struct BluetoothHCIExtendedInquiryResult {
    /// How many there are.
    uint8_t numberOfReponses;
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// How often it listens for calls.
    BluetoothPageScanRepetitionMode pageScanRepetitionMode;
    /// Not used.
    uint8_t reserved;
    /// What kind of device it is.
    BluetoothClassOfDevice classOfDevice;
    /// How far its clock is from this one's.
    BluetoothClockOffset clockOffset;
    /// How strong the signal is.
    BluetoothHCIRSSIValue RSSIValue;
    /// What it tells of itself.
    BluetoothHCIExtendedInquiryResponse extendedInquiryResponse;
};
struct BluetoothHCIReadLMPHandleResults;
typedef struct BluetoothHCIReadLMPHandleResults BluetoothHCIReadLMPHandleResults;

/// The link manager's number for a connection.
struct BluetoothHCIReadLMPHandleResults {
    /// The connection.
    BluetoothConnectionHandle handle;
    /// The number that the link manager uses.
    BluetoothLMPHandle lmp_handle;
    /// Not used.
    uint32_t reserved;
};
/// For the controller, the simple pairing mode.
typedef uint8_t BluetoothHCISimplePairingMode;

/// Whether simple pairing is used.
enum BluetoothHCISimplePairingModes {
    /// Whether simple pairing is used: not set.
    kBluetoothHCISimplePairingModeNotSet = 0,
    /// Whether simple pairing is used: enabled.
    kBluetoothHCISimplePairingModeEnabled = 1
};
/// The simple pairing debug mode.
typedef uint8_t BluetoothSimplePairingDebugMode;

/// Whether a known key is used for simple pairing.
enum BluetoothSimplePairingDebugModes {
    /// Whether a known key is used for simple pairing: disabled.
    kBluetoothHCISimplePairingDebugModeDisabled = 0,
    /// Whether a known key is used for simple pairing: enabled.
    kBluetoothHCISimplePairingDebugModeEnabled = 1
};
struct BluetoothHCISimplePairingOOBData;
typedef struct BluetoothHCISimplePairingOOBData BluetoothHCISimplePairingOOBData;

/// Data for pairing that goes another way, such as by a tag.
struct BluetoothHCISimplePairingOOBData {
    /// The bytes.
    uint8_t data[16];
};
struct BluetoothHCIReadLocalOOBDataResults;
typedef struct BluetoothHCIReadLocalOOBDataResults BluetoothHCIReadLocalOOBDataResults;

/// This device's data for pairing that goes another way.
struct BluetoothHCIReadLocalOOBDataResults {
    /// The hash to give to the other device.
    BluetoothHCISimplePairingOOBData hash;
    /// The random number to give to the other device.
    BluetoothHCISimplePairingOOBData randomizer;
};
/// The IO capability.
typedef uint8_t BluetoothIOCapability;

/// What a device can have for the user.
enum BluetoothIOCapabilities {
    /// What a device has for the user: display only.
    kBluetoothCapabilityTypeDisplayOnly = 0,
    /// What a device has for the user: display yes no.
    kBluetoothCapabilityTypeDisplayYesNo = 1,
    /// What a device has for the user: keyboard only.
    kBluetoothCapabilityTypeKeyboardOnly = 2,
    /// What a device has for the user: no input no output.
    kBluetoothCapabilityTypeNoInputNoOutput = 3
};
/// The OOB data presence.
typedef uint8_t BluetoothOOBDataPresence;

/// Whether there is data from another way.
enum BluetoothOOBDataPresenceValues {
    /// Whether there is data from another way: authentication data not present.
    kBluetoothOOBAuthenticationDataNotPresent = 0,
    /// Whether there is data from another way: authentication data from remote device present.
    kBluetoothOOBAuthenticationDataFromRemoteDevicePresent = 1
};
/// The authentication requirements.
typedef uint8_t BluetoothAuthenticationRequirements;

/// How safe pairing can have to be.
enum BluetoothAuthenticationRequirementsValues {
    /// How safe pairing has to be: MITM protection not required.
    kBluetoothAuthenticationRequirementsMITMProtectionNotRequired = 0,
    /// How safe pairing has to be: MITM protection required.
    kBluetoothAuthenticationRequirementsMITMProtectionRequired = 1,
    /// How safe pairing has to be: MITM protection not required no bonding.
    kBluetoothAuthenticationRequirementsMITMProtectionNotRequiredNoBonding = 0,
    /// How safe pairing has to be: MITM protection required no bonding.
    kBluetoothAuthenticationRequirementsMITMProtectionRequiredNoBonding = 1,
    /// How safe pairing has to be: MITM protection not required dedicated bonding.
    kBluetoothAuthenticationRequirementsMITMProtectionNotRequiredDedicatedBonding = 2,
    /// How safe pairing has to be: MITM protection required dedicated bonding.
    kBluetoothAuthenticationRequirementsMITMProtectionRequiredDedicatedBonding = 3,
    /// How safe pairing has to be: MITM protection not required general bonding.
    kBluetoothAuthenticationRequirementsMITMProtectionNotRequiredGeneralBonding = 4,
    /// How safe pairing has to be: MITM protection required general bonding.
    kBluetoothAuthenticationRequirementsMITMProtectionRequiredGeneralBonding = 5
};
struct BluetoothIOCapabilityResponse;
typedef struct BluetoothIOCapabilityResponse BluetoothIOCapabilityResponse;

/// What another device has for its user.
struct BluetoothIOCapabilityResponse {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// What it has for the user.
    BluetoothIOCapability ioCapability;
    /// Whether there is data from another way.
    BluetoothOOBDataPresence OOBDataPresence;
    /// How safe pairing has to be.
    BluetoothAuthenticationRequirements authenticationRequirements;
};
/// The passkey.
typedef uint32_t BluetoothPasskey;
struct BluetoothUserPasskeyNotification;
typedef struct BluetoothUserPasskeyNotification BluetoothUserPasskeyNotification;

/// A number that the user has to type on another device.
struct BluetoothUserPasskeyNotification {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// The number to type.
    BluetoothPasskey passkey;
};
/// The keypress notification type.
typedef uint8_t BluetoothKeypressNotificationType;

/// What a user can do while typing a number.
enum BluetoothKeypressNotificationTypes {
    /// What the user did while typing: passkey entry started.
    kBluetoothKeypressNotificationTypePasskeyEntryStarted = 0,
    /// What the user did while typing: passkey digit entered.
    kBluetoothKeypressNotificationTypePasskeyDigitEntered = 1,
    /// What the user did while typing: passkey digit erased.
    kBluetoothKeypressNotificationTypePasskeyDigitErased = 2,
    /// What the user did while typing: passkey cleared.
    kBluetoothKeypressNotificationTypePasskeyCleared = 3,
    /// What the user did while typing: passkey entry completed.
    kBluetoothKeypressNotificationTypePasskeyEntryCompleted = 4
};
struct BluetoothKeypressNotification;
typedef struct BluetoothKeypressNotification BluetoothKeypressNotification;

/// What the user of another device did while typing.
struct BluetoothKeypressNotification {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// What the user did.
    BluetoothKeypressNotificationType notificationType;
};
struct BluetoothRemoteHostSupportedFeaturesNotification;
typedef struct BluetoothRemoteHostSupportedFeaturesNotification BluetoothRemoteHostSupportedFeaturesNotification;

/// What another device can do.
struct BluetoothRemoteHostSupportedFeaturesNotification {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// What it supports.
    BluetoothHCISupportedFeatures hostSupportedFeatures;
};
/// How strongly it sends.
typedef SInt8 TransmissionPower;
struct BluetoothAFHHostChannelClassification;
typedef struct BluetoothAFHHostChannelClassification BluetoothAFHHostChannelClassification;

/// Which channels are good, as bits.
struct BluetoothAFHHostChannelClassification {
    /// The bytes.
    uint8_t data[10];
};
/// The AFH mode.
typedef uint8_t BluetoothAFHMode;
struct BluetoothAFHResults;
typedef struct BluetoothAFHResults BluetoothAFHResults;

/// Which channels a connection uses.
struct BluetoothAFHResults {
    /// The connection.
    BluetoothConnectionHandle handle;
    /// The mode.
    BluetoothAFHMode mode;
    /// The channels that are used.
    uint8_t afhMap[10];
};
/// The numeric value.
typedef uint32_t BluetoothNumericValue;
struct BluetoothUserConfirmationRequest;
typedef struct BluetoothUserConfirmationRequest BluetoothUserConfirmationRequest;

/// A number that both devices show.
struct BluetoothUserConfirmationRequest {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// The number to compare.
    BluetoothNumericValue numericValue;
};
struct BluetoothHCIEventSimplePairingCompleteResults;
typedef struct BluetoothHCIEventSimplePairingCompleteResults BluetoothHCIEventSimplePairingCompleteResults;

/// What comes with an event: simple pairing complete.
struct BluetoothHCIEventSimplePairingCompleteResults {
    /// The device.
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
/// For the controller, the event code.
typedef uint8_t BluetoothHCIEventCode;
/// The link type.
typedef uint8_t BluetoothLinkType;

/// The kinds of connections.
enum BluetoothLinkTypes {
    /// A connection of the type SCO.
    kBluetoothSCOConnection = 0,
    /// A connection of the type ACL.
    kBluetoothACLConnection = 1,
    /// A connection of the type ESCO.
    kBluetoothESCOConnection = 2,
    /// No connection.
    kBluetoothLinkTypeNone = 255
};
/// For the controller, the content format.
typedef uint16_t BluetoothHCIContentFormat;
/// For the controller, the voice setting.
typedef uint16_t BluetoothHCIVoiceSetting;

/// How audio can be coded.
enum {
    /// How audio is coded: input coding mask.
    kBluetoothVoiceSettingInputCodingMask = 768,
    /// How audio is coded: input coding linear input coding.
    kBluetoothVoiceSettingInputCodingLinearInputCoding = 0,
    /// How audio is coded: input coding u law input coding.
    kBluetoothVoiceSettingInputCodingULawInputCoding = 256,
    /// How audio is coded: input coding a law input coding.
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
/// For the controller, the supported IAC.
typedef uint8_t BluetoothHCISupportedIAC;
/// For the controller, the transmit bandwidth.
typedef uint32_t BluetoothHCITransmitBandwidth;
/// For the controller, the receive bandwidth.
typedef uint32_t BluetoothHCIReceiveBandwidth;
/// For the controller, the transmit coding format.
typedef uint64_t BluetoothHCITransmitCodingFormat;
/// For the controller, the receive coding format.
typedef uint64_t BluetoothHCIReceiveCodingFormat;
/// For the controller, the transmit codec frame size.
typedef uint16_t BluetoothHCITransmitCodecFrameSize;
/// For the controller, the receive codec frame size.
typedef uint16_t BluetoothHCIReceiveCodecFrameSize;
/// For the controller, the input bandwidth.
typedef uint32_t BluetoothHCIInputBandwidth;
/// For the controller, the output bandwidth.
typedef uint32_t BluetoothHCIOutputBandwidth;
/// For the controller, the input coding format.
typedef uint64_t BluetoothHCIInputCodingFormat;
/// For the controller, the output coding format.
typedef uint64_t BluetoothHCIOutputCodingFormat;
/// For the controller, the input coded data size.
typedef uint16_t BluetoothHCIInputCodedDataSize;
/// For the controller, the output coded data size.
typedef uint16_t BluetoothHCIOutputCodedDataSize;
/// For the controller, the input PCM data format.
typedef uint8_t BluetoothHCIInputPCMDataFormat;
/// For the controller, the output PCM data format.
typedef uint8_t BluetoothHCIOutputPCMDataFormat;
/// For the controller, the input PCM sample payload MSB position.
typedef uint8_t BluetoothHCIInputPCMSamplePayloadMSBPosition;
/// For the controller, the output PCM sample payload MSB position.
typedef uint8_t BluetoothHCIOutputPCMSamplePayloadMSBPosition;
/// For the controller, the input data path.
typedef uint8_t BluetoothHCIInputDataPath;
/// For the controller, the output data path.
typedef uint8_t BluetoothHCIOutputDataPath;
/// For the controller, the input transport unit size.
typedef uint8_t BluetoothHCIInputTransportUnitSize;
/// For the controller, the output transport unit size.
typedef uint8_t BluetoothHCIOutputTransportUnitSize;
/// For the controller, the max latency.
typedef uint16_t BluetoothHCIMaxLatency;
/// For the controller, the retransmission effort.
typedef uint8_t BluetoothHCIRetransmissionEffort;

/// How often lost audio can be sent again.
enum BluetoothHCIRetransmissionEffortTypes {
    /// How often lost audio is sent again: none.
    kHCIRetransmissionEffortTypeNone = 0,
    /// How often lost audio is sent again: at least one and optimize for power.
    kHCIRetransmissionEffortTypeAtLeastOneAndOptimizeForPower = 1,
    /// How often lost audio is sent again: at least one and optimize link quality.
    kHCIRetransmissionEffortTypeAtLeastOneAndOptimizeLinkQuality = 2,
    /// How often lost audio is sent again: dont care.
    kHCIRetransmissionEffortTypeDontCare = 255
};
/// The air mode.
typedef uint8_t BluetoothAirMode;

/// How audio can be sent.
enum {
    /// How audio is sent: u law log.
    kBluetoothAirModeULawLog = 0,
    /// How audio is sent: a law log.
    kBluetoothAirModeALawLog = 1,
    /// How audio is sent: CVSD.
    kBluetoothAirModeCVSD = 2,
    /// How audio is sent: transparent data.
    kBluetoothAirModeTransparentData = 3
};
struct BluetoothSynchronousConnectionInfo;
typedef struct BluetoothSynchronousConnectionInfo BluetoothSynchronousConnectionInfo;

/// How an audio connection is.
struct BluetoothSynchronousConnectionInfo {
    /// For what is transmit: the band width.
    BluetoothHCITransmitBandwidth transmitBandWidth;
    /// For what is receive: the band width.
    BluetoothHCIReceiveBandwidth receiveBandWidth;
    /// The longest delay, in milliseconds.
    BluetoothHCIMaxLatency maxLatency;
    /// How audio is coded.
    BluetoothHCIVoiceSetting voiceSetting;
    /// How often lost audio is sent again.
    BluetoothHCIRetransmissionEffort retransmissionEffort;
    /// Which packets can be used.
    BluetoothPacketType packetType;
};
struct BluetoothEnhancedSynchronousConnectionInfo;
typedef struct BluetoothEnhancedSynchronousConnectionInfo BluetoothEnhancedSynchronousConnectionInfo;

/// How an audio connection is, with its codecs.
struct BluetoothEnhancedSynchronousConnectionInfo {
    /// For what is transmit: the band width.
    BluetoothHCITransmitBandwidth transmitBandWidth;
    /// For what is receive: the band width.
    BluetoothHCIReceiveBandwidth receiveBandWidth;
    /// For what is transmit: the coding format.
    BluetoothHCITransmitCodingFormat transmitCodingFormat;
    /// For what is receive: the coding format.
    BluetoothHCIReceiveCodingFormat receiveCodingFormat;
    /// For what is transmit: the codec frame size.
    BluetoothHCITransmitCodecFrameSize transmitCodecFrameSize;
    /// For what is receive: the codec frame size.
    BluetoothHCIReceiveCodecFrameSize receiveCodecFrameSize;
    /// For what is input: the bandwidth.
    BluetoothHCIInputBandwidth inputBandwidth;
    /// For what is output: the bandwidth.
    BluetoothHCIOutputBandwidth outputBandwidth;
    /// For what is input: the coding format.
    BluetoothHCIInputCodingFormat inputCodingFormat;
    /// For what is output: the coding format.
    BluetoothHCIOutputCodingFormat outputCodingFormat;
    /// For what is input: the coded data size.
    BluetoothHCIInputCodedDataSize inputCodedDataSize;
    /// For what is output: the coded data size.
    BluetoothHCIOutputCodedDataSize outputCodedDataSize;
    /// For what is input: the PCM data format.
    BluetoothHCIInputPCMDataFormat inputPCMDataFormat;
    /// For what is output: the PCM data format.
    BluetoothHCIOutputPCMDataFormat outputPCMDataFormat;
    /// For what is input: the PCM sampel payload MSB position.
    BluetoothHCIInputPCMSamplePayloadMSBPosition inputPCMSampelPayloadMSBPosition;
    /// For what is output: the PCM sampel payload MSB position.
    BluetoothHCIOutputPCMSamplePayloadMSBPosition outputPCMSampelPayloadMSBPosition;
    /// For what is input: the data path.
    BluetoothHCIInputDataPath inputDataPath;
    /// For what is output: the data path.
    BluetoothHCIOutputDataPath outputDataPath;
    /// For what is input: the transport unit size.
    BluetoothHCIInputTransportUnitSize inputTransportUnitSize;
    /// For what is output: the transport unit size.
    BluetoothHCIOutputTransportUnitSize outputTransportUnitSize;
    /// The longest delay, in milliseconds.
    BluetoothHCIMaxLatency maxLatency;
    /// How audio is coded.
    BluetoothHCIVoiceSetting voiceSetting;
    /// How often lost audio is sent again.
    BluetoothHCIRetransmissionEffort retransmissionEffort;
    /// Which packets can be used.
    BluetoothPacketType packetType;
};
struct BluetoothHCIEventSynchronousConnectionCompleteResults;
typedef struct BluetoothHCIEventSynchronousConnectionCompleteResults BluetoothHCIEventSynchronousConnectionCompleteResults;

/// What comes with an event: synchronous connection complete.
struct BluetoothHCIEventSynchronousConnectionCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// What kind of connection it is.
    BluetoothLinkType linkType;
    /// How long it is from one packet to the next.
    uint8_t transmissionInterval;
    /// How long there is to send again.
    uint8_t retransmissionWindow;
    /// For what is receive: the packet length.
    uint16_t receivePacketLength;
    /// For what is transmit: the packet length.
    uint16_t transmitPacketLength;
    /// How audio is sent.
    BluetoothAirMode airMode;
};
struct BluetoothHCIEventSynchronousConnectionChangedResults;
typedef struct BluetoothHCIEventSynchronousConnectionChangedResults BluetoothHCIEventSynchronousConnectionChangedResults;

/// What comes with an event: synchronous connection changed.
struct BluetoothHCIEventSynchronousConnectionChangedResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// How long it is from one packet to the next.
    uint8_t transmissionInterval;
    /// How long there is to send again.
    uint8_t retransmissionWindow;
    /// For what is receive: the packet length.
    uint16_t receivePacketLength;
    /// For what is transmit: the packet length.
    uint16_t transmitPacketLength;
};
/// For the controller, the status.
typedef uint8_t BluetoothHCIStatus;
/// For the controller, the event status.
typedef uint8_t BluetoothHCIEventStatus;

/// The numbers of the events.
enum {
    /// An event: inquiry complete.
    kBluetoothHCIEventInquiryComplete = 1,
    /// An event: inquiry result.
    kBluetoothHCIEventInquiryResult = 2,
    /// An event: connection complete.
    kBluetoothHCIEventConnectionComplete = 3,
    /// An event: connection request.
    kBluetoothHCIEventConnectionRequest = 4,
    /// An event: disconnection complete.
    kBluetoothHCIEventDisconnectionComplete = 5,
    /// An event: authentication complete.
    kBluetoothHCIEventAuthenticationComplete = 6,
    /// An event: remote name request complete.
    kBluetoothHCIEventRemoteNameRequestComplete = 7,
    /// An event: encryption change.
    kBluetoothHCIEventEncryptionChange = 8,
    /// An event: change connection link key complete.
    kBluetoothHCIEventChangeConnectionLinkKeyComplete = 9,
    /// An event: master link key complete.
    kBluetoothHCIEventMasterLinkKeyComplete = 10,
    /// An event: read remote supported features complete.
    kBluetoothHCIEventReadRemoteSupportedFeaturesComplete = 11,
    /// An event: read remote version information complete.
    kBluetoothHCIEventReadRemoteVersionInformationComplete = 12,
    /// An event: qo s setup complete.
    kBluetoothHCIEventQoSSetupComplete = 13,
    /// An event: command complete.
    kBluetoothHCIEventCommandComplete = 14,
    /// An event: command status.
    kBluetoothHCIEventCommandStatus = 15,
    /// An event: hardware error.
    kBluetoothHCIEventHardwareError = 16,
    /// An event: flush occurred.
    kBluetoothHCIEventFlushOccurred = 17,
    /// An event: role change.
    kBluetoothHCIEventRoleChange = 18,
    /// An event: number of completed packets.
    kBluetoothHCIEventNumberOfCompletedPackets = 19,
    /// An event: mode change.
    kBluetoothHCIEventModeChange = 20,
    /// An event: return link keys.
    kBluetoothHCIEventReturnLinkKeys = 21,
    /// An event: PIN code request.
    kBluetoothHCIEventPINCodeRequest = 22,
    /// An event: link key request.
    kBluetoothHCIEventLinkKeyRequest = 23,
    /// An event: link key notification.
    kBluetoothHCIEventLinkKeyNotification = 24,
    /// An event: loopback command.
    kBluetoothHCIEventLoopbackCommand = 25,
    /// An event: data buffer overflow.
    kBluetoothHCIEventDataBufferOverflow = 26,
    /// An event: max slots change.
    kBluetoothHCIEventMaxSlotsChange = 27,
    /// An event: read clock offset complete.
    kBluetoothHCIEventReadClockOffsetComplete = 28,
    /// An event: connection packet type.
    kBluetoothHCIEventConnectionPacketType = 29,
    /// An event: qo s violation.
    kBluetoothHCIEventQoSViolation = 30,
    /// An event: page scan mode change.
    kBluetoothHCIEventPageScanModeChange = 31,
    /// An event: page scan repetition mode change.
    kBluetoothHCIEventPageScanRepetitionModeChange = 32,
    /// An event: flow specification complete.
    kBluetoothHCIEventFlowSpecificationComplete = 33,
    /// An event: inquiry result with RSSI.
    kBluetoothHCIEventInquiryResultWithRSSI = 34,
    /// An event: read remote extended features complete.
    kBluetoothHCIEventReadRemoteExtendedFeaturesComplete = 35,
    /// An event: synchronous connection complete.
    kBluetoothHCIEventSynchronousConnectionComplete = 44,
    /// An event: synchronous connection changed.
    kBluetoothHCIEventSynchronousConnectionChanged = 45,
    /// An event: sniff subrating.
    kBluetoothHCIEventSniffSubrating = 46,
    /// An event: extended inquiry result.
    kBluetoothHCIEventExtendedInquiryResult = 47,
    /// An event: encryption key refresh complete.
    kBluetoothHCIEventEncryptionKeyRefreshComplete = 48,
    /// An event: IO capability request.
    kBluetoothHCIEventIOCapabilityRequest = 49,
    /// An event: IO capability response.
    kBluetoothHCIEventIOCapabilityResponse = 50,
    /// An event: user confirmation request.
    kBluetoothHCIEventUserConfirmationRequest = 51,
    /// An event: user passkey request.
    kBluetoothHCIEventUserPasskeyRequest = 52,
    /// An event: remote OOB data request.
    kBluetoothHCIEventRemoteOOBDataRequest = 53,
    /// An event: simple pairing complete.
    kBluetoothHCIEventSimplePairingComplete = 54,
    /// An event: link supervision timeout changed.
    kBluetoothHCIEventLinkSupervisionTimeoutChanged = 56,
    /// An event: enhanced flush complete.
    kBluetoothHCIEventEnhancedFlushComplete = 57,
    /// An event: user passkey notification.
    kBluetoothHCIEventUserPasskeyNotification = 59,
    /// An event: keypress notification.
    kBluetoothHCIEventKeypressNotification = 60,
    /// An event: remote host supported features notification.
    kBluetoothHCIEventRemoteHostSupportedFeaturesNotification = 61,
    /// An event: LE meta event.
    kBluetoothHCIEventLEMetaEvent = 62,
    /// A low energy event: connection complete.
    kBluetoothHCISubEventLEConnectionComplete = 1,
    /// A low energy event: advertising report.
    kBluetoothHCISubEventLEAdvertisingReport = 2,
    /// A low energy event: connection update complete.
    kBluetoothHCISubEventLEConnectionUpdateComplete = 3,
    /// A low energy event: read remote used features complete.
    kBluetoothHCISubEventLEReadRemoteUsedFeaturesComplete = 4,
    /// A low energy event: long term key request.
    kBluetoothHCISubEventLELongTermKeyRequest = 5,
    /// A low energy event: remote connection parameter request.
    kBluetoothHCISubEventLERemoteConnectionParameterRequest = 6,
    /// A low energy event: data length change.
    kBluetoothHCISubEventLEDataLengthChange = 7,
    /// A low energy event: read local P256 public key complete.
    kBluetoothHCISubEventLEReadLocalP256PublicKeyComplete = 8,
    /// A low energy event: generate DH key complete.
    kBluetoothHCISubEventLEGenerateDHKeyComplete = 9,
    /// A low energy event: enhanced connection complete.
    kBluetoothHCISubEventLEEnhancedConnectionComplete = 10,
    /// A low energy event: direct advertising report.
    kBluetoothHCISubEventLEDirectAdvertisingReport = 11,
    /// A low energy event: phy update complete.
    kBluetoothHCISubEventLEPhyUpdateComplete = 12,
    /// A low energy event: extended advertising.
    kBluetoothHCISubEventLEExtendedAdvertising = 13,
    /// A low energy event: periodic advertising sync established.
    kBluetoothHCISubEventLEPeriodicAdvertisingSyncEstablished = 14,
    /// A low energy event: periodic advertising report.
    kBluetoothHCISubEventLEPeriodicAdvertisingReport = 15,
    /// A low energy event: periodic advertising sync lost.
    kBluetoothHCISubEventLEPeriodicAdvertisingSyncLost = 16,
    /// A low energy event: scan timeout.
    kBluetoothHCISubEventLEScanTimeout = 17,
    /// A low energy event: advertising set terminated.
    kBluetoothHCISubEventLEAdvertisingSetTerminated = 18,
    /// A low energy event: scan request received.
    kBluetoothHCISubEventLEScanRequestReceived = 19,
    /// A low energy event: channel selection algorithm.
    kBluetoothHCISubEventLEChannelSelectionAlgorithm = 20,
    /// An event: physical link complete.
    kBluetoothHCIEventPhysicalLinkComplete = 64,
    /// An event: channel selected.
    kBluetoothHCIEventChannelSelected = 65,
    /// An event: disconnection physical link complete.
    kBluetoothHCIEventDisconnectionPhysicalLinkComplete = 66,
    /// An event: physical link loss early warning.
    kBluetoothHCIEventPhysicalLinkLossEarlyWarning = 67,
    /// An event: physical link recovery.
    kBluetoothHCIEventPhysicalLinkRecovery = 68,
    /// An event: logical link complete.
    kBluetoothHCIEventLogicalLinkComplete = 69,
    /// An event: disconnection logical link complete.
    kBluetoothHCIEventDisconnectionLogicalLinkComplete = 70,
    /// An event: flow spec modify complete.
    kBluetoothHCIEventFlowSpecModifyComplete = 71,
    /// An event: number of completed data blocks.
    kBluetoothHCIEventNumberOfCompletedDataBlocks = 72,
    /// An event: short range mode change complete.
    kBluetoothHCIEventShortRangeModeChangeComplete = 76,
    /// An event: AMP status change.
    kBluetoothHCIEventAMPStatusChange = 77,
    /// An event: AMP start test.
    kBluetoothHCIEventAMPStartTest = 73,
    /// An event: AMP test end.
    kBluetoothHCIEventAMPTestEnd = 74,
    /// An event: AMP receiver report.
    kBluetoothHCIEventAMPReceiverReport = 75,
    /// An event: logo testing.
    kBluetoothHCIEventLogoTesting = 254,
    /// An event: vendor specific.
    kBluetoothHCIEventVendorSpecific = 255
};
/// For the controller, the event mask.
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

/// What comes with an event: connection complete.
struct BluetoothHCIEventConnectionCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// What kind of connection it is.
    BluetoothLinkType linkType;
    /// What is encrypted.
    BluetoothHCIEncryptionMode encryptionMode;
};
struct BluetoothHCIEventLEConnectionCompleteResults;
typedef struct BluetoothHCIEventLEConnectionCompleteResults BluetoothHCIEventLEConnectionCompleteResults;

/// What comes with an event: LE connection complete.
struct __attribute__((packed)) BluetoothHCIEventLEConnectionCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// The role.
    uint8_t role;
    /// What kind of address the other device has.
    uint8_t peerAddressType;
    /// The other device's address.
    BluetoothDeviceAddress peerAddress;
    /// How long it is from one meeting to the next.
    uint16_t connInterval;
    /// How many meetings can be left out.
    uint16_t connLatency;
    /// After what silence the connection is lost.
    uint16_t supervisionTimeout;
    /// How exact the other device's clock is.
    uint8_t masterClockAccuracy;
};
struct BluetoothHCIEventLEEnhancedConnectionCompleteResults;
typedef struct BluetoothHCIEventLEEnhancedConnectionCompleteResults BluetoothHCIEventLEEnhancedConnectionCompleteResults;

/// What comes with an event: LE enhanced connection complete.
struct __attribute__((packed)) BluetoothHCIEventLEEnhancedConnectionCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// The role.
    uint8_t role;
    /// What kind of address the other device has.
    uint8_t peerAddressType;
    /// The other device's address.
    BluetoothDeviceAddress peerAddress;
    /// The address that this device uses.
    BluetoothDeviceAddress localResolvablePrivateAddress;
    /// The address that the other device uses.
    BluetoothDeviceAddress peerResolvablePrivateAddress;
    /// How long it is from one meeting to the next.
    uint16_t connInterval;
    /// How many meetings can be left out.
    uint16_t connLatency;
    /// After what silence the connection is lost.
    uint16_t supervisionTimeout;
    /// How exact the other device's clock is.
    uint8_t masterClockAccuracy;
};
struct BluetoothHCIEventLEConnectionUpdateCompleteResults;
typedef struct BluetoothHCIEventLEConnectionUpdateCompleteResults BluetoothHCIEventLEConnectionUpdateCompleteResults;

/// What comes with an event: LE connection update complete.
struct __attribute__((packed)) BluetoothHCIEventLEConnectionUpdateCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// How long it is from one meeting to the next.
    uint16_t connInterval;
    /// How many meetings can be left out.
    uint16_t connLatency;
    /// After what silence the connection is lost.
    uint16_t supervisionTimeout;
};
struct BluetoothHCIEventLEReadRemoteUsedFeaturesCompleteResults;
typedef struct BluetoothHCIEventLEReadRemoteUsedFeaturesCompleteResults BluetoothHCIEventLEReadRemoteUsedFeaturesCompleteResults;

/// What comes with an event: LE read remote used features complete.
struct __attribute__((packed)) BluetoothHCIEventLEReadRemoteUsedFeaturesCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// What both support.
    BluetoothHCISupportedFeatures usedFeatures;
};
struct BluetoothHCIEventDisconnectionCompleteResults;
typedef struct BluetoothHCIEventDisconnectionCompleteResults BluetoothHCIEventDisconnectionCompleteResults;

/// What comes with an event: disconnection complete.
struct BluetoothHCIEventDisconnectionCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// Why it ended.
    BluetoothReasonCode reason;
};
struct BluetoothHCIEventReadSupportedFeaturesResults;
typedef struct BluetoothHCIEventReadSupportedFeaturesResults BluetoothHCIEventReadSupportedFeaturesResults;

/// What comes with an event: read supported features.
struct BluetoothHCIEventReadSupportedFeaturesResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// What it supports.
    BluetoothHCISupportedFeatures supportedFeatures;
};
struct BluetoothHCIEventReadExtendedFeaturesResults;
typedef struct BluetoothHCIEventReadExtendedFeaturesResults BluetoothHCIEventReadExtendedFeaturesResults;

/// What comes with an event: read extended features.
struct BluetoothHCIEventReadExtendedFeaturesResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// What it supports, with the page.
    BluetoothHCIExtendedFeaturesInfo supportedFeaturesInfo;
};
struct BluetoothHCIEventReadRemoteVersionInfoResults;
typedef struct BluetoothHCIEventReadRemoteVersionInfoResults BluetoothHCIEventReadRemoteVersionInfoResults;

/// What comes with an event: read remote version info.
struct BluetoothHCIEventReadRemoteVersionInfoResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// The version of its link manager.
    BluetoothLMPVersion lmpVersion;
    /// Who made it, as a company number.
    BluetoothManufacturerName manufacturerName;
    /// The closer version of its link manager.
    BluetoothLMPSubversion lmpSubversion;
};
struct BluetoothHCIEventRemoteNameRequestResults;
typedef struct BluetoothHCIEventRemoteNameRequestResults BluetoothHCIEventRemoteNameRequestResults;

/// What comes with an event: remote name request.
struct BluetoothHCIEventRemoteNameRequestResults {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// Its name.
    BluetoothDeviceName deviceName;
};
struct BluetoothHCIEventReadClockOffsetResults;
typedef struct BluetoothHCIEventReadClockOffsetResults BluetoothHCIEventReadClockOffsetResults;

/// What comes with an event: read clock offset.
struct BluetoothHCIEventReadClockOffsetResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// How far its clock is from this one's.
    BluetoothClockOffset clockOffset;
};
struct BluetoothHCIEventConnectionRequestResults;
typedef struct BluetoothHCIEventConnectionRequestResults BluetoothHCIEventConnectionRequestResults;

/// What comes with an event: connection request.
struct BluetoothHCIEventConnectionRequestResults {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// What kind of device it is.
    BluetoothClassOfDevice classOfDevice;
    /// What kind of connection it is.
    BluetoothLinkType linkType;
};
struct BluetoothHCIEventLinkKeyNotificationResults;
typedef struct BluetoothHCIEventLinkKeyNotificationResults BluetoothHCIEventLinkKeyNotificationResults;

/// What comes with an event: link key notification.
struct BluetoothHCIEventLinkKeyNotificationResults {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// The key.
    BluetoothKey linkKey;
    /// What kind of key it is.
    BluetoothKeyType keyType;
};
struct BluetoothHCIEventMaxSlotsChangeResults;
typedef struct BluetoothHCIEventMaxSlotsChangeResults BluetoothHCIEventMaxSlotsChangeResults;

/// What comes with an event: max slots change.
struct BluetoothHCIEventMaxSlotsChangeResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// How long a packet can be, in slots.
    BluetoothMaxSlots maxSlots;
};
struct BluetoothHCIEventModeChangeResults;
typedef struct BluetoothHCIEventModeChangeResults BluetoothHCIEventModeChangeResults;

/// What comes with an event: mode change.
struct BluetoothHCIEventModeChangeResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// The mode.
    BluetoothHCIConnectionMode mode;
    /// How often it listens in that mode.
    BluetoothHCIModeInterval modeInterval;
};
struct BluetoothHCIEventReturnLinkKeysResults;
typedef struct BluetoothHCIEventReturnLinkKeysResults BluetoothHCIEventReturnLinkKeysResults;

/// What comes with an event: return link keys.
struct BluetoothHCIEventReturnLinkKeysResults {
    /// How many keys there are.
    uint8_t numLinkKeys;
    struct {
        /// The device.
        BluetoothDeviceAddress deviceAddress;
        /// The key.
        BluetoothKey linkKey;
    /// The keys.
    } linkKeys[1];
};
struct BluetoothHCIEventAuthenticationCompleteResults;
typedef struct BluetoothHCIEventAuthenticationCompleteResults BluetoothHCIEventAuthenticationCompleteResults;

/// What comes with an event: authentication complete.
struct BluetoothHCIEventAuthenticationCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
};
struct BluetoothHCIEventEncryptionChangeResults;
typedef struct BluetoothHCIEventEncryptionChangeResults BluetoothHCIEventEncryptionChangeResults;

/// What comes with an event: encryption change.
struct BluetoothHCIEventEncryptionChangeResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// Whether it is encrypted.
    BluetoothEncryptionEnable enable;
};
struct BluetoothHCIEventChangeConnectionLinkKeyCompleteResults;
typedef struct BluetoothHCIEventChangeConnectionLinkKeyCompleteResults BluetoothHCIEventChangeConnectionLinkKeyCompleteResults;

/// What comes with an event: change connection link key complete.
struct BluetoothHCIEventChangeConnectionLinkKeyCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
};
struct BluetoothHCIEventMasterLinkKeyCompleteResults;
typedef struct BluetoothHCIEventMasterLinkKeyCompleteResults BluetoothHCIEventMasterLinkKeyCompleteResults;

/// What comes with an event: master link key complete.
struct BluetoothHCIEventMasterLinkKeyCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// How long the key is good.
    BluetoothKeyFlag keyFlag;
};
struct BluetoothHCIEventQoSSetupCompleteResults;
typedef struct BluetoothHCIEventQoSSetupCompleteResults BluetoothHCIEventQoSSetupCompleteResults;

/// What comes with an event: qo s setup complete.
struct BluetoothHCIEventQoSSetupCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// The quality.
    BluetoothHCIQualityOfServiceSetupParams setupParams;
};
struct BluetoothHCIEventHardwareErrorResults;
typedef struct BluetoothHCIEventHardwareErrorResults BluetoothHCIEventHardwareErrorResults;

/// What comes with an event: hardware error.
struct BluetoothHCIEventHardwareErrorResults {
    /// What went wrong.
    BluetoothHCIStatus error;
};
struct BluetoothHCIEventFlushOccurredResults;
typedef struct BluetoothHCIEventFlushOccurredResults BluetoothHCIEventFlushOccurredResults;

/// What comes with an event: flush occurred.
struct BluetoothHCIEventFlushOccurredResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
};
struct BluetoothHCIEventRoleChangeResults;
typedef struct BluetoothHCIEventRoleChangeResults BluetoothHCIEventRoleChangeResults;

/// What comes with an event: role change.
struct BluetoothHCIEventRoleChangeResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// The role.
    BluetoothRole role;
};
struct BluetoothHCIEventDataBufferOverflowResults;
typedef struct BluetoothHCIEventDataBufferOverflowResults BluetoothHCIEventDataBufferOverflowResults;

/// What comes with an event: data buffer overflow.
struct BluetoothHCIEventDataBufferOverflowResults {
    /// What kind of connection it is.
    BluetoothLinkType linkType;
};
struct BluetoothHCIEventConnectionPacketTypeResults;
typedef struct BluetoothHCIEventConnectionPacketTypeResults BluetoothHCIEventConnectionPacketTypeResults;

/// What comes with an event: connection packet type.
struct BluetoothHCIEventConnectionPacketTypeResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// Which packets can be used.
    BluetoothPacketType packetType;
};
struct BluetoothHCIEventReadRemoteSupportedFeaturesResults;
typedef struct BluetoothHCIEventReadRemoteSupportedFeaturesResults BluetoothHCIEventReadRemoteSupportedFeaturesResults;

/// What comes with an event: read remote supported features.
struct BluetoothHCIEventReadRemoteSupportedFeaturesResults {
    /// What went wrong.
    BluetoothHCIStatus error;
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// What it supports.
    BluetoothHCISupportedFeatures lmpFeatures;
};
struct BluetoothHCIEventReadRemoteExtendedFeaturesResults;
typedef struct BluetoothHCIEventReadRemoteExtendedFeaturesResults BluetoothHCIEventReadRemoteExtendedFeaturesResults;

/// What comes with an event: read remote extended features.
struct BluetoothHCIEventReadRemoteExtendedFeaturesResults {
    /// What went wrong.
    BluetoothHCIStatus error;
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// The page of features.
    BluetoothHCIPageNumber page;
    /// The last page there is.
    BluetoothHCIPageNumber maxPage;
    /// What it supports.
    BluetoothHCISupportedFeatures lmpFeatures;
};
struct BluetoothHCIEventQoSViolationResults;
typedef struct BluetoothHCIEventQoSViolationResults BluetoothHCIEventQoSViolationResults;

/// What comes with an event: qo s violation.
struct BluetoothHCIEventQoSViolationResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
};
struct BluetoothHCIEventPageScanModeChangeResults;
typedef struct BluetoothHCIEventPageScanModeChangeResults BluetoothHCIEventPageScanModeChangeResults;

/// What comes with an event: page scan mode change.
struct BluetoothHCIEventPageScanModeChangeResults {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// How it listens for calls.
    BluetoothPageScanMode pageScanMode;
};
struct BluetoothHCIEventPageScanRepetitionModeChangeResults;
typedef struct BluetoothHCIEventPageScanRepetitionModeChangeResults BluetoothHCIEventPageScanRepetitionModeChangeResults;

/// What comes with an event: page scan repetition mode change.
struct BluetoothHCIEventPageScanRepetitionModeChangeResults {
    /// The device.
    BluetoothDeviceAddress deviceAddress;
    /// How often it listens for calls.
    BluetoothPageScanRepetitionMode pageScanRepetitionMode;
};
struct BluetoothHCIEventVendorSpecificResults;
typedef struct BluetoothHCIEventVendorSpecificResults BluetoothHCIEventVendorSpecificResults;

/// What comes with an event: vendor specific.
struct BluetoothHCIEventVendorSpecificResults {
    /// How many bytes there are.
    uint8_t length;
    /// The bytes.
    uint8_t data[255];
};
struct BluetoothHCIEventEncryptionKeyRefreshCompleteResults;
typedef struct BluetoothHCIEventEncryptionKeyRefreshCompleteResults BluetoothHCIEventEncryptionKeyRefreshCompleteResults;

/// What comes with an event: encryption key refresh complete.
struct BluetoothHCIEventEncryptionKeyRefreshCompleteResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
};
struct BluetoothHCIEventSniffSubratingResults;
typedef struct BluetoothHCIEventSniffSubratingResults BluetoothHCIEventSniffSubratingResults;

/// What comes with an event: sniff subrating.
struct BluetoothHCIEventSniffSubratingResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// The longest delay of what is sent.
    uint16_t maxTransmitLatency;
    /// The longest delay of what is received.
    uint16_t maxReceiveLatency;
    /// How long the other device stays awake at least.
    uint16_t minRemoteTimeout;
    /// How long this device stays awake at least.
    uint16_t minLocalTimeout;
};
struct BluetoothHCIEventLEMetaResults;
typedef struct BluetoothHCIEventLEMetaResults BluetoothHCIEventLEMetaResults;

/// What comes with an event: LE meta.
struct BluetoothHCIEventLEMetaResults {
    /// How many bytes there are.
    uint8_t length;
    /// The bytes.
    uint8_t data[255];
};
struct BluetoothHCIEventLELongTermKeyRequestResults;
typedef struct BluetoothHCIEventLELongTermKeyRequestResults BluetoothHCIEventLELongTermKeyRequestResults;

/// What comes with an event: LE long term key request.
struct BluetoothHCIEventLELongTermKeyRequestResults {
    /// The connection.
    BluetoothConnectionHandle connectionHandle;
    /// The random number of the key.
    uint8_t randomNumber[8];
    /// The number that says which key is meant.
    uint16_t ediv;
};

#define kNoNotifyProc NULL
#define kNoUserRefCon NULL

struct BluetoothHCIRequestCallbackInfo;
typedef struct BluetoothHCIRequestCallbackInfo BluetoothHCIRequestCallbackInfo;

/// What to call when a request is done.
struct BluetoothHCIRequestCallbackInfo {
    /// What to call.
    mach_vm_address_t userCallback;
    /// What the program gave for it.
    mach_vm_address_t userRefCon;
    /// For the framework.
    mach_vm_address_t internalRefCon;
    /// Which request it is.
    mach_vm_address_t asyncIDRefCon;
    /// Not used.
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

/// Whether a controller is on.
typedef enum {
    /// How the controller is: ON.
    kBluetoothHCIPowerStateON = 1,
    /// How the controller is: OFF.
    kBluetoothHCIPowerStateOFF = 0,
    /// How the controller is: unintialized.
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

/// For serial channels, the channel ID.
typedef uint8_t BluetoothRFCOMMChannelID;
/// For serial channels, the MTU.
typedef uint16_t BluetoothRFCOMMMTU;

/// The parity of a serial line.
enum BluetoothRFCOMMParityType {
    /// The parity of a serial line: no parity.
    kBluetoothRFCOMMParityTypeNoParity = 0,
    /// The parity of a serial line: odd parity.
    kBluetoothRFCOMMParityTypeOddParity,
    /// The parity of a serial line: even parity.
    kBluetoothRFCOMMParityTypeEvenParity,
    /// The parity of a serial line: max parity.
    kBluetoothRFCOMMParityTypeMaxParity
};
typedef enum BluetoothRFCOMMParityType BluetoothRFCOMMParityType;

/// How a serial line can be.
enum BluetoothRFCOMMLineStatus {
    /// How a serial line is: no error.
    BluetoothRFCOMMLineStatusNoError = 0,
    /// How a serial line is: overrun error.
    BluetoothRFCOMMLineStatusOverrunError,
    /// How a serial line is: parity error.
    BluetoothRFCOMMLineStatusParityError,
    /// How a serial line is: framing error.
    BluetoothRFCOMMLineStatusFramingError
};
typedef enum BluetoothRFCOMMLineStatus BluetoothRFCOMMLineStatus;
/// For finding services, the PDUID.
typedef uint8_t BluetoothSDPPDUID;

/// The packets for finding services.
enum {
    /// A packet for finding services: reserved.
    kBluetoothSDPPDUIDReserved = 0,
    /// A packet for finding services: error response.
    kBluetoothSDPPDUIDErrorResponse = 1,
    /// A packet for finding services: service search request.
    kBluetoothSDPPDUIDServiceSearchRequest = 2,
    /// A packet for finding services: service search response.
    kBluetoothSDPPDUIDServiceSearchResponse = 3,
    /// A packet for finding services: service attribute request.
    kBluetoothSDPPDUIDServiceAttributeRequest = 4,
    /// A packet for finding services: service attribute response.
    kBluetoothSDPPDUIDServiceAttributeResponse = 5,
    /// A packet for finding services: service search attribute request.
    kBluetoothSDPPDUIDServiceSearchAttributeRequest = 6,
    /// A packet for finding services: service search attribute response.
    kBluetoothSDPPDUIDServiceSearchAttributeResponse = 7
};
/// For finding services, the error code.
typedef uint16_t BluetoothSDPErrorCode;

/// Why a question for services can fail.
enum {
    /// Why a question for services failed: success.
    kBluetoothSDPErrorCodeSuccess = 0,
    /// Why a question for services failed: reserved.
    kBluetoothSDPErrorCodeReserved = 0,
    /// Why a question for services failed: invalid SDP version.
    kBluetoothSDPErrorCodeInvalidSDPVersion = 1,
    /// Why a question for services failed: invalid service record handle.
    kBluetoothSDPErrorCodeInvalidServiceRecordHandle = 2,
    /// Why a question for services failed: invalid request syntax.
    kBluetoothSDPErrorCodeInvalidRequestSyntax = 3,
    /// Why a question for services failed: invalid PDU size.
    kBluetoothSDPErrorCodeInvalidPDUSize = 4,
    /// Why a question for services failed: invalid continuation state.
    kBluetoothSDPErrorCodeInvalidContinuationState = 5,
    /// Why a question for services failed: insufficient resources.
    kBluetoothSDPErrorCodeInsufficientResources = 6,
    /// Why a question for services failed: reserved start.
    kBluetoothSDPErrorCodeReservedStart = 7,
    /// Why a question for services failed: reserved end.
    kBluetoothSDPErrorCodeReservedEnd = 65535
};
/// For finding services, the transaction ID.
typedef uint16_t BluetoothSDPTransactionID;
/// For finding services, the service record handle.
typedef uint32_t BluetoothSDPServiceRecordHandle;

/// The types of values in service records.
enum {
    /// A type of value in a service record: nil.
    kBluetoothSDPDataElementTypeNil = 0,
    /// A type of value in a service record: unsigned int.
    kBluetoothSDPDataElementTypeUnsignedInt = 1,
    /// A type of value in a service record: signed int.
    kBluetoothSDPDataElementTypeSignedInt = 2,
    /// A type of value in a service record: UUID.
    kBluetoothSDPDataElementTypeUUID = 3,
    /// A type of value in a service record: string.
    kBluetoothSDPDataElementTypeString = 4,
    /// A type of value in a service record: boolean.
    kBluetoothSDPDataElementTypeBoolean = 5,
    /// A type of value in a service record: data element sequence.
    kBluetoothSDPDataElementTypeDataElementSequence = 6,
    /// A type of value in a service record: data element alternative.
    kBluetoothSDPDataElementTypeDataElementAlternative = 7,
    /// A type of value in a service record: URL.
    kBluetoothSDPDataElementTypeURL = 8,
    /// A type of value in a service record: reserved start.
    kBluetoothSDPDataElementTypeReservedStart = 9,
    /// A type of value in a service record: reserved end.
    kBluetoothSDPDataElementTypeReservedEnd = 31
};
/// For finding services, the UUID16.
typedef uint16_t BluetoothSDPUUID16;
/// For finding services, the UUID32.
typedef uint32_t BluetoothSDPUUID32;
/// For finding services, the data element type descriptor.
typedef uint8_t BluetoothSDPDataElementTypeDescriptor;
/// For finding services, the data element size descriptor.
typedef uint8_t BluetoothSDPDataElementSizeDescriptor;
/// For finding services, the service attribute ID.
typedef uint16_t BluetoothSDPServiceAttributeID;

/// Whether low energy devices are asked for more when they are found.
typedef enum {
    /// For low energy, the scan type: passive.
    BluetoothLEScanTypePassive = 0,
    /// For low energy, the scan type: active.
    BluetoothLEScanTypeActive = 1
} BluetoothLEScanType;

/// The kinds of low energy addresses.
typedef enum {
    /// For low energy, the address type: public.
    BluetoothLEAddressTypePublic = 0,
    /// For low energy, the address type: random.
    BluetoothLEAddressTypeRandom = 1
} BluetoothLEAddressType;

/// Which low energy devices are reported.
typedef enum {
    /// For low energy, the scan filter: none.
    BluetoothLEScanFilterNone = 0,
    /// For low energy, the scan filter: safelist.
    BluetoothLEScanFilterSafelist = 1,
    /// For low energy, the scan filter: whitelist.
    BluetoothLEScanFilterWhitelist __attribute__((deprecated("No longer supported."))) = BluetoothLEScanFilterSafelist
} BluetoothLEScanFilter;

/// Whether to look for low energy devices.
typedef enum {
    /// For low energy, the scan: disable.
    BluetoothLEScanDisable = 0,
    /// For low energy, the scan: enable.
    BluetoothLEScanEnable = 1
} BluetoothLEScan;

/// How often low energy devices can meet.
typedef enum {
    /// For low energy, the connection interval: min.
    BluetoothLEConnectionIntervalMin = 6,
    /// For low energy, the connection interval: max.
    BluetoothLEConnectionIntervalMax = 3200
} BluetoothLEConnectionInterval;

/// Whether a low energy device is reported once only.
typedef enum {
    /// For low energy, the scan duplicate filter: disable.
    BluetoothLEScanDuplicateFilterDisable = 0,
    /// For low energy, the scan duplicate filter: enable.
    BluetoothLEScanDuplicateFilterEnable = 1
} BluetoothLEScanDuplicateFilter;

/// How a low energy device can show itself.
typedef enum {
    /// For low energy, the advertising type: connectable undirected.
    BluetoothLEAdvertisingTypeConnectableUndirected = 0,
    /// For low energy, the advertising type: connectable directed.
    BluetoothLEAdvertisingTypeConnectableDirected = 1,
    /// For low energy, the advertising type: discoverable undirected.
    BluetoothLEAdvertisingTypeDiscoverableUndirected = 2,
    /// For low energy, the advertising type: non connectable undirected.
    BluetoothLEAdvertisingTypeNonConnectableUndirected = 3,
    /// For low energy, the advertising type: scan response.
    BluetoothLEAdvertisingTypeScanResponse = 4
} BluetoothLEAdvertisingType;

#ifdef __cplusplus
}
#endif
