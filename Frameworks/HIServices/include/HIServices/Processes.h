#pragma once
#include <os/availability.h>
#include <sys/types.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kNoProcess = 0,
    kSystemProcess = 1,
    kCurrentProcess = 2
};
typedef UInt16 LaunchFlags;

enum {
    launchContinue = 16384,
    launchNoFileFlags = 2048,
    launchUseMinimum = 1024,
    launchDontSwitch = 512,
    launchAllow24Bit = 256,
    launchInhibitDaemon = 128
};

#pragma pack(push, 2)
struct AppParameters {
    struct {
        UInt16 what;
        UInt32 message;
        UInt32 when;
        Point where;
        UInt16 modifiers;
    } theMsgEvent;
    UInt32 eventRefCon;
    UInt32 messageLength;
};
#pragma pack(pop)
typedef struct AppParameters AppParameters;
typedef AppParameters *AppParametersPtr;

#pragma pack(push, 2)
struct LaunchParamBlockRec {
    UInt32 reserved1;
    UInt16 reserved2;
    UInt16 launchBlockID;
    UInt32 launchEPBLength;
    UInt16 launchFileFlags;
    LaunchFlags launchControlFlags;
    FSRefPtr launchAppRef;
    ProcessSerialNumber launchProcessSN;
    UInt32 launchPreferredSize;
    UInt32 launchMinimumSize;
    UInt32 launchAvailableSize;
    AppParametersPtr launchAppParameters;
};
#pragma pack(pop)
typedef struct LaunchParamBlockRec LaunchParamBlockRec;
typedef LaunchParamBlockRec *LaunchPBPtr;

enum {
    extendedBlock = 19523,
    extendedBlockLen = sizeof(LaunchParamBlockRec) - 12
};

enum {
    modeReserved = 16777216,
    modeControlPanel = 524288,
    modeLaunchDontSwitch = 262144,
    modeDeskAccessory = 131072,
    modeMultiLaunch = 65536,
    modeNeedSuspendResume = 16384,
    modeCanBackground = 4096,
    modeDoesActivateOnFGSwitch = 2048,
    modeOnlyBackground = 1024,
    modeGetFrontClicks = 512,
    modeGetAppDiedMsg = 256,
    mode32BitCompatible = 128,
    modeHighLevelEventAware = 64,
    modeLocalAndRemoteHLEvents = 32,
    modeStationeryAware = 16,
    modeUseTextEditServices = 8,
    modeDisplayManagerAware = 4
};
typedef UInt32 ProcessApplicationTransformState;

enum {
    kProcessTransformToForegroundApplication = 1,
    kProcessTransformToBackgroundApplication = 2,
    kProcessTransformToUIElementApplication = 4
};

#pragma pack(push, 2)
struct ProcessInfoRec {
    UInt32 processInfoLength;
    StringPtr processName;
    ProcessSerialNumber processNumber;
    UInt32 processType;
    OSType processSignature;
    UInt32 processMode;
    Ptr processLocation;
    UInt32 processSize;
    UInt32 processFreeMem;
    ProcessSerialNumber processLauncher;
    UInt32 processLaunchDate;
    UInt32 processActiveTime;
    FSRefPtr processAppRef;
};
#pragma pack(pop)
typedef struct ProcessInfoRec ProcessInfoRec;
typedef ProcessInfoRec *ProcessInfoRecPtr;

#pragma pack(push, 2)
struct ProcessInfoExtendedRec {
    UInt32 processInfoLength;
    StringPtr processName;
    ProcessSerialNumber processNumber;
    UInt32 processType;
    OSType processSignature;
    UInt32 processMode;
    Ptr processLocation;
    UInt32 processSize;
    UInt32 processFreeMem;
    ProcessSerialNumber processLauncher;
    UInt32 processLaunchDate;
    UInt32 processActiveTime;
    FSRefPtr processAppRef;
    UInt32 processTempMemTotal;
    UInt32 processPurgeableTempMemTotal;
};
#pragma pack(pop)
typedef struct ProcessInfoExtendedRec ProcessInfoExtendedRec;
typedef ProcessInfoExtendedRec *ProcessInfoExtendedRecPtr;

