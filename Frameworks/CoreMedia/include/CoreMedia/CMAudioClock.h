#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMSync.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Makes a clock that keeps time with the sound a device plays.
extern OSStatus CMAudioClockCreate(CFAllocatorRef _Nullable allocator, __attribute__((cf_returns_retained)) CMClockRef _Nullable * _Nonnull clockOut) API_AVAILABLE(ios(6.0), tvos(9.0), watchos(6.0), macCatalyst(13.0), visionos(1.0)) API_UNAVAILABLE(macos);

#ifdef __cplusplus
}
#endif
