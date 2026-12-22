#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kSleepRequest = 1,
    kSleepDemand = 2,
    kSleepWakeUp = 3,
    kSleepRevoke = 4,
    kSleepUnlock = 4,
    kSleepDeny = 5,
    kSleepNow = 6,
    kDozeDemand = 7,
    kDozeWakeUp = 8,
    kDozeRequest = 9,
    kEnterStandby = 10,
    kEnterRun = 11,
    kSuspendRequest = 12,
    kSuspendDemand = 13,
    kSuspendRevoke = 14,
    kSuspendWakeUp = 15,
    kGetPowerLevel = 16,
    kSetPowerLevel = 17,
    kDeviceInitiatedWake = 18,
    kWakeToDoze = 19,
    kDozeToFullWakeUp = 20,
    kGetPowerInfo = 21,
    kGetWakeOnNetInfo = 22,
    kSuspendWakeToDoze = 23,
    kEnterIdle = 24,
    kStillIdle = 25,
    kExitIdle = 26
};

enum {
    noCalls = 1,
    noRequest = 2,
    slpQType = 16,
    sleepQType = 16
};

enum {
    OverallAct = 0,
    UsrActivity = 1,
    NetActivity = 2,
    HDActivity = 3,
    IdleActivity = 4
};

#pragma pack(push, 2)
struct SleepQRec;
#pragma pack(pop)
typedef struct SleepQRec SleepQRec;
typedef SleepQRec *SleepQRecPtr;
typedef long (*SleepQProcPtr)(long, SleepQRecPtr);
typedef SleepQProcPtr SleepQUPP;
extern SleepQUPP NewSleepQUPP(SleepQProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern void DisposeSleepQUPP(SleepQUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios, tvos, watchos);
extern long InvokeSleepQUPP(long message, SleepQRecPtr qRecPtr, SleepQUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios, tvos, watchos);

#pragma pack(push, 2)
struct SleepQRec {
    SleepQRecPtr sleepQLink;
    short sleepQType;
    SleepQUPP sleepQProc;
    short sleepQFlags;
};
#pragma pack(pop)
extern long GetCPUSpeed(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern void SleepQInstall(SleepQRecPtr qRecPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern void SleepQRemove(SleepQRecPtr qRecPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern short MaximumProcessorSpeed(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern short MinimumProcessorSpeed(void) API_DEPRECATED("No longer supported.", macos(10.1, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern short CurrentProcessorSpeed(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern short BatteryCount(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr UpdateSystemActivity(UInt8 activity) API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
