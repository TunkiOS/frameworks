#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <os/availability.h>

#define MPLibraryName "MPLibrary"
#define MPLibraryCName MPLibraryName
#define MPLibraryPName "\p" MPLibraryName
#define MP_API_Version "2.3"

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    MPLibrary_MajorVersion = 2,
    MPLibrary_MinorVersion = 3,
    MPLibrary_Release = 1,
    MPLibrary_DevelopmentRevision = 1
};
struct OpaqueMPProcessID;
typedef struct OpaqueMPProcessID *MPProcessID;
struct OpaqueMPTaskID;
typedef struct OpaqueMPTaskID *MPTaskID;
struct OpaqueMPQueueID;
typedef struct OpaqueMPQueueID *MPQueueID;
struct OpaqueMPSemaphoreID;
typedef struct OpaqueMPSemaphoreID *MPSemaphoreID;
struct OpaqueMPCriticalRegionID;
typedef struct OpaqueMPCriticalRegionID *MPCriticalRegionID;
struct OpaqueMPTimerID;
typedef struct OpaqueMPTimerID *MPTimerID;
struct OpaqueMPEventID;
typedef struct OpaqueMPEventID *MPEventID;
struct OpaqueMPAddressSpaceID;
typedef struct OpaqueMPAddressSpaceID *MPAddressSpaceID;
struct OpaqueMPNotificationID;
typedef struct OpaqueMPNotificationID *MPNotificationID;
struct OpaqueMPCoherenceID;
typedef struct OpaqueMPCoherenceID *MPCoherenceID;
struct OpaqueMPCpuID;
typedef struct OpaqueMPCpuID *MPCpuID;
struct OpaqueMPAreaID;
typedef struct OpaqueMPAreaID *MPAreaID;
struct OpaqueMPConsoleID;
typedef struct OpaqueMPConsoleID *MPConsoleID;
struct OpaqueMPOpaqueID;
typedef struct OpaqueMPOpaqueID *MPOpaqueID;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kOpaqueAnyID = 0,
    kOpaqueProcessID = 1,
    kOpaqueTaskID = 2,
    kOpaqueTimerID = 3,
    kOpaqueQueueID = 4,
    kOpaqueSemaphoreID = 5,
    kOpaqueCriticalRegionID = 6,
    kOpaqueCpuID = 7,
    kOpaqueAddressSpaceID = 8,
    kOpaqueEventID = 9,
    kOpaqueCoherenceID = 10,
    kOpaqueAreaID = 11,
    kOpaqueNotificationID = 12,
    kOpaqueConsoleID = 13
};
typedef UInt32 MPOpaqueIDClass;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPNoID = 0
};
typedef OptionBits MPTaskOptions;
typedef ItemCount TaskStorageIndex;
typedef LogicalAddress TaskStorageValue;
typedef ItemCount MPSemaphoreCount;
typedef UInt32 MPTaskWeight;
typedef UInt32 MPEventFlags;
typedef UInt32 MPExceptionKind;
typedef UInt32 MPTaskStateKind;
typedef UInt32 MPPageSizeClass;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kDurationImmediate = 0,
    kDurationForever = 2147483647,
    kDurationMillisecond = 1,
    kDurationMicrosecond = -1
};
extern ItemCount MPProcessors(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern ItemCount MPProcessorsScheduled(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPCreateTaskSuspendedMask = 1L << 0,
    kMPCreateTaskTakesAllExceptionsMask = 1L << 1,
    kMPCreateTaskNotDebuggableMask = 1L << 2,
    kMPCreateTaskValidOptionsMask = kMPCreateTaskSuspendedMask | kMPCreateTaskTakesAllExceptionsMask | kMPCreateTaskNotDebuggableMask
};
typedef OSStatus (*TaskProc)(void *);
extern OSStatus MPCreateTask(TaskProc entryPoint, void *parameter, ByteCount stackSize, MPQueueID notifyQueue, void *terminationParameter1, void *terminationParameter2, MPTaskOptions options, MPTaskID *task) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPTerminateTask(MPTaskID task, OSStatus terminationStatus) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPSetTaskWeight(MPTaskID task, MPTaskWeight weight) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern Boolean MPTaskIsPreemptive(MPTaskID taskID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern void MPExit(OSStatus status) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern void MPYield(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern MPTaskID MPCurrentTaskID(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPSetTaskType(MPTaskID task, OSType taskType) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPAllocateTaskStorageIndex(TaskStorageIndex *taskIndex) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPDeallocateTaskStorageIndex(TaskStorageIndex taskIndex) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPSetTaskStorageValue(TaskStorageIndex taskIndex, TaskStorageValue value) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern TaskStorageValue MPGetTaskStorageValue(TaskStorageIndex taskIndex) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPCreateQueue(MPQueueID *queue) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPDeleteQueue(MPQueueID queue) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPNotifyQueue(MPQueueID queue, void *param1, void *param2, void *param3) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPWaitOnQueue(MPQueueID queue, void **param1, void **param2, void **param3, Duration timeout) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPSetQueueReserve(MPQueueID queue, ItemCount count) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPCreateSemaphore(MPSemaphoreCount maximumValue, MPSemaphoreCount initialValue, MPSemaphoreID *semaphore) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPDeleteSemaphore(MPSemaphoreID semaphore) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPSignalSemaphore(MPSemaphoreID semaphore) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPWaitOnSemaphore(MPSemaphoreID semaphore, Duration timeout) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPCreateCriticalRegion(MPCriticalRegionID *criticalRegion) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPDeleteCriticalRegion(MPCriticalRegionID criticalRegion) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPEnterCriticalRegion(MPCriticalRegionID criticalRegion, Duration timeout) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPExitCriticalRegion(MPCriticalRegionID criticalRegion) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPCreateEvent(MPEventID *event) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPDeleteEvent(MPEventID event) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPSetEvent(MPEventID event, MPEventFlags flags) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPWaitForEvent(MPEventID event, MPEventFlags *flags, Duration timeout) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPCreateNotification(MPNotificationID *notificationID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPDeleteNotification(MPNotificationID notificationID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPModifyNotification(MPNotificationID notificationID, MPOpaqueID anID, void *notifyParam1, void *notifyParam2, void *notifyParam3) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPModifyNotificationParameters(MPNotificationID notificationID, MPOpaqueIDClass kind, void *notifyParam1, void *notifyParam2, void *notifyParam3) API_DEPRECATED("No longer supported.", macos(10.1, 10.7));
extern OSStatus MPCauseNotification(MPNotificationID notificationID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPPreserveTimerIDMask = 1L << 0,
    kMPTimeIsDeltaMask = 1L << 1,
    kMPTimeIsDurationMask = 1L << 2
};
extern OSStatus MPDelayUntil(AbsoluteTime *expirationTime) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPCreateTimer(MPTimerID *timerID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPDeleteTimer(MPTimerID timerID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPSetTimerNotify(MPTimerID timerID, MPOpaqueID anID, void *notifyParam1, void *notifyParam2, void *notifyParam3) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPArmTimer(MPTimerID timerID, AbsoluteTime *expirationTime, OptionBits options) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPCancelTimer(MPTimerID timerID, AbsoluteTime *timeRemaining) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPMaxAllocSize = 1024L * 1024 * 1024
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPAllocateDefaultAligned = 0,
    kMPAllocate8ByteAligned = 3,
    kMPAllocate16ByteAligned = 4,
    kMPAllocate32ByteAligned = 5,
    kMPAllocate1024ByteAligned = 10,
    kMPAllocate4096ByteAligned = 12,
    kMPAllocateMaxAlignment = 16,
    kMPAllocateAltiVecAligned = kMPAllocate16ByteAligned,
    kMPAllocateVMXAligned = kMPAllocateAltiVecAligned,
    kMPAllocateVMPageAligned = 254,
    kMPAllocateInterlockAligned = 255
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPAllocateClearMask = 1,
    kMPAllocateGloballyMask = 2,
    kMPAllocateResidentMask = 4,
    kMPAllocateNoGrowthMask = 16,
    kMPAllocateNoCreateMask = 32
};
extern LogicalAddress MPAllocateAligned(ByteCount size, UInt8 alignment, OptionBits options) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern LogicalAddress MPAllocate(ByteCount size) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern void MPFree(LogicalAddress object) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern ByteCount MPGetAllocatedBlockSize(LogicalAddress object) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern void MPBlockCopy(LogicalAddress source, LogicalAddress destination, ByteCount size) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern void MPBlockClear(LogicalAddress address, ByteCount size) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPTaskStateRegisters = 0,
    kMPTaskStateFPU = 1,
    kMPTaskStateVectors = 2,
    kMPTaskStateMachine = 3,
    kMPTaskState32BitMemoryException = 4,
    kMPTaskStateTaskInfo = 5
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPTaskPropagate = 0,
    kMPTaskResumeStep = 1,
    kMPTaskResumeBranch = 2,
    kMPTaskResumeMask = 0,
    kMPTaskPropagateMask = 1 << kMPTaskPropagate,
    kMPTaskResumeStepMask = 1 << kMPTaskResumeStep,
    kMPTaskResumeBranchMask = 1 << kMPTaskResumeBranch
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPTaskBlocked = 0,
    kMPTaskReady = 1,
    kMPTaskRunning = 2
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPTaskInfoVersion = 3
};

struct MPTaskInfoVersion2 {
    PBVersion version;
    OSType name;
    OSType queueName;
    UInt16 runState;
    UInt16 lastCPU;
    UInt32 weight;
    MPProcessID processID;
    AbsoluteTime cpuTime;
    AbsoluteTime schedTime;
    AbsoluteTime creationTime;
    ItemCount codePageFaults;
    ItemCount dataPageFaults;
    ItemCount preemptions;
    MPCpuID cpuID;
};
typedef struct MPTaskInfoVersion2 MPTaskInfoVersion2;

struct MPTaskInfo {
    PBVersion version;
    OSType name;
    OSType queueName;
    UInt16 runState;
    UInt16 lastCPU;
    UInt32 weight;
    MPProcessID processID;
    AbsoluteTime cpuTime;
    AbsoluteTime schedTime;
    AbsoluteTime creationTime;
    ItemCount codePageFaults;
    ItemCount dataPageFaults;
    ItemCount preemptions;
    MPCpuID cpuID;
    MPOpaqueID blockedObject;
    MPAddressSpaceID spaceID;
    LogicalAddress stackBase;
    LogicalAddress stackLimit;
    LogicalAddress stackCurr;
};
typedef struct MPTaskInfo MPTaskInfo;
extern OSStatus MPSetExceptionHandler(MPTaskID task, MPQueueID exceptionQ) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPDisposeTaskException(MPTaskID task, OptionBits action) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPExtractTaskState(MPTaskID task, MPTaskStateKind kind, void *info) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPSetTaskState(MPTaskID task, MPTaskStateKind kind, void *info) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPThrowException(MPTaskID task, MPExceptionKind kind) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
typedef UInt32 MPDebuggerLevel;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPLowLevelDebugger = 0,
    kMPMidLevelDebugger = 268435456,
    kMPHighLevelDebugger = 536870912
};
extern OSStatus MPRegisterDebugger(MPQueueID queue, MPDebuggerLevel level) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MPUnregisterDebugger(MPQueueID queue) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
typedef void *(*MPRemoteProcedure)(void *);
typedef UInt8 MPRemoteContext;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) {
    kMPAnyRemoteContext = 0,
    kMPOwningProcessRemoteContext = 1,
    kMPInterruptRemoteContext = 2,
    kMPAsyncInterruptRemoteContext = 3
};
extern void *MPRemoteCall(MPRemoteProcedure remoteProc, void *parameter, MPRemoteContext context) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern void *MPRemoteCallCFM(MPRemoteProcedure remoteProc, void *parameter, MPRemoteContext context) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern Boolean _MPIsFullyInitialized(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
typedef Boolean (*MPIsFullyInitializedProc)(void);

#define kMPUnresolvedCFragSymbolAddress 0

extern void _MPLibraryVersion(const char **versionCString, UInt32 *major, UInt32 *minor, UInt32 *release, UInt32 *revision) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
extern Boolean _MPLibraryIsCompatible(const char *versionCString, UInt32 major, UInt32 minor, UInt32 release, UInt32 revision) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
