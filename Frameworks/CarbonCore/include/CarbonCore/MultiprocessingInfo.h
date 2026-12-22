#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern OSStatus MPGetNextCpuID(MPCoherenceID owningCoherenceID, MPCpuID *cpuID) API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
extern OSStatus MPGetNextTaskID(MPProcessID owningProcessID, MPTaskID *taskID) API_DEPRECATED("No longer supported.", macos(10.4, 10.7));

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPQueueInfoVersion = 1L | (kOpaqueQueueID << 16),
    kMPSemaphoreInfoVersion = 1L | (kOpaqueSemaphoreID << 16),
    kMPEventInfoVersion = 1L | (kOpaqueEventID << 16),
    kMPCriticalRegionInfoVersion = 1L | (kOpaqueCriticalRegionID << 16),
    kMPNotificationInfoVersion = 1L | (kOpaqueNotificationID << 16),
    kMPAddressSpaceInfoVersion = 1L | (kOpaqueAddressSpaceID << 16)
};

struct MPQueueInfo {
    PBVersion version;
    MPProcessID processID;
    OSType queueName;
    ItemCount nWaiting;
    MPTaskID waitingTaskID;
    ItemCount nMessages;
    ItemCount nReserved;
    void *p1;
    void *p2;
    void *p3;
};
typedef struct MPQueueInfo MPQueueInfo;

struct MPSemaphoreInfo {
    PBVersion version;
    MPProcessID processID;
    OSType semaphoreName;
    ItemCount nWaiting;
    MPTaskID waitingTaskID;
    ItemCount maximum;
    ItemCount count;
};
typedef struct MPSemaphoreInfo MPSemaphoreInfo;

struct MPEventInfo {
    PBVersion version;
    MPProcessID processID;
    OSType eventName;
    ItemCount nWaiting;
    MPTaskID waitingTaskID;
    MPEventFlags events;
};
typedef struct MPEventInfo MPEventInfo;

struct MPCriticalRegionInfo {
    PBVersion version;
    MPProcessID processID;
    OSType regionName;
    ItemCount nWaiting;
    MPTaskID waitingTaskID;
    MPTaskID owningTask;
    ItemCount count;
};
typedef struct MPCriticalRegionInfo MPCriticalRegionInfo;

struct MPNotificationInfo {
    PBVersion version;
    MPProcessID processID;
    OSType notificationName;
    MPQueueID queueID;
    void *p1;
    void *p2;
    void *p3;
    MPEventID eventID;
    MPEventFlags events;
    MPSemaphoreID semaphoreID;
};
typedef struct MPNotificationInfo MPNotificationInfo;

struct MPAddressSpaceInfo {
    PBVersion version;
    MPProcessID processID;
    MPCoherenceID groupID;
    ItemCount nTasks;
    UInt32 vsid[16];
};
typedef struct MPAddressSpaceInfo MPAddressSpaceInfo;

#ifdef __cplusplus
}
#endif
