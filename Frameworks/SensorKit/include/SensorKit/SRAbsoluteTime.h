#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SensorKit/SRDefines.h>

typedef CFTimeInterval SRAbsoluteTime API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern SRAbsoluteTime SRAbsoluteTimeGetCurrent(void) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern SRAbsoluteTime SRAbsoluteTimeFromContinuousTime(uint64_t cont) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern CFAbsoluteTime SRAbsoluteTimeToCFAbsoluteTime(SRAbsoluteTime sr) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);
__attribute__((visibility("default"))) extern SRAbsoluteTime SRAbsoluteTimeFromCFAbsoluteTime(CFAbsoluteTime cf) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);

#ifdef __cplusplus
}
#endif
