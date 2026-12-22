#pragma once
#include <os/availability.h>
#include <os/availability.h>

#define AL_INVALID (-1)
#ifndef __OBJC__
#define AL_ILLEGAL_ENUM AL_INVALID_ENUM
#define AL_ILLEGAL_COMMAND AL_INVALID_OPERATION
#endif

typedef char ALboolean;
typedef char ALchar;
typedef char ALbyte;
typedef unsigned char ALubyte;
typedef short ALshort;
typedef unsigned short ALushort;
typedef int ALint;
typedef unsigned int ALuint;
typedef int ALsizei;
typedef int ALenum;
typedef float ALfloat;
typedef double ALdouble;
typedef void ALvoid;

#define AL_NONE 0
#define AL_FALSE 0
#define AL_TRUE 1
#define AL_SOURCE_RELATIVE 0x202
#define AL_CONE_INNER_ANGLE 0x1001
#define AL_CONE_OUTER_ANGLE 0x1002
#define AL_PITCH 0x1003
#define AL_POSITION 0x1004
#define AL_DIRECTION 0x1005
#define AL_VELOCITY 0x1006
#define AL_LOOPING 0x1007
#define AL_BUFFER 0x1009
#define AL_GAIN 0x100A
#define AL_MIN_GAIN 0x100D
#define AL_MAX_GAIN 0x100E
#define AL_ORIENTATION 0x100F
#define AL_SOURCE_STATE 0x1010
#define AL_INITIAL 0x1011
#define AL_PLAYING 0x1012
#define AL_PAUSED 0x1013
#define AL_STOPPED 0x1014
#define AL_BUFFERS_QUEUED 0x1015
#define AL_BUFFERS_PROCESSED 0x1016
#define AL_SEC_OFFSET 0x1024
#define AL_SAMPLE_OFFSET 0x1025
#define AL_BYTE_OFFSET 0x1026
#define AL_SOURCE_TYPE 0x1027
#define AL_STATIC 0x1028
#define AL_STREAMING 0x1029
#define AL_UNDETERMINED 0x1030
#define AL_FORMAT_MONO8 0x1100
#define AL_FORMAT_MONO16 0x1101
#define AL_FORMAT_STEREO8 0x1102
#define AL_FORMAT_STEREO16 0x1103
#define AL_REFERENCE_DISTANCE 0x1020
#define AL_ROLLOFF_FACTOR 0x1021
#define AL_CONE_OUTER_GAIN 0x1022
#define AL_MAX_DISTANCE 0x1023
#define AL_FREQUENCY 0x2001
#define AL_BITS 0x2002
#define AL_CHANNELS 0x2003
#define AL_SIZE 0x2004
#define AL_UNUSED 0x2010
#define AL_PENDING 0x2011
#define AL_PROCESSED 0x2012
#define AL_NO_ERROR AL_FALSE
#define AL_INVALID_NAME 0xA001
#define AL_INVALID_ENUM 0xA002
#define AL_INVALID_VALUE 0xA003
#define AL_INVALID_OPERATION 0xA004
#define AL_OUT_OF_MEMORY 0xA005
#define AL_VENDOR 0xB001
#define AL_VERSION 0xB002
#define AL_RENDERER 0xB003
#define AL_EXTENSIONS 0xB004
#define AL_DOPPLER_FACTOR 0xC000
#define AL_DOPPLER_VELOCITY 0xC001
#define AL_SPEED_OF_SOUND 0xC003
#define AL_DISTANCE_MODEL 0xD000
#define AL_INVERSE_DISTANCE 0xD001
#define AL_INVERSE_DISTANCE_CLAMPED 0xD002
#define AL_LINEAR_DISTANCE 0xD003
#define AL_LINEAR_DISTANCE_CLAMPED 0xD004
#define AL_EXPONENT_DISTANCE 0xD005
#define AL_EXPONENT_DISTANCE_CLAMPED 0xD006