#pragma pack(push, 2)
struct SizeResourceRec {
    UInt16 flags;
    UInt32 preferredHeapSize;
    UInt32 minimumHeapSize;
};
#pragma pack(pop)
typedef struct SizeResourceRec SizeResourceRec;
typedef SizeResourceRec *SizeResourceRecPtr;
typedef SizeResourceRecPtr *SizeResourceRecHandle;

enum {
    kProcessDictionaryIncludeAllInformationMask = (int)4294967295U
};

enum {
    kQuitBeforeNormalTimeMask = 1,
    kQuitAtNormalTimeMask = 2,
    kQuitBeforeFBAsQuitMask = 4,
    kQuitBeforeShellQuitsMask = 8,
    kQuitBeforeTerminatorAppQuitsMask = 16,
    kQuitNeverMask = 32,
    kQuitOptionsMask = 127,
    kQuitNotQuitDuringInstallMask = 256,
    kQuitNotQuitDuringLogoutMask = 512
};
extern OSErr LaunchApplication(LaunchPBPtr LaunchParams) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern OSErr GetCurrentProcess(ProcessSerialNumber *pPSN) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern OSErr GetFrontProcess(ProcessSerialNumber *pPSN) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern OSErr GetNextProcess(ProcessSerialNumber *pPSN) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern OSErr GetProcessInformation(const ProcessSerialNumber *PSN, ProcessInfoRec *info) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern CFDictionaryRef ProcessInformationCopyDictionary(const ProcessSerialNumber *PSN, UInt32 infoToReturn) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
extern OSErr SetFrontProcess(const ProcessSerialNumber *pPSN) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

enum {
    kSetFrontProcessFrontWindowOnly = (1 << 0),
    kSetFrontProcessCausedByUser = (1 << 1)
};
extern OSStatus SetFrontProcessWithOptions(const ProcessSerialNumber *inProcess, OptionBits inOptions) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
extern OSErr WakeUpProcess(const ProcessSerialNumber *PSN) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern OSErr SameProcess(const ProcessSerialNumber *PSN1, const ProcessSerialNumber *PSN2, Boolean *result) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
void ExitToShell(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern OSErr KillProcess(const ProcessSerialNumber *inProcess) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
extern OSStatus GetProcessBundleLocation(const ProcessSerialNumber *psn, FSRef *location) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern OSStatus CopyProcessName(const ProcessSerialNumber *psn, CFStringRef *name) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern OSStatus GetProcessPID(const ProcessSerialNumber *psn, pid_t *pid) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern OSStatus GetProcessForPID(pid_t pid, ProcessSerialNumber *psn) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern Boolean IsProcessVisible(const ProcessSerialNumber *psn) API_DEPRECATED("No longer supported.", macos(10.1, 10.9));
extern OSErr ShowHideProcess(const ProcessSerialNumber *psn, Boolean visible) API_DEPRECATED("No longer supported.", macos(10.1, 10.9));
extern OSStatus TransformProcessType(const ProcessSerialNumber *psn, ProcessApplicationTransformState transformState) API_AVAILABLE(macos(10.3));

enum {
    initDev = 0,
    hitDev = 1,
    closeDev = 2,
    nulDev = 3,
    updateDev = 4,
    activDev = 5,
    deactivDev = 6,
    keyEvtDev = 7,
    macDev = 8,
    undoDev = 9,
    cutDev = 10,
    copyDev = 11,
    pasteDev = 12,
    clearDev = 13,
    cursorDev = 14
};

enum {
    cdevGenErr = -1,
    cdevMemErr = 0,
    cdevResErr = 1,
    cdevUnset = 3
};

#ifdef __cplusplus
}
#endif
