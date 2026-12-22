// Placeholder bodies for what MediaToolbox declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MediaToolbox/MediaToolbox.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AudioToolbox\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MediaToolbox: %s is not implemented\n", name);
    abort();
}

OSStatus MTAudioProcessingTapCreate(CFAllocatorRef _Nullable allocator, const MTAudioProcessingTapCallbacks * _Nonnull callbacks, MTAudioProcessingTapCreationFlags flags, MTAudioProcessingTapRef _Nullable * _Nonnull tapOut) { Stop(__func__); }
OSStatus MTAudioProcessingTapCreateWithPreferredFormat(CFAllocatorRef _Nullable allocator, const MTAudioProcessingTapCallbacks * _Nonnull callbacks, MTAudioProcessingTapCreationFlags flags, CMAudioFormatDescriptionRef _Nullable preferredFormat, MTAudioProcessingTapRef _Nullable * _Nonnull tapOut) { Stop(__func__); }
OSStatus MTAudioProcessingTapGetSourceAudio(MTAudioProcessingTapRef _Nonnull tap, CMItemCount numberFrames, AudioBufferList * _Nonnull bufferListInOut, MTAudioProcessingTapFlags * _Nullable flagsOut, CMTimeRange * _Nullable timeRangeOut, CMItemCount * _Nullable numberFramesOut) { Stop(__func__); }
void * _Nonnull MTAudioProcessingTapGetStorage(MTAudioProcessingTapRef _Nonnull tap) { Stop(__func__); }
CFTypeID MTAudioProcessingTapGetTypeID(void) { Stop(__func__); }
CFStringRef _Nullable MTCopyLocalizedNameForMediaSubType(CMMediaType mediaType, FourCharCode mediaSubType) { Stop(__func__); }
CFStringRef _Nullable MTCopyLocalizedNameForMediaType(CMMediaType mediaType) { Stop(__func__); }
void MTRegisterProfessionalVideoWorkflowFormatReaders(void) { Stop(__func__); }
