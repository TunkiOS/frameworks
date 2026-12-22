#pragma once
#include <os/availability.h>
#include <CarbonCore/MachineExceptions.h>
#include <Availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    durationMicrosecond = -1L,
    durationMillisecond = 1,
    durationSecond = 1000,
    durationMinute = 60000,
    durationHour = 3600000,
    durationDay = 86400000,
    durationNoWait = 0,
    durationForever = 2147483647
};
typedef UnsignedWide Nanoseconds;
extern AbsoluteTime UpTime(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Nanoseconds AbsoluteToNanoseconds(AbsoluteTime absoluteTime) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Duration AbsoluteToDuration(AbsoluteTime absoluteTime) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern AbsoluteTime NanosecondsToAbsolute(Nanoseconds nanoseconds) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern AbsoluteTime DurationToAbsolute(Duration duration) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern AbsoluteTime AddAbsoluteToAbsolute(AbsoluteTime absoluteTime1, AbsoluteTime absoluteTime2) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern AbsoluteTime SubAbsoluteFromAbsolute(AbsoluteTime leftAbsoluteTime, AbsoluteTime rightAbsoluteTime) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern AbsoluteTime AddNanosecondsToAbsolute(Nanoseconds nanoseconds, AbsoluteTime absoluteTime) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern AbsoluteTime AddDurationToAbsolute(Duration duration, AbsoluteTime absoluteTime) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern AbsoluteTime SubNanosecondsFromAbsolute(Nanoseconds nanoseconds, AbsoluteTime absoluteTime) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern AbsoluteTime SubDurationFromAbsolute(Duration duration, AbsoluteTime absoluteTime) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Nanoseconds AbsoluteDeltaToNanoseconds(AbsoluteTime leftAbsoluteTime, AbsoluteTime rightAbsoluteTime) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Duration AbsoluteDeltaToDuration(AbsoluteTime leftAbsoluteTime, AbsoluteTime rightAbsoluteTime) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Nanoseconds DurationToNanoseconds(Duration theDuration) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Duration NanosecondsToDuration(Nanoseconds theNanoseconds) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#ifdef __cplusplus
}
#endif
