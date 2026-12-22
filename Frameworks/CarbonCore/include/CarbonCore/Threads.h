#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <os/availability.h>

typedef UInt16 ThreadState;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.3)) {
    kReadyThreadState = 0,
    kStoppedThreadState = 1,
    kRunningThreadState = 2
};
typedef void *ThreadTaskRef;
typedef UInt32 ThreadStyle;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.3)) {
    kCooperativeThread = 1L << 0,
    kPreemptiveThread = 1L << 1
};
typedef unsigned long ThreadID;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.3)) {
    kNoThreadID = 0,
    kCurrentThreadID = 1,
    kApplicationThreadID = 2
};
typedef UInt32 ThreadOptions;

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.3)) {
    kNewSuspend = (1 << 0),
    kUsePremadeThread = (1 << 1),
    kCreateIfNeeded = (1 << 2),
    kFPUNotNeeded = (1 << 3),
    kExactMatchThread = (1 << 4)
};

#pragma pack(push, 2)
struct SchedulerInfoRec {
    UInt32 InfoRecSize;
    ThreadID CurrentThreadID;
    ThreadID SuggestedThreadID;
    ThreadID InterruptedCoopThreadID;
};
#pragma pack(pop)
typedef struct SchedulerInfoRec SchedulerInfoRec;
typedef SchedulerInfoRec *SchedulerInfoRecPtr;
typedef void *voidPtr;
typedef voidPtr (*ThreadEntryProcPtr)(void *);
typedef ThreadID (*ThreadSchedulerProcPtr)(SchedulerInfoRecPtr);
typedef void (*ThreadSwitchProcPtr)(ThreadID, void *);
typedef void (*ThreadTerminationProcPtr)(ThreadID, void *);
typedef void (*DebuggerNewThreadProcPtr)(ThreadID);
typedef void (*DebuggerDisposeThreadProcPtr)(ThreadID);
typedef ThreadID (*DebuggerThreadSchedulerProcPtr)(SchedulerInfoRecPtr);
typedef ThreadEntryProcPtr ThreadEntryUPP;
typedef ThreadSchedulerProcPtr ThreadSchedulerUPP;
typedef ThreadSwitchProcPtr ThreadSwitchUPP;
typedef ThreadTerminationProcPtr ThreadTerminationUPP;
typedef DebuggerNewThreadProcPtr DebuggerNewThreadUPP;
typedef DebuggerDisposeThreadProcPtr DebuggerDisposeThreadUPP;
typedef DebuggerThreadSchedulerProcPtr DebuggerThreadSchedulerUPP;
extern ThreadEntryUPP NewThreadEntryUPP(ThreadEntryProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern ThreadSchedulerUPP NewThreadSchedulerUPP(ThreadSchedulerProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern ThreadSwitchUPP NewThreadSwitchUPP(ThreadSwitchProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern ThreadTerminationUPP NewThreadTerminationUPP(ThreadTerminationProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern DebuggerNewThreadUPP NewDebuggerNewThreadUPP(DebuggerNewThreadProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern DebuggerDisposeThreadUPP NewDebuggerDisposeThreadUPP(DebuggerDisposeThreadProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern DebuggerThreadSchedulerUPP NewDebuggerThreadSchedulerUPP(DebuggerThreadSchedulerProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void DisposeThreadEntryUPP(ThreadEntryUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void DisposeThreadSchedulerUPP(ThreadSchedulerUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void DisposeThreadSwitchUPP(ThreadSwitchUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void DisposeThreadTerminationUPP(ThreadTerminationUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void DisposeDebuggerNewThreadUPP(DebuggerNewThreadUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void DisposeDebuggerDisposeThreadUPP(DebuggerDisposeThreadUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void DisposeDebuggerThreadSchedulerUPP(DebuggerThreadSchedulerUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern voidPtr InvokeThreadEntryUPP(void *threadParam, ThreadEntryUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern ThreadID InvokeThreadSchedulerUPP(SchedulerInfoRecPtr schedulerInfo, ThreadSchedulerUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void InvokeThreadSwitchUPP(ThreadID threadBeingSwitched, void *switchProcParam, ThreadSwitchUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void InvokeThreadTerminationUPP(ThreadID threadTerminated, void *terminationProcParam, ThreadTerminationUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void InvokeDebuggerNewThreadUPP(ThreadID threadCreated, DebuggerNewThreadUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern void InvokeDebuggerDisposeThreadUPP(ThreadID threadDeleted, DebuggerDisposeThreadUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern ThreadID InvokeDebuggerThreadSchedulerUPP(SchedulerInfoRecPtr schedulerInfo, DebuggerThreadSchedulerUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
typedef ThreadEntryUPP ThreadEntryTPP;
typedef ThreadSchedulerUPP ThreadSchedulerTPP;
typedef ThreadSwitchUPP ThreadSwitchTPP;
typedef ThreadTerminationUPP ThreadTerminationTPP;
typedef DebuggerNewThreadUPP DebuggerNewThreadTPP;
typedef DebuggerDisposeThreadUPP DebuggerDisposeThreadTPP;
typedef DebuggerThreadSchedulerUPP DebuggerThreadSchedulerTPP;
extern OSErr NewThread(ThreadStyle threadStyle, ThreadEntryTPP threadEntry, void *threadParam, Size stackSize, ThreadOptions options, void **threadResult, ThreadID *threadMade) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr SetThreadScheduler(ThreadSchedulerTPP threadScheduler) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr SetThreadSwitcher(ThreadID thread, ThreadSwitchTPP threadSwitcher, void *switchProcParam, Boolean inOrOut) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr SetThreadTerminator(ThreadID thread, ThreadTerminationTPP threadTerminator, void *terminationProcParam) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr SetDebuggerNotificationProcs(DebuggerNewThreadTPP notifyNewThread, DebuggerDisposeThreadTPP notifyDisposeThread, DebuggerThreadSchedulerTPP notifyThreadScheduler) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr CreateThreadPool(ThreadStyle threadStyle, SInt16 numToCreate, Size stackSize) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr GetDefaultThreadStackSize(ThreadStyle threadStyle, Size *stackSize) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr ThreadCurrentStackSpace(ThreadID thread, ByteCount *freeStack) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr DisposeThread(ThreadID threadToDump, void *threadResult, Boolean recycleThread) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr YieldToThread(ThreadID suggestedThread) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr YieldToAnyThread(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr GetCurrentThread(ThreadID *currentThreadID) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr GetThreadState(ThreadID threadToGet, ThreadState *threadState) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr SetThreadState(ThreadID threadToSet, ThreadState newState, ThreadID suggestedThread) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr SetThreadStateEndCritical(ThreadID threadToSet, ThreadState newState, ThreadID suggestedThread) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr ThreadBeginCritical(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr ThreadEndCritical(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr GetThreadCurrentTaskRef(ThreadTaskRef *threadTRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr GetThreadStateGivenTaskRef(ThreadTaskRef threadTRef, ThreadID threadToGet, ThreadState *threadState) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern OSErr SetThreadReadyGivenTaskRef(ThreadTaskRef threadTRef, ThreadID threadToSet) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));

#ifdef __cplusplus
}
#endif
