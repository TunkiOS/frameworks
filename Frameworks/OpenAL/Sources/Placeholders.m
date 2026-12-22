// Placeholder bodies for what OpenAL declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenAL/OpenAL.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenAL: %s is not implemented\n", name);
    abort();
}

void alBuffer3f(ALuint bid, ALenum param, ALfloat value1, ALfloat value2, ALfloat value3) { Stop(__func__); }
void alBuffer3i(ALuint bid, ALenum param, ALint value1, ALint value2, ALint value3) { Stop(__func__); }
void alBufferData(ALuint bid, ALenum format, const ALvoid *data, ALsizei size, ALsizei freq) { Stop(__func__); }
void alBufferf(ALuint bid, ALenum param, ALfloat value) { Stop(__func__); }
void alBufferfv(ALuint bid, ALenum param, const ALfloat *values) { Stop(__func__); }
void alBufferi(ALuint bid, ALenum param, ALint value) { Stop(__func__); }
void alBufferiv(ALuint bid, ALenum param, const ALint *values) { Stop(__func__); }
void alDeleteBuffers(ALsizei n, const ALuint *buffers) { Stop(__func__); }
void alDeleteSources(ALsizei n, const ALuint *sources) { Stop(__func__); }
void alDisable(ALenum capability) { Stop(__func__); }
void alDistanceModel(ALenum distanceModel) { Stop(__func__); }
void alDopplerFactor(ALfloat value) { Stop(__func__); }
void alDopplerVelocity(ALfloat value) { Stop(__func__); }
void alEnable(ALenum capability) { Stop(__func__); }
void alGenBuffers(ALsizei n, ALuint *buffers) { Stop(__func__); }
void alGenSources(ALsizei n, ALuint *sources) { Stop(__func__); }
ALboolean alGetBoolean(ALenum param) { Stop(__func__); }
void alGetBooleanv(ALenum param, ALboolean *data) { Stop(__func__); }
void alGetBuffer3f(ALuint bid, ALenum param, ALfloat *value1, ALfloat *value2, ALfloat *value3) { Stop(__func__); }
void alGetBuffer3i(ALuint bid, ALenum param, ALint *value1, ALint *value2, ALint *value3) { Stop(__func__); }
void alGetBufferf(ALuint bid, ALenum param, ALfloat *value) { Stop(__func__); }
void alGetBufferfv(ALuint bid, ALenum param, ALfloat *values) { Stop(__func__); }
void alGetBufferi(ALuint bid, ALenum param, ALint *value) { Stop(__func__); }
void alGetBufferiv(ALuint bid, ALenum param, ALint *values) { Stop(__func__); }
ALdouble alGetDouble(ALenum param) { Stop(__func__); }
void alGetDoublev(ALenum param, ALdouble *data) { Stop(__func__); }
ALenum alGetEnumValue(const ALchar *ename) { Stop(__func__); }
ALenum alGetError(void) { Stop(__func__); }
ALfloat alGetFloat(ALenum param) { Stop(__func__); }
void alGetFloatv(ALenum param, ALfloat *data) { Stop(__func__); }
ALint alGetInteger(ALenum param) { Stop(__func__); }
void alGetIntegerv(ALenum param, ALint *data) { Stop(__func__); }
void alGetListener3f(ALenum param, ALfloat *value1, ALfloat *value2, ALfloat *value3) { Stop(__func__); }
void alGetListener3i(ALenum param, ALint *value1, ALint *value2, ALint *value3) { Stop(__func__); }
void alGetListenerf(ALenum param, ALfloat *value) { Stop(__func__); }
void alGetListenerfv(ALenum param, ALfloat *values) { Stop(__func__); }
void alGetListeneri(ALenum param, ALint *value) { Stop(__func__); }
void alGetListeneriv(ALenum param, ALint *values) { Stop(__func__); }
void *alGetProcAddress(const ALchar *fname) { Stop(__func__); }
void alGetSource3f(ALuint sid, ALenum param, ALfloat *value1, ALfloat *value2, ALfloat *value3) { Stop(__func__); }
void alGetSource3i(ALuint sid, ALenum param, ALint *value1, ALint *value2, ALint *value3) { Stop(__func__); }
void alGetSourcef(ALuint sid, ALenum param, ALfloat *value) { Stop(__func__); }
void alGetSourcefv(ALuint sid, ALenum param, ALfloat *values) { Stop(__func__); }
void alGetSourcei(ALuint sid, ALenum param, ALint *value) { Stop(__func__); }
void alGetSourceiv(ALuint sid, ALenum param, ALint *values) { Stop(__func__); }
const ALchar *alGetString(ALenum param) { Stop(__func__); }
ALboolean alIsBuffer(ALuint bid) { Stop(__func__); }
ALboolean alIsEnabled(ALenum capability) { Stop(__func__); }
ALboolean alIsExtensionPresent(const ALchar *extname) { Stop(__func__); }
ALboolean alIsSource(ALuint sid) { Stop(__func__); }
void alListener3f(ALenum param, ALfloat value1, ALfloat value2, ALfloat value3) { Stop(__func__); }
void alListener3i(ALenum param, ALint value1, ALint value2, ALint value3) { Stop(__func__); }
void alListenerf(ALenum param, ALfloat value) { Stop(__func__); }
void alListenerfv(ALenum param, const ALfloat *values) { Stop(__func__); }
void alListeneri(ALenum param, ALint value) { Stop(__func__); }
void alListeneriv(ALenum param, const ALint *values) { Stop(__func__); }
void alSource3f(ALuint sid, ALenum param, ALfloat value1, ALfloat value2, ALfloat value3) { Stop(__func__); }
void alSource3i(ALuint sid, ALenum param, ALint value1, ALint value2, ALint value3) { Stop(__func__); }
void alSourcePause(ALuint sid) { Stop(__func__); }
void alSourcePausev(ALsizei ns, const ALuint *sids) { Stop(__func__); }
void alSourcePlay(ALuint sid) { Stop(__func__); }
void alSourcePlayv(ALsizei ns, const ALuint *sids) { Stop(__func__); }
void alSourceQueueBuffers(ALuint sid, ALsizei numEntries, const ALuint *bids) { Stop(__func__); }
void alSourceRewind(ALuint sid) { Stop(__func__); }
void alSourceRewindv(ALsizei ns, const ALuint *sids) { Stop(__func__); }
void alSourceStop(ALuint sid) { Stop(__func__); }
void alSourceStopv(ALsizei ns, const ALuint *sids) { Stop(__func__); }
void alSourceUnqueueBuffers(ALuint sid, ALsizei numEntries, ALuint *bids) { Stop(__func__); }
void alSourcef(ALuint sid, ALenum param, ALfloat value) { Stop(__func__); }
void alSourcefv(ALuint sid, ALenum param, const ALfloat *values) { Stop(__func__); }
void alSourcei(ALuint sid, ALenum param, ALint value) { Stop(__func__); }
void alSourceiv(ALuint sid, ALenum param, const ALint *values) { Stop(__func__); }
void alSpeedOfSound(ALfloat value) { Stop(__func__); }
ALCboolean alcCaptureCloseDevice(ALCdevice *device) { Stop(__func__); }
ALCdevice *alcCaptureOpenDevice(const ALCchar *devicename, ALCuint frequency, ALCenum format, ALCsizei buffersize) { Stop(__func__); }
void alcCaptureSamples(ALCdevice *device, ALCvoid *buffer, ALCsizei samples) { Stop(__func__); }
void alcCaptureStart(ALCdevice *device) { Stop(__func__); }
void alcCaptureStop(ALCdevice *device) { Stop(__func__); }
ALCboolean alcCloseDevice(ALCdevice *device) { Stop(__func__); }
ALCcontext *alcCreateContext(ALCdevice *device, const ALCint *attrlist) { Stop(__func__); }
void alcDestroyContext(ALCcontext *context) { Stop(__func__); }
ALCdevice *alcGetContextsDevice(ALCcontext *context) { Stop(__func__); }
ALCcontext *alcGetCurrentContext(void) { Stop(__func__); }
ALCenum alcGetEnumValue(ALCdevice *device, const ALCchar *enumname) { Stop(__func__); }
ALCenum alcGetError(ALCdevice *device) { Stop(__func__); }
void alcGetIntegerv(ALCdevice *device, ALCenum param, ALCsizei size, ALCint *data) { Stop(__func__); }
void *alcGetProcAddress(ALCdevice *device, const ALCchar *funcname) { Stop(__func__); }
const ALCchar *alcGetString(ALCdevice *device, ALCenum param) { Stop(__func__); }
ALCboolean alcIsExtensionPresent(ALCdevice *device, const ALCchar *extname) { Stop(__func__); }
ALCboolean alcMakeContextCurrent(ALCcontext *context) { Stop(__func__); }
ALCdevice *alcOpenDevice(const ALCchar *devicename) { Stop(__func__); }
void alcProcessContext(ALCcontext *context) { Stop(__func__); }
void alcSuspendContext(ALCcontext *context) { Stop(__func__); }
ALvoid alutExit(void) { Stop(__func__); }
ALvoid alutInit(ALint *argc, ALbyte **argv) { Stop(__func__); }
ALvoid alutLoadWAVFile(ALbyte *file, ALenum *format, ALvoid **data, ALsizei *size, ALsizei *freq) { Stop(__func__); }
ALvoid alutLoadWAVMemory(ALbyte *memory, ALenum *format, ALvoid **data, ALsizei *size, ALsizei *freq) { Stop(__func__); }
ALvoid alutUnloadWAV(ALenum format, ALvoid *data, ALsizei size, ALsizei freq) { Stop(__func__); }
