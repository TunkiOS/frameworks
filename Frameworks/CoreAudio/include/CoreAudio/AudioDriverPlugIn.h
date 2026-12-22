#pragma once
#include <os/availability.h>
#include <CoreAudio/AudioHardware.h>
#include <IOKit/IOKitLib.h>

typedef OSStatus (*AudioDriverPlugInDevicePropertyChangedProc)(AudioDeviceID, UInt32, Boolean, AudioDevicePropertyID);
typedef OSStatus (*AudioDriverPlugInStreamPropertyChangedProc)(AudioDeviceID, io_object_t, UInt32, AudioDevicePropertyID);

#ifdef __cplusplus
extern "C" {
#endif

struct AudioDriverPlugInHostInfo {
    AudioDeviceID mDeviceID;
    io_object_t mIOAudioDevice;
    io_object_t mIOAudioEngine;
    AudioDriverPlugInDevicePropertyChangedProc _Nonnull mDevicePropertyChangedProc;
    AudioDriverPlugInStreamPropertyChangedProc _Nonnull mStreamPropertyChangedProc;
};
typedef struct AudioDriverPlugInHostInfo AudioDriverPlugInHostInfo;
extern OSStatus AudioDriverPlugInOpen(AudioDriverPlugInHostInfo * _Nonnull inHostInfo);
extern OSStatus AudioDriverPlugInClose(AudioDeviceID inDevice);
extern OSStatus AudioDriverPlugInDeviceGetPropertyInfo(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable);
extern OSStatus AudioDriverPlugInDeviceGetProperty(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData);
extern OSStatus AudioDriverPlugInDeviceSetProperty(AudioDeviceID inDevice, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData);
extern OSStatus AudioDriverPlugInStreamGetPropertyInfo(AudioDeviceID inDevice, io_object_t inIOAudioStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable);
extern OSStatus AudioDriverPlugInStreamGetProperty(AudioDeviceID inDevice, io_object_t inIOAudioStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData);
extern OSStatus AudioDriverPlugInStreamSetProperty(AudioDeviceID inDevice, io_object_t inIOAudioStream, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData);

#ifdef __cplusplus
}
#endif
