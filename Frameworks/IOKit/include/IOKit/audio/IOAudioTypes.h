#pragma once
#include <os/availability.h>
#include <libkern/OSTypes.h>
#include <mach/message.h>

#ifdef __cplusplus
extern "C" {
#endif

enum _IOAudioEngineMemory {
    kIOAudioStatusBuffer = 0,
    kIOAudioSampleBuffer = 1,
    kIOAudioMixBuffer = 2,
    kIOAudioBytesInInputBuffer = 3,
    kIOAudioBytesInOutputBuffer = 4
};
typedef enum _IOAudioEngineMemory IOAudioEngineMemory;

enum _IOAudioEngineCalls {
    kIOAudioEngineCallRegisterClientBuffer = 0,
    kIOAudioEngineCallUnregisterClientBuffer = 1,
    kIOAudioEngineCallGetConnectionID = 2,
    kIOAudioEngineCallStart = 3,
    kIOAudioEngineCallStop = 4,
    kIOAudioEngineCallGetNearestStartTime = 5
};
typedef enum _IOAudioEngineCalls IOAudioEngineCalls;

#define kIOAudioEngineNumCalls 6

enum _IOAudioEngineTraps {
    kIOAudioEngineTrapPerformClientIO = 0
};
typedef enum _IOAudioEngineTraps IOAudioEngineTraps;

enum _IOAudioEngineNotifications {
    kIOAudioEngineAllNotifications = 0,
    kIOAudioEngineStreamFormatChangeNotification = 1,
    kIOAudioEngineChangeNotification = 2,
    kIOAudioEngineStartedNotification = 3,
    kIOAudioEngineStoppedNotification = 4,
    kIOAudioEnginePausedNotification = 5,
    kIOAudioEngineResumedNotification = 6
};
typedef enum _IOAudioEngineNotifications IOAudioEngineNotifications;

enum _IOAudioEngineState {
    kIOAudioEngineStopped = 0,
    kIOAudioEngineRunning = 1,
    kIOAudioEnginePaused = 2,
    kIOAudioEngineResumed = 3
};
typedef enum _IOAudioEngineState IOAudioEngineState;

struct _IOAudioEngineStatus {
    UInt32 fVersion;
    volatile UInt32 fCurrentLoopCount;
    volatile AbsoluteTime fLastLoopTime;
    volatile UInt32 fEraseHeadSampleFrame;
};
typedef struct _IOAudioEngineStatus IOAudioEngineStatus;

#define kIOAudioEngineCurrentStatusStructVersion 2

struct _IOAudioStreamFormat {
    UInt32 fNumChannels;
    UInt32 fSampleFormat;
    UInt32 fNumericRepresentation;
    UInt8 fBitDepth;
    UInt8 fBitWidth;
    UInt8 fAlignment;
    UInt8 fByteOrder;
    UInt8 fIsMixable;
    UInt32 fDriverTag;
};
typedef struct _IOAudioStreamFormat IOAudioStreamFormat;

#define kFormatExtensionInvalidVersion 0
#define kFormatExtensionCurrentVersion 1

struct _IOAudioStreamFormatExtension {
    UInt32 fVersion;
    UInt32 fFlags;
    UInt32 fFramesPerPacket;
    UInt32 fBytesPerPacket;
};
typedef struct _IOAudioStreamFormatExtension IOAudioStreamFormatExtension;

struct _IOAudioBufferDataDescriptor {
    UInt32 fActualDataByteSize;
    UInt32 fActualNumSampleFrames;
    UInt32 fTotalDataByteSize;
    UInt32 fNominalDataByteSize;
    UInt8 fData[1];
};
typedef struct _IOAudioBufferDataDescriptor IOAudioBufferDataDescriptor;

#define kStreamDataDescriptorInvalidVersion 0
#define kStreamDataDescriptorCurrentVersion 1

struct _IOAudioStreamDataDescriptor {
    UInt32 fVersion;
    UInt32 fNumberOfStreams;
    UInt32 fStreamLength[1];
};
typedef struct _IOAudioStreamDataDescriptor IOAudioStreamDataDescriptor;

struct _IOAudioSampleIntervalDescriptor {
    UInt32 sampleIntervalHi;
    UInt32 sampleIntervalLo;
};
typedef struct _IOAudioSampleIntervalDescriptor IOAudioSampleIntervalDescriptor;

struct _IOAudioSMPTETime {
    SInt16 fSubframes;
    SInt16 fSubframeDivisor;
    UInt32 fCounter;
    UInt32 fType;
    UInt32 fFlags;
    SInt16 fHours;
    SInt16 fMinutes;
    SInt16 fSeconds;
    SInt16 fFrames;
};
typedef struct _IOAudioSMPTETime IOAudioSMPTETime;

enum {
    kIOAudioSMPTETimeType24 = 0,
    kIOAudioSMPTETimeType25 = 1,
    kIOAudioSMPTETimeType30Drop = 2,
    kIOAudioSMPTETimeType30 = 3,
    kIOAudioSMPTETimeType2997 = 4,
    kIOAudioSMPTETimeType2997Drop = 5,
    kIOAudioSMPTETimeType60 = 6,
    kIOAudioSMPTETimeType5994 = 7,
    kIOAudioSMPTETimeType60Drop = 8,
    kIOAudioSMPTETimeType5994Drop = 9,
    kIOAudioSMPTETimeType50 = 10,
    kIOAudioSMPTETimeType2398 = 11
};

enum {
    kIOAudioSMPTETimeValid = (1L << 0),
    kIOAudioSMPTETimeRunning = (1L << 1)
};

struct _IOAudioTimeStamp {
    UInt64 fSampleTime;
    UInt64 fHostTime;
    UInt64 fRateScalar;
    UInt64 fWordClockTime;
    IOAudioSMPTETime fSMPTETime;
    UInt32 fFlags;
    UInt32 fReserved;
};
typedef struct _IOAudioTimeStamp IOAudioTimeStamp;

enum {
    kIOAudioTimeStampSampleTimeValid = (1L << 0),
    kIOAudioTimeStampHostTimeValid = (1L << 1),
    kIOAudioTimeStampRateScalarValid = (1L << 2),
    kIOAudioTimeStampWordClockTimeValid = (1L << 3),
    kIOAudioTimeStampSMPTETimeValid = (1L << 4)
};

enum {
    kIOAudioTimeStampSampleHostTimeValid = (kIOAudioTimeStampSampleTimeValid | kIOAudioTimeStampHostTimeValid)
};

enum _IOAudioStreamDirection {
    kIOAudioStreamDirectionOutput = 0,
    kIOAudioStreamDirectionInput = 1
};
typedef enum _IOAudioStreamDirection IOAudioStreamDirection;

enum {
    kIOAudioDeviceCanBeDefaultNothing = 0,
    kIOAudioDeviceCanBeDefaultInput = (1L << 0),
    kIOAudioDeviceCanBeDefaultOutput = (1L << 1),
    kIOAudioDeviceCanBeSystemOutput = (1L << 2)
};

enum _IOAudioControlCalls {
    kIOAudioControlCallSetValue = 0,
    kIOAudioControlCallGetValue = 1
};
typedef enum _IOAudioControlCalls IOAudioControlCalls;

#define kIOAudioControlNumCalls 2

enum _IOAudioControlNotifications {
    kIOAudioControlValueChangeNotification = 0,
    kIOAudioControlRangeChangeNotification = 1
};
typedef enum _IOAudioControlNotifications IOAudioControlNotifications;

struct _IOAudioNotificationMessage {
    mach_msg_header_t messageHeader;
    UInt32 type;
    UInt32 ref;
    void *sender;
};
typedef struct _IOAudioNotificationMessage IOAudioNotificationMessage;

struct _IOAudioSampleRate {
    UInt32 whole;
    UInt32 fraction;
};
typedef struct _IOAudioSampleRate IOAudioSampleRate;

#define kNoIdleAudioPowerDown 0xffffffffffffffffULL

enum {
    kIOAudioPortTypeOutput = 'outp',
    kIOAudioPortTypeInput = 'inpt',
    kIOAudioPortTypeMixer = 'mixr',
    kIOAudioPortTypePassThru = 'pass',
    kIOAudioPortTypeProcessing = 'proc'
};

enum {
    kIOAudioOutputPortSubTypeInternalSpeaker = 'ispk',
    kIOAudioOutputPortSubTypeExternalSpeaker = 'espk',
    kIOAudioOutputPortSubTypeHeadphones = 'hdpn',
    kIOAudioOutputPortSubTypeLine = 'line',
    kIOAudioOutputPortSubTypeSPDIF = 'spdf',
    kIOAudioInputPortSubTypeInternalMicrophone = 'imic',
    kIOAudioInputPortSubTypeExternalMicrophone = 'emic',
    kIOAudioInputPortSubTypeCD = 'cd  ',
    kIOAudioInputPortSubTypeLine = 'line',
    kIOAudioInputPortSubTypeSPDIF = 'spdf'
};

enum {
    kIOAudioControlTypeLevel = 'levl',
    kIOAudioControlTypeToggle = 'togl',
    kIOAudioControlTypeJack = 'jack',
    kIOAudioControlTypeSelector = 'slct'
};

enum {
    kIOAudioLevelControlSubTypeVolume = 'vlme',
    kIOAudioLevelControlSubTypeLFEVolume = 'subv',
    kIOAudioLevelControlSubTypePRAMVolume = 'pram',
    kIOAudioToggleControlSubTypeMute = 'mute',
    kIOAudioToggleControlSubTypeSolo = 'solo',
    kIOAudioToggleControlSubTypeLFEMute = 'subm',
    kIOAudioToggleControlSubTypeiSubAttach = 'atch',
    kIOAudioToggleControlSubTypePhantomPower = 'phan',
    kIOAudioToggleControlSubTypePhaseInvert = 'phsi',
    kIOAudioSelectorControlSubTypeOutput = 'outp',
    kIOAudioSelectorControlSubTypeInput = 'inpt',
    kIOAudioSelectorControlSubTypeClockSource = 'clck',
    kIOAudioSelectorControlSubTypeDestination = 'dest',
    kIOAudioSelectorControlSubTypeChannelNominalLineLevel = 'nlev',
    kIOAudioSelectorControlSubTypeChannelLevelPlus4dBu = '4dbu',
    kIOAudioSelectorControlSubTypeChannelLevelMinus10dBV = '10db',
    kIOAudioSelectorControlSubTypeChannelLevelMinus20dBV = '20db',
    kIOAudioSelectorControlSubTypeChannelLevelMicLevel = 'micl',
    kIOAudioSelectorControlSubTypeChannelLevelInstrumentLevel = 'istl',
    kIOAudioSelectorControlSubTypeChannelHighPassFilter = 'hipf'
};

enum {
    kIOAudioControlUsageOutput = 'outp',
    kIOAudioControlUsageInput = 'inpt',
    kIOAudioControlUsagePassThru = 'pass',
    kIOAudioControlUsageCoreAudioProperty = 'prop'
};

enum {
    kIOAudioControlChannelNumberInactive = -1,
    kIOAudioControlChannelIDAll = 0,
    kIOAudioControlChannelIDDefaultLeft = 1,
    kIOAudioControlChannelIDDefaultRight = 2,
    kIOAudioControlChannelIDDefaultCenter = 3,
    kIOAudioControlChannelIDDefaultLeftRear = 4,
    kIOAudioControlChannelIDDefaultRightRear = 5,
    kIOAudioControlChannelIDDefaultSub = 6,
    kIOAudioControlChannelIDDefaultFrontLeftCenter = 7,
    kIOAudioControlChannelIDDefaultFrontRightCenter = 8,
    kIOAudioControlChannelIDDefaultRearCenter = 9,
    kIOAudioControlChannelIDDefaultSurroundLeft = 10,
    kIOAudioControlChannelIDDefaultSurroundRight = 11
};

enum {
    kIOAudioSelectorControlSelectionValueNone = 'none',
    kIOAudioSelectorControlSelectionValueInternalSpeaker = 'ispk',
    kIOAudioSelectorControlSelectionValueExternalSpeaker = 'espk',
    kIOAudioSelectorControlSelectionValueHeadphones = 'hdpn',
    kIOAudioSelectorControlSelectionValueInternalMicrophone = 'imic',
    kIOAudioSelectorControlSelectionValueExternalMicrophone = 'emic',
    kIOAudioSelectorControlSelectionValueCD = 'cd  ',
    kIOAudioSelectorControlSelectionValueLine = 'line',
    kIOAudioSelectorControlSelectionValueSPDIF = 'spdf'
};

enum {
    kIOAudioStreamSampleFormatLinearPCM = 'lpcm',
    kIOAudioStreamSampleFormatIEEEFloat = 'ieee',
    kIOAudioStreamSampleFormatALaw = 'alaw',
    kIOAudioStreamSampleFormatMuLaw = 'ulaw',
    kIOAudioStreamSampleFormatMPEG = 'mpeg',
    kIOAudioStreamSampleFormatAC3 = 'ac-3',
    kIOAudioStreamSampleFormat1937AC3 = 'cac3',
    kIOAudioStreamSampleFormat1937MPEG1 = 'mpg1',
    kIOAudioStreamSampleFormat1937MPEG2 = 'mpg2',
    kIOAudioStreamSampleFormatTimeCode = 'time'
};

enum {
    kIOAudioStreamNumericRepresentationSignedInt = 'sint',
    kIOAudioStreamNumericRepresentationUnsignedInt = 'uint',
    kIOAudioStreamNumericRepresentationIEEE754Float = 'flot'
};

enum {
    kIOAudioClockSelectorTypeInternal = 'int ',
    kIOAudioClockSelectorTypeExternal = 'ext ',
    kIOAudioClockSelectorTypeAESEBU = 'asbu',
    kIOAudioClockSelectorTypeTOSLink = 'tosl',
    kIOAudioClockSelectorTypeSPDIF = 'spdf',
    kIOAudioClockSelectorTypeADATOptical = 'adto',
    kIOAudioClockSelectorTypeADAT9Pin = 'adt9',
    kIOAudioClockSelectorTypeSMPTE = 'smpt',
    kIOAudioClockSelectorTypeVideo = 'vdeo',
    kIOAudioClockSelectorTypeControl = 'cnrl',
    kIOAudioClockSelectorTypeOther = 'othr'
};

enum {
    kIOAudioStreamAlignmentLowByte = 0,
    kIOAudioStreamAlignmentHighByte = 1
};

enum {
    kIOAudioStreamByteOrderBigEndian = 0,
    kIOAudioStreamByteOrderLittleEndian = 1
};

enum {
    kIOAudioLevelControlNegativeInfinity = 4294967295U
};

enum {
    kIOAudioBuiltInSystemClockDomain = 7567731,
    kIOAudioNewClockDomain = 4294967295U
};

enum {
    kIOAudioDeviceTransportTypeBuiltIn = 'bltn',
    kIOAudioDeviceTransportTypePCI = 'pci ',
    kIOAudioDeviceTransportTypeUSB = 'usb ',
    kIOAudioDeviceTransportTypeFireWire = '1394',
    kIOAudioDeviceTransportTypeNetwork = 'ntwk',
    kIOAudioDeviceTransportTypeWireless = 'wrls',
    kIOAudioDeviceTransportTypeOther = 'othr',
    kIOAudioDeviceTransportTypeBluetooth = 'blue',
    kIOAudioDeviceTransportTypeVirtual = 'virt',
    kIOAudioDeviceTransportTypeDisplayPort = 'dprt',
    kIOAudioDeviceTransportTypeHdmi = 'hdmi',
    kIOAudioDeviceTransportTypeAVB = 'eavb',
    kIOAudioDeviceTransportTypeThunderbolt = 'thun'
};

enum {
    OUTPUT_NULL = 256,
    INPUT_NULL = 257
};

enum {
    INPUT_UNDEFINED = 512,
    INPUT_MICROPHONE = 513,
    INPUT_DESKTOP_MICROPHONE = 514,
    INPUT_PERSONAL_MICROPHONE = 515,
    INPUT_OMNIDIRECTIONAL_MICROPHONE = 516,
    INPUT_MICROPHONE_ARRAY = 517,
    INPUT_PROCESSING_MICROPHONE_ARRAY = 518,
    INPUT_MODEM_AUDIO = 519
};

enum {
    OUTPUT_UNDEFINED = 768,
    OUTPUT_SPEAKER = 769,
    OUTPUT_HEADPHONES = 770,
    OUTPUT_HEAD_MOUNTED_DISPLAY_AUDIO = 771,
    OUTPUT_DESKTOP_SPEAKER = 772,
    OUTPUT_ROOM_SPEAKER = 773,
    OUTPUT_COMMUNICATION_SPEAKER = 774,
    OUTPUT_LOW_FREQUENCY_EFFECTS_SPEAKER = 775
};

enum {
    BIDIRECTIONAL_UNDEFINED = 1024,
    BIDIRECTIONAL_HANDSET = 1025,
    BIDIRECTIONAL_HEADSET = 1026,
    BIDIRECTIONAL_SPEAKERPHONE_NO_ECHO_REDX = 1027,
    BIDIRECTIONAL_ECHO_SUPPRESSING_SPEAKERPHONE = 1028,
    BIDIRECTIONAL_ECHO_CANCELING_SPEAKERPHONE = 1029
};

enum {
    TELEPHONY_UNDEFINED = 1280,
    TELEPHONY_PHONE_LINE = 1281,
    TELEPHONY_TELEPHONE = 1282,
    TELEPHONY_DOWN_LINE_PHONE = 1283
};

enum {
    EXTERNAL_UNDEFINED = 1536,
    EXTERNAL_ANALOG_CONNECTOR = 1537,
    EXTERNAL_DIGITAL_AUDIO_INTERFACE = 1538,
    EXTERNAL_LINE_CONNECTOR = 1539,
    EXTERNAL_LEGACY_AUDIO_CONNECTOR = 1540,
    EXTERNAL_SPDIF_INTERFACE = 1541,
    EXTERNAL_1394_DA_STREAM = 1542,
    EXTERNAL_1394_DV_STREAM_SOUNDTRACK = 1543,
    EXTERNAL_ADAT = 1544,
    EXTERNAL_TDIF = 1545,
    EXTERNAL_MADI = 1546
};

enum {
    EMBEDDED_UNDEFINED = 1792,
    EMBEDDED_LEVEL_CALIBRATION_NOISE_SOURCE = 1793,
    EMBEDDED_EQUALIZATION_NOISE = 1794,
    EMBEDDED_CD_PLAYER = 1795,
    EMBEDDED_DAT = 1796,
    EMBEDDED_DCC = 1797,
    EMBEDDED_MINIDISK = 1798,
    EMBEDDED_ANALOG_TAPE = 1799,
    EMBEDDED_PHONOGRAPH = 1800,
    EMBEDDED_VCR_AUDIO = 1801,
    EMBEDDED_VIDEO_DISC_AUDIO = 1802,
    EMBEDDED_DVD_AUDIO = 1803,
    EMBEDDED_TV_TUNER_AUDIO = 1804,
    EMBEDDED_SATELLITE_RECEIVER_AUDIO = 1805,
    EMBEDDED_CABLE_TUNER_AUDIO = 1806,
    EMBEDDED_DSS_AUDIO = 1807,
    EMBEDDED_RADIO_RECEIVER = 1808,
    EMBEDDED_RADIO_TRANSMITTER = 1809,
    EMBEDDED_MULTITRACK_RECORDER = 1810,
    EMBEDDED_SYNTHESIZER = 1811
};

enum {
    PROCESSOR_UNDEFINED = 2048,
    PROCESSOR_GENERAL = 2049
};

#define kIOAudioChannelLabel_Discrete_field_ba 16

enum {
    kIOAudioChannelLabel_Unknown = 4294967295U,
    kIOAudioChannelLabel_Unused = 0,
    kIOAudioChannelLabel_UseCoordinates = 100,
    kIOAudioChannelLabel_Left = 1,
    kIOAudioChannelLabel_Right = 2,
    kIOAudioChannelLabel_Center = 3,
    kIOAudioChannelLabel_LFEScreen = 4,
    kIOAudioChannelLabel_LeftSurround = 5,
    kIOAudioChannelLabel_RightSurround = 6,
    kIOAudioChannelLabel_LeftCenter = 7,
    kIOAudioChannelLabel_RightCenter = 8,
    kIOAudioChannelLabel_CenterSurround = 9,
    kIOAudioChannelLabel_LeftSurroundDirect = 10,
    kIOAudioChannelLabel_RightSurroundDirect = 11,
    kIOAudioChannelLabel_TopCenterSurround = 12,
    kIOAudioChannelLabel_VerticalHeightLeft = 13,
    kIOAudioChannelLabel_VerticalHeightCenter = 14,
    kIOAudioChannelLabel_VerticalHeightRight = 15,
    kIOAudioChannelLabel_TopBackLeft = 16,
    kIOAudioChannelLabel_TopBackCenter = 17,
    kIOAudioChannelLabel_TopBackRight = 18,
    kIOAudioChannelLabel_RearSurroundLeft = 33,
    kIOAudioChannelLabel_RearSurroundRight = 34,
    kIOAudioChannelLabel_LeftWide = 35,
    kIOAudioChannelLabel_RightWide = 36,
    kIOAudioChannelLabel_LFE2 = 37,
    kIOAudioChannelLabel_LeftTotal = 38,
    kIOAudioChannelLabel_RightTotal = 39,
    kIOAudioChannelLabel_HearingImpaired = 40,
    kIOAudioChannelLabel_Narration = 41,
    kIOAudioChannelLabel_Mono = 42,
    kIOAudioChannelLabel_DialogCentricMix = 43,
    kIOAudioChannelLabel_CenterSurroundDirect = 44,
    kIOAudioChannelLabel_Haptic = 45,
    kIOAudioChannelLabel_LeftTopFront = kIOAudioChannelLabel_VerticalHeightLeft,
    kIOAudioChannelLabel_CenterTopFront = kIOAudioChannelLabel_VerticalHeightCenter,
    kIOAudioChannelLabel_RightTopFront = kIOAudioChannelLabel_VerticalHeightRight,
    kIOAudioChannelLabel_LeftTopMiddle = 49,
    kIOAudioChannelLabel_CenterTopMiddle = kIOAudioChannelLabel_TopCenterSurround,
    kIOAudioChannelLabel_RightTopMiddle = 51,
    kIOAudioChannelLabel_LeftTopRear = 52,
    kIOAudioChannelLabel_CenterTopRear = 53,
    kIOAudioChannelLabel_RightTopRear = 54,
    kIOAudioChannelLabel_Ambisonic_W = 200,
    kIOAudioChannelLabel_Ambisonic_X = 201,
    kIOAudioChannelLabel_Ambisonic_Y = 202,
    kIOAudioChannelLabel_Ambisonic_Z = 203,
    kIOAudioChannelLabel_MS_Mid = 204,
    kIOAudioChannelLabel_MS_Side = 205,
    kIOAudioChannelLabel_XY_X = 206,
    kIOAudioChannelLabel_XY_Y = 207,
    kIOAudioChannelLabel_HeadphonesLeft = 301,
    kIOAudioChannelLabel_HeadphonesRight = 302,
    kIOAudioChannelLabel_ClickTrack = 304,
    kIOAudioChannelLabel_ForeignLanguage = 305,
    kIOAudioChannelLabel_Discrete = 400,
    kIOAudioChannelLabel_Discrete_0 = (1 << 16) | 0,
    kIOAudioChannelLabel_Discrete_1 = (1 << 16) | 1,
    kIOAudioChannelLabel_Discrete_2 = (1 << 16) | 2,
    kIOAudioChannelLabel_Discrete_3 = (1 << 16) | 3,
    kIOAudioChannelLabel_Discrete_4 = (1 << 16) | 4,
    kIOAudioChannelLabel_Discrete_5 = (1 << 16) | 5,
    kIOAudioChannelLabel_Discrete_6 = (1 << 16) | 6,
    kIOAudioChannelLabel_Discrete_7 = (1 << 16) | 7,
    kIOAudioChannelLabel_Discrete_8 = (1 << 16) | 8,
    kIOAudioChannelLabel_Discrete_9 = (1 << 16) | 9,
    kIOAudioChannelLabel_Discrete_10 = (1 << 16) | 10,
    kIOAudioChannelLabel_Discrete_11 = (1 << 16) | 11,
    kIOAudioChannelLabel_Discrete_12 = (1 << 16) | 12,
    kIOAudioChannelLabel_Discrete_13 = (1 << 16) | 13,
    kIOAudioChannelLabel_Discrete_14 = (1 << 16) | 14,
    kIOAudioChannelLabel_Discrete_15 = (1 << 16) | 15,
    kIOAudioChannelLabel_Discrete_65535 = (1 << 16) | 65535
};

#ifdef __cplusplus
}
#endif
