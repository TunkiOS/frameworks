#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

extern UInt64 AudioGetCurrentHostTime(void) API_AVAILABLE(macos(10.0));
extern Float64 AudioGetHostClockFrequency(void) API_AVAILABLE(macos(10.0));
extern UInt32 AudioGetHostClockMinimumTimeDelta(void) API_AVAILABLE(macos(10.0));
extern UInt64 AudioConvertHostTimeToNanos(UInt64 inHostTime) API_AVAILABLE(macos(10.0));
extern UInt64 AudioConvertNanosToHostTime(UInt64 inNanos) API_AVAILABLE(macos(10.0));

#ifdef __cplusplus
}
#endif
