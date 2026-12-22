#pragma once
#include <os/availability.h>
#include <CoreMediaIO/CMIOHardwareObject.h>
#include <CoreMediaIO/CMIOHardwareStream.h>

typedef CMIOObjectID CMIODeviceID;
#ifdef __OBJC__
typedef CMIOObjectPropertySelector CMIODevicePropertyID;
#else
typedef int CMIODevicePropertyID;
#endif

#ifdef __cplusplus
extern "C" {
#endif

struct API_AVAILABLE(macos(10.7)) CMIODeviceStreamConfiguration {
    UInt32 mNumberStreams;
    UInt32 mNumberChannels[];
};
typedef struct CMIODeviceStreamConfiguration CMIODeviceStreamConfiguration;

#pragma pack(push, 4)
struct API_AVAILABLE(macos(10.7)) CMIODeviceAVCCommand {
    UInt8 *mCommand;
    UInt32 mCommandLength;
    UInt8 *mResponse;
    UInt32 mResponseLength;
    UInt32 mResponseUsed;
};
#pragma pack(pop)
typedef struct CMIODeviceAVCCommand CMIODeviceAVCCommand;

#pragma pack(push, 4)
struct API_AVAILABLE(macos(10.7)) CMIODeviceRS422Command {
    UInt8 *mCommand;
    UInt32 mCommandLength;
    UInt8 *mResponse;
    UInt32 mResponseLength;
    UInt32 mResponseUsed;
};
#pragma pack(pop)
typedef struct CMIODeviceRS422Command CMIODeviceRS422Command;
typedef OSStatus (*CMIODeviceGetSMPTETimeProc)(void *, UInt64 *, Boolean *, UInt32 *);

#pragma pack(push, 4)
struct API_AVAILABLE(macos(10.7)) CMIODeviceSMPTETimeCallback {
    CMIODeviceGetSMPTETimeProc mGetSMPTETimeProc;
    void *mRefCon;
};
#pragma pack(pop)
typedef struct CMIODeviceSMPTETimeCallback CMIODeviceSMPTETimeCallback;

enum {
    kCMIODevicePropertyScopeInput = 'inpt',
    kCMIODevicePropertyScopeOutput = 'outp',
    kCMIODevicePropertyScopePlayThrough = 'ptru',
    kCMIODeviceClassID = 'adev',
    kCMIODeviceUnknown = kCMIOObjectUnknown
};

enum {
    kCMIOAVCDeviceType_Unknown = 'unkn',
    kCMIOAVCDeviceType_DV_NTSC = 'dvc ',
    kCMIOAVCDeviceType_DV_PAL = 'dvcp',
    kCMIOAVCDeviceType_DVCPro_NTSC = 'dvpn',
    kCMIOAVCDeviceType_DVCPro_PAL = 'dvpp',
    kCMIOAVCDeviceType_DVCPro50_NTSC = 'dv5n',
    kCMIOAVCDeviceType_DVCPro50_PAL = 'dv5p',
    kCMIOAVCDeviceType_DVCPro100_NTSC = 'dv1n',
    kCMIOAVCDeviceType_DVCPro100_PAL = 'dv1p',
    kCMIOAVCDeviceType_DVCPro100_720p = 'dvhp',
    kCMIOAVCDeviceType_DVCProHD_1080i50 = 'dvh5',
    kCMIOAVCDeviceType_DVCProHD_1080i60 = 'dvh6',
    kCMIOAVCDeviceType_MPEG2 = 'mpg2'
};

enum {
    kCMIODeviceAVCSignalModeSD525_60 = 0,
    kCMIODeviceAVCSignalModeSDL525_60 = 4,
    kCMIODeviceAVCSignalModeHD1125_60 = 8,
    kCMIODeviceAVCSignalModeSD625_50 = 128,
    kCMIODeviceAVCSignalModeSDL625_50 = 132,
    kCMIODeviceAVCSignalModeHD1250_50 = 136,
    kCMIODeviceAVCSignalModeMPEG25Mbps_60 = 16,
    kCMIODeviceAVCSignalModeHDV1_60 = 16,
    kCMIODeviceAVCSignalModeMPEG12Mbps_60 = 20,
    kCMIODeviceAVCSignalModeMPEG6Mbps_60 = 24,
    kCMIODeviceAVCSignalModeMPEG25Mbps_50 = 144,
    kCMIODeviceAVCSignalModeHDV1_50 = 144,
    kCMIODeviceAVCSignalModeMPEG12Mbps_50 = 148,
    kCMIODeviceAVCSignalModeMPEG6Mbps_50 = 152,
    kCMIODeviceAVCSignalModeDVHS = 1,
    kCMIODeviceAVCSignalModeVHSNTSC = 5,
    kCMIODeviceAVCSignalModeVHSMPAL = 37,
    kCMIODeviceAVCSignalModeVHSPAL = 165,
    kCMIODeviceAVCSignalModeVHSNPAL = 181,
    kCMIODeviceAVCSignalModeVHSSECAM = 197,
    kCMIODeviceAVCSignalModeVHSMESECAM = 213,
    kCMIODeviceAVCSignalModeSVHS525_60 = 13,
    kCMIODeviceAVCSignalModeSVHS625_50 = 237,
    kCMIODeviceAVCSignalMode8mmNTSC = 6,
    kCMIODeviceAVCSignalMode8mmPAL = 134,
    kCMIODeviceAVCSignalModeHi8NTSC = 14,
    kCMIODeviceAVCSignalModeHi8PAL = 142,
    kCMIODeviceAVCSignalModeMicroMV12Mbps_60 = 36,
    kCMIODeviceAVCSignalModeMicroMV6Mbps_60 = 40,
    kCMIODeviceAVCSignalModeMicroMV12Mbps_50 = 164,
    kCMIODeviceAVCSignalModeMicroMV6Mbps_50 = 168,
    kCMIODeviceAVCSignalModeAudio = 32,
    kCMIODeviceAVCSignalModeHDV2_60 = 26,
    kCMIODeviceAVCSignalModeHDV2_50 = 154,
    kCMIODeviceAVCSignalModeDVCPro25_625_50 = 248,
    kCMIODeviceAVCSignalModeDVCPro25_525_60 = 120,
    kCMIODeviceAVCSignalModeDVCPro50_625_50 = 244,
    kCMIODeviceAVCSignalModeDVCPro50_525_60 = 116,
    kCMIODeviceAVCSignalModeDVCPro100_50 = 240,
    kCMIODeviceAVCSignalModeDVCPro100_60 = 112
};

enum {
    kCMIODevicePropertyPlugIn = 'plug',
    kCMIODevicePropertyDeviceUID = 'uid ',
    kCMIODevicePropertyModelUID = 'muid',
    kCMIODevicePropertyTransportType = 'tran',
    kCMIODevicePropertyDeviceIsAlive = 'livn',
    kCMIODevicePropertyDeviceHasChanged = 'diff',
    kCMIODevicePropertyDeviceIsRunning = 'goin',
    kCMIODevicePropertyDeviceIsRunningSomewhere = 'gone',
    kCMIODevicePropertyDeviceCanBeDefaultDevice = 'dflt',
    kCMIODevicePropertyHogMode = 'oink',
    kCMIODevicePropertyLatency = 'ltnc',
    kCMIODevicePropertyStreams = 'stm#',
    kCMIODevicePropertyStreamConfiguration = 'slay',
    kCMIODevicePropertyDeviceControl = 'pmnh',
    kCMIODevicePropertyDeviceMaster API_DEPRECATED("No longer supported.", macos(10.4, 12.0)) = kCMIODevicePropertyDeviceControl,
    kCMIODevicePropertyExcludeNonDALAccess = 'ixna',
    kCMIODevicePropertyClientSyncDiscontinuity = 'pmcs',
    kCMIODevicePropertySMPTETimeCallback = 'pmsc',
    kCMIODevicePropertyCanProcessAVCCommand = 'pmac',
    kCMIODevicePropertyAVCDeviceType = 'pmat',
    kCMIODevicePropertyAVCDeviceSignalMode = 'pmsm',
    kCMIODevicePropertyCanProcessRS422Command = 'r422',
    kCMIODevicePropertyLinkedCoreAudioDeviceUID = 'plud',
    kCMIODevicePropertyVideoDigitizerComponents = 'vdig',
    kCMIODevicePropertySuspendedByUser = 'sbyu',
    kCMIODevicePropertyLinkedAndSyncedCoreAudioDeviceUID = 'plsd',
    kCMIODevicePropertyIIDCInitialUnitSpace = 'iuns',
    kCMIODevicePropertyIIDCCSRData = 'csrd',
    kCMIODevicePropertyCanSwitchFrameRatesWithoutFrameDrops = 'frnd',
    kCMIODevicePropertyLocation = 'dloc',
    kCMIODevicePropertyDeviceHasStreamingError = 'serr'
};

enum {
    kCMIODevicePropertyLocationUnknown = 0,
    kCMIODevicePropertyLocationBuiltInDisplay = 1,
    kCMIODevicePropertyLocationExternalDisplay = 2,
    kCMIODevicePropertyLocationExternalDevice = 3,
    kCMIODevicePropertyLocationExternalWirelessDevice = 4
};
extern OSStatus CMIODeviceStartStream(CMIODeviceID deviceID, CMIOStreamID streamID) API_AVAILABLE(macos(10.7));
extern OSStatus CMIODeviceStopStream(CMIODeviceID deviceID, CMIOStreamID streamID) API_AVAILABLE(macos(10.7));
extern OSStatus CMIODeviceProcessAVCCommand(CMIODeviceID deviceID, CMIODeviceAVCCommand *ioAVCCommand) API_AVAILABLE(macos(10.7));
extern OSStatus CMIODeviceProcessRS422Command(CMIODeviceID deviceID, CMIODeviceRS422Command *ioRS422Command) API_AVAILABLE(macos(10.7));

#ifdef __cplusplus
}
#endif