#ifdef __cplusplus
extern "C" {
#endif

extern void alEnable(ALenum capability) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alDisable(ALenum capability) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALboolean alIsEnabled(ALenum capability) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern const ALchar *alGetString(ALenum param) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetBooleanv(ALenum param, ALboolean *data) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetIntegerv(ALenum param, ALint *data) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetFloatv(ALenum param, ALfloat *data) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetDoublev(ALenum param, ALdouble *data) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALboolean alGetBoolean(ALenum param) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALint alGetInteger(ALenum param) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALfloat alGetFloat(ALenum param) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALdouble alGetDouble(ALenum param) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALenum alGetError(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALboolean alIsExtensionPresent(const ALchar *extname) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void *alGetProcAddress(const ALchar *fname) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALenum alGetEnumValue(const ALchar *ename) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alListenerf(ALenum param, ALfloat value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alListener3f(ALenum param, ALfloat value1, ALfloat value2, ALfloat value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alListenerfv(ALenum param, const ALfloat *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alListeneri(ALenum param, ALint value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alListener3i(ALenum param, ALint value1, ALint value2, ALint value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alListeneriv(ALenum param, const ALint *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetListenerf(ALenum param, ALfloat *value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetListener3f(ALenum param, ALfloat *value1, ALfloat *value2, ALfloat *value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetListenerfv(ALenum param, ALfloat *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetListeneri(ALenum param, ALint *value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetListener3i(ALenum param, ALint *value1, ALint *value2, ALint *value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetListeneriv(ALenum param, ALint *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGenSources(ALsizei n, ALuint *sources) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alDeleteSources(ALsizei n, const ALuint *sources) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALboolean alIsSource(ALuint sid) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourcef(ALuint sid, ALenum param, ALfloat value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSource3f(ALuint sid, ALenum param, ALfloat value1, ALfloat value2, ALfloat value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourcefv(ALuint sid, ALenum param, const ALfloat *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourcei(ALuint sid, ALenum param, ALint value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSource3i(ALuint sid, ALenum param, ALint value1, ALint value2, ALint value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourceiv(ALuint sid, ALenum param, const ALint *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetSourcef(ALuint sid, ALenum param, ALfloat *value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetSource3f(ALuint sid, ALenum param, ALfloat *value1, ALfloat *value2, ALfloat *value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetSourcefv(ALuint sid, ALenum param, ALfloat *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetSourcei(ALuint sid, ALenum param, ALint *value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetSource3i(ALuint sid, ALenum param, ALint *value1, ALint *value2, ALint *value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetSourceiv(ALuint sid, ALenum param, ALint *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourcePlayv(ALsizei ns, const ALuint *sids) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourceStopv(ALsizei ns, const ALuint *sids) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourceRewindv(ALsizei ns, const ALuint *sids) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourcePausev(ALsizei ns, const ALuint *sids) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourcePlay(ALuint sid) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourceStop(ALuint sid) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourceRewind(ALuint sid) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourcePause(ALuint sid) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourceQueueBuffers(ALuint sid, ALsizei numEntries, const ALuint *bids) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSourceUnqueueBuffers(ALuint sid, ALsizei numEntries, ALuint *bids) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGenBuffers(ALsizei n, ALuint *buffers) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alDeleteBuffers(ALsizei n, const ALuint *buffers) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALboolean alIsBuffer(ALuint bid) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alBufferData(ALuint bid, ALenum format, const ALvoid *data, ALsizei size, ALsizei freq) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alBufferf(ALuint bid, ALenum param, ALfloat value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alBuffer3f(ALuint bid, ALenum param, ALfloat value1, ALfloat value2, ALfloat value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alBufferfv(ALuint bid, ALenum param, const ALfloat *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alBufferi(ALuint bid, ALenum param, ALint value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alBuffer3i(ALuint bid, ALenum param, ALint value1, ALint value2, ALint value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alBufferiv(ALuint bid, ALenum param, const ALint *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetBufferf(ALuint bid, ALenum param, ALfloat *value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetBuffer3f(ALuint bid, ALenum param, ALfloat *value1, ALfloat *value2, ALfloat *value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetBufferfv(ALuint bid, ALenum param, ALfloat *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetBufferi(ALuint bid, ALenum param, ALint *value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetBuffer3i(ALuint bid, ALenum param, ALint *value1, ALint *value2, ALint *value3) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alGetBufferiv(ALuint bid, ALenum param, ALint *values) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alDopplerFactor(ALfloat value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alDopplerVelocity(ALfloat value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alSpeedOfSound(ALfloat value) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alDistanceModel(ALenum distanceModel) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
typedef void (*LPALENABLE)(ALenum);
typedef void (*LPALDISABLE)(ALenum);
typedef ALboolean (*LPALISENABLED)(ALenum);
typedef const ALchar *(*LPALGETSTRING)(ALenum);
typedef void (*LPALGETBOOLEANV)(ALenum, ALboolean *);
typedef void (*LPALGETINTEGERV)(ALenum, ALint *);
typedef void (*LPALGETFLOATV)(ALenum, ALfloat *);
typedef void (*LPALGETDOUBLEV)(ALenum, ALdouble *);
typedef ALboolean (*LPALGETBOOLEAN)(ALenum);
typedef ALint (*LPALGETINTEGER)(ALenum);
typedef ALfloat (*LPALGETFLOAT)(ALenum);
typedef ALdouble (*LPALGETDOUBLE)(ALenum);
typedef ALenum (*LPALGETERROR)(void);
typedef ALboolean (*LPALISEXTENSIONPRESENT)(const ALchar *);
typedef void *(*LPALGETPROCADDRESS)(const ALchar *);
typedef ALenum (*LPALGETENUMVALUE)(const ALchar *);
typedef void (*LPALLISTENERF)(ALenum, ALfloat);
typedef void (*LPALLISTENER3F)(ALenum, ALfloat, ALfloat, ALfloat);
typedef void (*LPALLISTENERFV)(ALenum, const ALfloat *);
typedef void (*LPALLISTENERI)(ALenum, ALint);
typedef void (*LPALLISTENER3I)(ALenum, ALint, ALint, ALint);
typedef void (*LPALLISTENERIV)(ALenum, const ALint *);
typedef void (*LPALGETLISTENERF)(ALenum, ALfloat *);
typedef void (*LPALGETLISTENER3F)(ALenum, ALfloat *, ALfloat *, ALfloat *);
typedef void (*LPALGETLISTENERFV)(ALenum, ALfloat *);
typedef void (*LPALGETLISTENERI)(ALenum, ALint *);
typedef void (*LPALGETLISTENER3I)(ALenum, ALint *, ALint *, ALint *);
typedef void (*LPALGETLISTENERIV)(ALenum, ALint *);
typedef void (*LPALGENSOURCES)(ALsizei, ALuint *);
typedef void (*LPALDELETESOURCES)(ALsizei, const ALuint *);
typedef ALboolean (*LPALISSOURCE)(ALuint);
typedef void (*LPALSOURCEF)(ALuint, ALenum, ALfloat);
typedef void (*LPALSOURCE3F)(ALuint, ALenum, ALfloat, ALfloat, ALfloat);
typedef void (*LPALSOURCEFV)(ALuint, ALenum, const ALfloat *);
typedef void (*LPALSOURCEI)(ALuint, ALenum, ALint);
typedef void (*LPALSOURCE3I)(ALuint, ALenum, ALint, ALint, ALint);
typedef void (*LPALSOURCEIV)(ALuint, ALenum, const ALint *);
typedef void (*LPALGETSOURCEF)(ALuint, ALenum, ALfloat *);
typedef void (*LPALGETSOURCE3F)(ALuint, ALenum, ALfloat *, ALfloat *, ALfloat *);
typedef void (*LPALGETSOURCEFV)(ALuint, ALenum, ALfloat *);
typedef void (*LPALGETSOURCEI)(ALuint, ALenum, ALint *);
typedef void (*LPALGETSOURCE3I)(ALuint, ALenum, ALint *, ALint *, ALint *);
typedef void (*LPALGETSOURCEIV)(ALuint, ALenum, ALint *);
typedef void (*LPALSOURCEPLAYV)(ALsizei, const ALuint *);
typedef void (*LPALSOURCESTOPV)(ALsizei, const ALuint *);
typedef void (*LPALSOURCEREWINDV)(ALsizei, const ALuint *);
typedef void (*LPALSOURCEPAUSEV)(ALsizei, const ALuint *);
typedef void (*LPALSOURCEPLAY)(ALuint);
typedef void (*LPALSOURCESTOP)(ALuint);
typedef void (*LPALSOURCEREWIND)(ALuint);
typedef void (*LPALSOURCEPAUSE)(ALuint);
typedef void (*LPALSOURCEQUEUEBUFFERS)(ALuint, ALsizei, const ALuint *);
typedef void (*LPALSOURCEUNQUEUEBUFFERS)(ALuint, ALsizei, ALuint *);
typedef void (*LPALGENBUFFERS)(ALsizei, ALuint *);
typedef void (*LPALDELETEBUFFERS)(ALsizei, const ALuint *);
typedef ALboolean (*LPALISBUFFER)(ALuint);
typedef void (*LPALBUFFERDATA)(ALuint, ALenum, const ALvoid *, ALsizei, ALsizei);
typedef void (*LPALBUFFERF)(ALuint, ALenum, ALfloat);
typedef void (*LPALBUFFER3F)(ALuint, ALenum, ALfloat, ALfloat, ALfloat);
typedef void (*LPALBUFFERFV)(ALuint, ALenum, const ALfloat *);
typedef void (*LPALBUFFERI)(ALuint, ALenum, ALint);
typedef void (*LPALBUFFER3I)(ALuint, ALenum, ALint, ALint, ALint);
typedef void (*LPALBUFFERIV)(ALuint, ALenum, const ALint *);
typedef void (*LPALGETBUFFERF)(ALuint, ALenum, ALfloat *);
typedef void (*LPALGETBUFFER3F)(ALuint, ALenum, ALfloat *, ALfloat *, ALfloat *);
typedef void (*LPALGETBUFFERFV)(ALuint, ALenum, ALfloat *);
typedef void (*LPALGETBUFFERI)(ALuint, ALenum, ALint *);
typedef void (*LPALGETBUFFER3I)(ALuint, ALenum, ALint *, ALint *, ALint *);
typedef void (*LPALGETBUFFERIV)(ALuint, ALenum, ALint *);
typedef void (*LPALDOPPLERFACTOR)(ALfloat);
typedef void (*LPALDOPPLERVELOCITY)(ALfloat);
typedef void (*LPALSPEEDOFSOUND)(ALfloat);
typedef void (*LPALDISTANCEMODEL)(ALenum);

#ifdef __cplusplus
}
#endif
