#pragma once
#include <os/availability.h>
#include <OpenAL/al.h>

#ifdef __cplusplus
extern "C" {
#endif

ALvoid alutInit(ALint *argc, ALbyte **argv) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
ALvoid alutExit(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
ALvoid alutLoadWAVFile(ALbyte *file, ALenum *format, ALvoid **data, ALsizei *size, ALsizei *freq) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
ALvoid alutLoadWAVMemory(ALbyte *memory, ALenum *format, ALvoid **data, ALsizei *size, ALsizei *freq) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
ALvoid alutUnloadWAV(ALenum format, ALvoid *data, ALsizei size, ALsizei freq) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));

#ifdef __cplusplus
}
#endif
