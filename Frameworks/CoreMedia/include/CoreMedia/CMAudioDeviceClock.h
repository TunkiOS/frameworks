#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <CoreMedia/CMBase.h>
// Core Audio has no devices elsewhere.
#if !TARGET_OS_IPHONE
#include <CoreMedia/CMSync.h>
#include <CoreAudio/CoreAudio.h>

#ifdef __cplusplus
extern "C" {
#endif

extern OSStatus CMAudioDeviceClockCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nullable deviceUID, __attribute__((cf_returns_retained)) CMClockRef _Nullable * _Nonnull clockOut) API_AVAILABLE(macos(10.8), macCatalyst(12.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern OSStatus CMAudioDeviceClockCreateFromAudioDeviceID(CFAllocatorRef _Nullable allocator, AudioDeviceID deviceID, __attribute__((cf_returns_retained)) CMClockRef _Nullable * _Nonnull clockOut) API_AVAILABLE(macos(10.8), macCatalyst(12.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern OSStatus CMAudioDeviceClockSetAudioDeviceUID(CMClockRef _Nonnull clock, CFStringRef _Nullable deviceUID) API_AVAILABLE(macos(10.8), macCatalyst(12.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern OSStatus CMAudioDeviceClockSetAudioDeviceID(CMClockRef _Nonnull clock, AudioDeviceID deviceID) API_AVAILABLE(macos(10.8), macCatalyst(12.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern OSStatus CMAudioDeviceClockGetAudioDevice(CMClockRef _Nonnull clock, __attribute__((cf_returns_not_retained)) CFStringRef _Nullable * _Nullable deviceUIDOut, AudioDeviceID * _Nullable deviceIDOut, Boolean * _Nullable trackingDefaultDeviceOut) API_AVAILABLE(macos(10.8), macCatalyst(12.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

#ifdef __cplusplus
}
#endif
#endif
