#pragma once
#include <os/availability.h>

#define kIOPropertySMARTCapableKey "SMART Capable"

#include <IOKit/IOReturn.h>
#include <IOKit/IOTypes.h>
#include <CoreFoundation/CFPlugIn.h>
#include <CoreFoundation/CFPlugInCOM.h>
#include <IOKit/IOCFPlugIn.h>
#include <IOKit/storage/ata/IOATAStorageDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kATASMARTOffLineCollectionNeverStarted = 0,
    kATASMARTOffLineCollectionNoError = 2,
    kATASMARTOffLineCollectionSuspendedByHost = 4,
    kATASMARTOffLineCollectionAbortedByHost = 5,
    kATASMARTOffLineCollectionFatalError = 6,
    kATASMARTOffLineCollectionMask = 127
};

enum {
    kATASMARTSelfTestStatusNoError = 0,
    kATASMARTSelfTestStatusAbortedByHost = 1,
    kATASMARTSelfTestStatusInterruptedByReset = 2,
    kATASMARTSelfTestStatusFatalError = 3,
    kATASMARTSelfTestStatusPreviousTestUnknownFailure = 4,
    kATASMARTSelfTestStatusPreviousTestElectricalFailure = 5,
    kATASMARTSelfTestStatusPreviousTestServoFailure = 6,
    kATASMARTSelfTestStatusPreviousTestReadFailure = 7,
    kATASMARTSelfTestStatusInProgress = 15
};

struct ATASMARTData {
    UInt8 vendorSpecific1[362];
    UInt8 offLineDataCollectionStatus;
    UInt8 selfTestExecutionStatus;
    UInt8 secondsToCompleteOffLineActivity[2];
    UInt8 vendorSpecific2;
    UInt8 offLineDataCollectionCapability;
    UInt8 SMARTCapability[2];
    UInt8 errorLoggingCapability;
    UInt8 vendorSpecific3;
    UInt8 shortTestPollingInterval;
    UInt8 extendedTestPollingInterval;
    UInt8 reserved[12];
    UInt8 vendorSpecific4[125];
    UInt8 checksum;
};
typedef struct ATASMARTData ATASMARTData;

struct ATASMARTDataThresholds {
    UInt8 vendorSpecific1[362];
    UInt8 vendorSpecific2[149];
    UInt8 checksum;
};
typedef struct ATASMARTDataThresholds ATASMARTDataThresholds;

struct ATASMARTLogEntry {
    UInt8 numberOfSectors;
    UInt8 reserved;
};
typedef struct ATASMARTLogEntry ATASMARTLogEntry;

struct ATASMARTLogDirectory {
    UInt8 SMARTLoggingVersion[2];
    ATASMARTLogEntry entries[255];
};
typedef struct ATASMARTLogDirectory ATASMARTLogDirectory;

struct IOATASMARTInterface {
    void *_reserved;
    HRESULT (*QueryInterface)(void *, REFIID, LPVOID *);
    ULONG (*AddRef)(void *);
    ULONG (*Release)(void *);
    UInt16 version;
    UInt16 revision;
    IOReturn (*SMARTEnableDisableOperations)(void *, Boolean);
    IOReturn (*SMARTEnableDisableAutosave)(void *, Boolean);
    IOReturn (*SMARTReturnStatus)(void *, Boolean *);
    IOReturn (*SMARTExecuteOffLineImmediate)(void *, Boolean);
    IOReturn (*SMARTReadData)(void *, ATASMARTData *);
    IOReturn (*SMARTValidateReadData)(void *, const ATASMARTData *);
    IOReturn (*SMARTReadDataThresholds)(void *, ATASMARTDataThresholds *);
    IOReturn (*SMARTReadLogDirectory)(void *, ATASMARTLogDirectory *);
    IOReturn (*SMARTReadLogAtAddress)(void *, UInt32, void *, UInt32);
    IOReturn (*SMARTWriteLogAtAddress)(void *, UInt32, const void *, UInt32);
    IOReturn (*GetATAIdentifyData)(void *, void *, UInt32, UInt32 *);
};
typedef struct IOATASMARTInterface IOATASMARTInterface;

#ifdef __cplusplus
}
#endif
