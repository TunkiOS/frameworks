#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <AvailabilityMacros.h>
#include <CoreVideo/CVBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The ticks that the host's clock has counted.
__attribute__((visibility("default"))) extern uint64_t CVGetCurrentHostTime(void) API_AVAILABLE(macos(10.4));
/// How many ticks a second has.
__attribute__((visibility("default"))) extern double CVGetHostClockFrequency(void) API_AVAILABLE(macos(10.4));
/// The fewest ticks between two different readings.
__attribute__((visibility("default"))) extern uint32_t CVGetHostClockMinimumTimeDelta(void) API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
