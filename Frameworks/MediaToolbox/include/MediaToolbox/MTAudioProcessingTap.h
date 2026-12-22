#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMTimeRange.h>
#include <CoreMedia/CMFormatDescription.h>
#include <AudioToolbox/AudioToolbox.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) opaqueMTAudioProcessingTap;
typedef const struct opaqueMTAudioProcessingTap *MTAudioProcessingTapRef;
extern CFTypeID MTAudioProcessingTapGetTypeID(void) API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
typedef uint32_t MTAudioProcessingTapCreationFlags;
#ifdef __OBJC__

enum : MTAudioProcessingTapCreationFlags {
    kMTAudioProcessingTapCreationFlag_PreEffects = (1 << 0),
    kMTAudioProcessingTapCreationFlag_PostEffects = (1 << 1)
};
#else

enum {
    kMTAudioProcessingTapCreationFlag_PreEffects = (1 << 0),
    kMTAudioProcessingTapCreationFlag_PostEffects = (1 << 1)
};
#endif
typedef uint32_t MTAudioProcessingTapFlags;
#ifdef __OBJC__

enum : MTAudioProcessingTapFlags {
    kMTAudioProcessingTapFlag_StartOfStream = (1 << 8),
    kMTAudioProcessingTapFlag_EndOfStream = (1 << 9)
};
#else

enum {
    kMTAudioProcessingTapFlag_StartOfStream = (1 << 8),
    kMTAudioProcessingTapFlag_EndOfStream = (1 << 9)
};
#endif
typedef void (*MTAudioProcessingTapInitCallback)(MTAudioProcessingTapRef _Nonnull, void * _Nullable, void * _Nullable * _Nonnull);
typedef void (*MTAudioProcessingTapFinalizeCallback)(MTAudioProcessingTapRef _Nonnull);
typedef void (*MTAudioProcessingTapPrepareCallback)(MTAudioProcessingTapRef _Nonnull, CMItemCount, const AudioStreamBasicDescription * _Nonnull);
typedef void (*MTAudioProcessingTapUnprepareCallback)(MTAudioProcessingTapRef _Nonnull);
typedef void (*MTAudioProcessingTapProcessCallback)(MTAudioProcessingTapRef _Nonnull, CMItemCount, MTAudioProcessingTapFlags, AudioBufferList * _Nonnull, CMItemCount * _Nonnull, MTAudioProcessingTapFlags * _Nonnull);
#ifdef __OBJC__

enum : int {
    kMTAudioProcessingTapCallbacksVersion_0 = 0
};
#else

enum {
    kMTAudioProcessingTapCallbacksVersion_0 = 0
};
#endif

#pragma pack(push, 4)
typedef struct {
    int version;
    void * _Nullable clientInfo;
    MTAudioProcessingTapInitCallback _Nullable init;
    MTAudioProcessingTapFinalizeCallback _Nullable finalize;
    MTAudioProcessingTapPrepareCallback _Nullable prepare;
    MTAudioProcessingTapUnprepareCallback _Nullable unprepare;
    MTAudioProcessingTapProcessCallback _Nonnull process;
} MTAudioProcessingTapCallbacks API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
#pragma pack(pop)
extern OSStatus MTAudioProcessingTapCreate(CFAllocatorRef _Nullable allocator, const MTAudioProcessingTapCallbacks * _Nonnull callbacks, MTAudioProcessingTapCreationFlags flags, __attribute__((cf_returns_retained)) MTAudioProcessingTapRef _Nullable * _Nonnull tapOut) API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern OSStatus MTAudioProcessingTapCreateWithPreferredFormat(CFAllocatorRef _Nullable allocator, const MTAudioProcessingTapCallbacks * _Nonnull callbacks, MTAudioProcessingTapCreationFlags flags, CMAudioFormatDescriptionRef _Nullable preferredFormat, __attribute__((cf_returns_retained)) MTAudioProcessingTapRef _Nullable * _Nonnull tapOut) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
extern void * _Nonnull MTAudioProcessingTapGetStorage(MTAudioProcessingTapRef _Nonnull tap) API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern OSStatus MTAudioProcessingTapGetSourceAudio(MTAudioProcessingTapRef _Nonnull tap, CMItemCount numberFrames, AudioBufferList * _Nonnull bufferListInOut, MTAudioProcessingTapFlags * _Nullable flagsOut, CMTimeRange * _Nullable timeRangeOut, CMItemCount * _Nullable numberFramesOut) API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
