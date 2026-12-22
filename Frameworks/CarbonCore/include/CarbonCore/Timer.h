#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern void Microseconds(UnsignedWide *microTickCount) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kTMTaskActive = (1L << 15)
};

#pragma pack(push, 2)
struct TMTask;
#pragma pack(pop)
typedef struct TMTask TMTask;
typedef TMTask *TMTaskPtr;
typedef void (*TimerProcPtr)(TMTaskPtr);
typedef TimerProcPtr TimerUPP;

#pragma pack(push, 2)
struct TMTask {
    QElemPtr qLink;
    short qType;
    TimerUPP tmAddr;
    long tmCount;
    long tmWakeUp;
    long tmReserved;
};
#pragma pack(pop)
extern void InsTime(QElemPtr tmTaskPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern void InsXTime(QElemPtr tmTaskPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern void PrimeTime(QElemPtr tmTaskPtr, long count) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern void RmvTime(QElemPtr tmTaskPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern OSErr InstallTimeTask(QElemPtr tmTaskPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern OSErr InstallXTimeTask(QElemPtr tmTaskPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern OSErr PrimeTimeTask(QElemPtr tmTaskPtr, long count) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern OSErr RemoveTimeTask(QElemPtr tmTaskPtr) API_DEPRECATED("No longer supported.", macos(10.0, 10.4));
extern TimerUPP NewTimerUPP(TimerProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeTimerUPP(TimerUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeTimerUPP(TMTaskPtr tmTaskPtr, TimerUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#ifdef __cplusplus
}
#endif
