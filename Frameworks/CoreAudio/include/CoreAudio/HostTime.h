#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What the host's clock shows, in its ticks.
extern UInt64 AudioGetCurrentHostTime(void) API_AVAILABLE(macos(10.0));
/// How many ticks the host's clock has a second.
extern Float64 AudioGetHostClockFrequency(void) API_AVAILABLE(macos(10.0));
/// The least number of ticks between two readings that differ.
extern UInt32 AudioGetHostClockMinimumTimeDelta(void) API_AVAILABLE(macos(10.0));
/// Turns ticks of the host's clock into nanoseconds.
extern UInt64 AudioConvertHostTimeToNanos(UInt64 inHostTime) API_AVAILABLE(macos(10.0));
/// Turns nanoseconds into ticks of the host's clock.
extern UInt64 AudioConvertNanosToHostTime(UInt64 inNanos) API_AVAILABLE(macos(10.0));

#ifdef __cplusplus
}
#endif
