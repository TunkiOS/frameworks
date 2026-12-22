#pragma once
#include <os/availability.h>
#include <os/availability.h>

#define ALC_INVALID 0
#define ALC_VERSION_0_1 1

#ifdef __cplusplus
extern "C" {
#endif

struct ALCdevice_struct;
typedef struct ALCdevice_struct ALCdevice;
struct ALCcontext_struct;
typedef struct ALCcontext_struct ALCcontext;
typedef char ALCboolean;
typedef char ALCchar;
typedef char ALCbyte;
typedef unsigned char ALCubyte;
typedef short ALCshort;
typedef unsigned short ALCushort;
typedef int ALCint;
typedef unsigned int ALCuint;
typedef int ALCsizei;
typedef int ALCenum;
typedef float ALCfloat;
typedef double ALCdouble;
typedef void ALCvoid;

#define ALC_FALSE 0
#define ALC_TRUE 1
#define ALC_FREQUENCY 0x1007
#define ALC_REFRESH 0x1008
#define ALC_SYNC 0x1009
#define ALC_MONO_SOURCES 0x1010
#define ALC_STEREO_SOURCES 0x1011
#define ALC_NO_ERROR ALC_FALSE
#define ALC_INVALID_DEVICE 0xA001
#define ALC_INVALID_CONTEXT 0xA002
#define ALC_INVALID_ENUM 0xA003
#define ALC_INVALID_VALUE 0xA004
#define ALC_OUT_OF_MEMORY 0xA005
#define ALC_DEFAULT_DEVICE_SPECIFIER 0x1004
#define ALC_DEVICE_SPECIFIER 0x1005
#define ALC_EXTENSIONS 0x1006
#define ALC_MAJOR_VERSION 0x1000
#define ALC_MINOR_VERSION 0x1001
#define ALC_ATTRIBUTES_SIZE 0x1002
#define ALC_ALL_ATTRIBUTES 0x1003
#define ALC_DEFAULT_ALL_DEVICES_SPECIFIER 0x1012
#define ALC_ALL_DEVICES_SPECIFIER 0x1013
#define ALC_CAPTURE_DEVICE_SPECIFIER 0x310
#define ALC_CAPTURE_DEFAULT_DEVICE_SPECIFIER 0x311
#define ALC_CAPTURE_SAMPLES 0x312

extern ALCcontext *alcCreateContext(ALCdevice *device, const ALCint *attrlist) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALCboolean alcMakeContextCurrent(ALCcontext *context) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alcProcessContext(ALCcontext *context) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alcSuspendContext(ALCcontext *context) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alcDestroyContext(ALCcontext *context) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALCcontext *alcGetCurrentContext(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALCdevice *alcGetContextsDevice(ALCcontext *context) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALCdevice *alcOpenDevice(const ALCchar *devicename) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALCboolean alcCloseDevice(ALCdevice *device) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALCenum alcGetError(ALCdevice *device) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALCboolean alcIsExtensionPresent(ALCdevice *device, const ALCchar *extname) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void *alcGetProcAddress(ALCdevice *device, const ALCchar *funcname) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALCenum alcGetEnumValue(ALCdevice *device, const ALCchar *enumname) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern const ALCchar *alcGetString(ALCdevice *device, ALCenum param) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alcGetIntegerv(ALCdevice *device, ALCenum param, ALCsizei size, ALCint *data) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALCdevice *alcCaptureOpenDevice(const ALCchar *devicename, ALCuint frequency, ALCenum format, ALCsizei buffersize) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern ALCboolean alcCaptureCloseDevice(ALCdevice *device) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alcCaptureStart(ALCdevice *device) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alcCaptureStop(ALCdevice *device) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
extern void alcCaptureSamples(ALCdevice *device, ALCvoid *buffer, ALCsizei samples) API_DEPRECATED("No longer supported.", macos(10.4, 10.15), ios(2.0, 13.0));
typedef ALCcontext *(*LPALCCREATECONTEXT)(ALCdevice *, const ALCint *);
typedef ALCboolean (*LPALCMAKECONTEXTCURRENT)(ALCcontext *);
typedef void (*LPALCPROCESSCONTEXT)(ALCcontext *);
typedef void (*LPALCSUSPENDCONTEXT)(ALCcontext *);
typedef void (*LPALCDESTROYCONTEXT)(ALCcontext *);
typedef ALCcontext *(*LPALCGETCURRENTCONTEXT)(void);
typedef ALCdevice *(*LPALCGETCONTEXTSDEVICE)(ALCcontext *);
typedef ALCdevice *(*LPALCOPENDEVICE)(const ALCchar *);
typedef ALCboolean (*LPALCCLOSEDEVICE)(ALCdevice *);
typedef ALCenum (*LPALCGETERROR)(ALCdevice *);
typedef ALCboolean (*LPALCISEXTENSIONPRESENT)(ALCdevice *, const ALCchar *);
typedef void *(*LPALCGETPROCADDRESS)(ALCdevice *, const ALCchar *);
typedef ALCenum (*LPALCGETENUMVALUE)(ALCdevice *, const ALCchar *);
typedef const ALCchar *(*LPALCGETSTRING)(ALCdevice *, ALCenum);
typedef void (*LPALCGETINTEGERV)(ALCdevice *, ALCenum, ALCsizei, ALCint *);
typedef ALCdevice *(*LPALCCAPTUREOPENDEVICE)(const ALCchar *, ALCuint, ALCenum, ALCsizei);
typedef ALCboolean (*LPALCCAPTURECLOSEDEVICE)(ALCdevice *);
typedef void (*LPALCCAPTURESTART)(ALCdevice *);
typedef void (*LPALCCAPTURESTOP)(ALCdevice *);
typedef void (*LPALCCAPTURESAMPLES)(ALCdevice *, ALCvoid *, ALCsizei);

#ifdef __cplusplus
}
#endif
