#pragma once
#include <os/availability.h>
#include <AudioToolbox/AUComponent.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Has an output unit begin to play or record.
extern OSStatus AudioOutputUnitStart(AudioUnit _Nonnull ci) API_AVAILABLE(macos(10.0), ios(2.0), watchos(2.0), tvos(9.0));
/// Has an output unit stop.
extern OSStatus AudioOutputUnitStop(AudioUnit _Nonnull ci) API_AVAILABLE(macos(10.0), ios(2.0), watchos(2.0), tvos(9.0));

enum {
    kAudioOutputUnitRange = 512,
    kAudioOutputUnitStartSelect = 513,
    kAudioOutputUnitStopSelect = 514
};
typedef OSStatus (*AudioOutputUnitStartProc)(void * _Nonnull);
typedef OSStatus (*AudioOutputUnitStopProc)(void * _Nonnull);

#ifdef __cplusplus
}
#endif
