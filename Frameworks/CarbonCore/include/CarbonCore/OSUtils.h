#pragma once
#include <os/availability.h>
#include <CarbonCore/DateTimeUtils.h>
#include <CoreFoundation/CFString.h>
#include <Availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.4)) {
    sortsBefore = -1,
    sortsEqual = 0,
    sortsAfter = 1
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    dummyType = 0,
    vType = 1,
    ioQType = 2,
    drvQType = 3,
    evType = 4,
    fsQType = 5,
    sIQType = 6,
    dtQType = 7,
    nmType = 8
};
typedef SignedByte QTypes;

#pragma pack(push, 2)
struct QElem {
    struct QElem *qLink;
    short qType;
    short qData[1];
};
#pragma pack(pop)
typedef struct QElem QElem;
typedef QElem *QElemPtr;

#pragma pack(push, 2)
struct QHdr {
    volatile short qFlags;
    volatile QElemPtr qHead;
    volatile QElemPtr qTail;
};
#pragma pack(pop)
typedef struct QHdr QHdr;
typedef QHdr *QHdrPtr;

#pragma pack(push, 2)
struct MachineLocation {
    Fract latitude;
    Fract longitude;
    union {
        long gmtDelta;
        struct {
            SInt8 pad[3];
            SInt8 Delta;
        } dls;
    } u;
};
#pragma pack(pop)
typedef struct MachineLocation MachineLocation;
extern Boolean IsMetric(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void Delay(unsigned long numTicks, unsigned long *finalTicks) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void Enqueue(QElemPtr qElement, QHdrPtr qHeader) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr Dequeue(QElemPtr qElement, QHdrPtr qHeader) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void ReadLocation(MachineLocation *loc) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt32 TickCount(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern CFStringRef CSCopyUserName(Boolean useShortName) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern CFStringRef CSCopyMachineName(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.4)) {
    useFree = 0,
    useATalk = 1,
    useAsync = 2,
    useExtClk = 3,
    useMIDI = 4
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    false32b = 0,
    true32b = 1
};
typedef void *SysPPtr;
typedef void (*DeferredTaskProcPtr)(long);
typedef DeferredTaskProcPtr DeferredTaskUPP;
extern DeferredTaskUPP NewDeferredTaskUPP(DeferredTaskProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeDeferredTaskUPP(DeferredTaskUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeDeferredTaskUPP(long dtParam, DeferredTaskUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#pragma pack(push, 2)
struct DeferredTask {
    volatile QElemPtr qLink;
    short qType;
    volatile short dtFlags;
    DeferredTaskUPP dtAddr;
    long dtParam;
    long dtReserved;
};
#pragma pack(pop)
typedef struct DeferredTask DeferredTask;
typedef DeferredTask *DeferredTaskPtr;

#ifdef __cplusplus
}
#endif
