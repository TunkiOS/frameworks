#pragma once
#include <os/availability.h>
#include <CoreAudio/AudioHardware.h>
#include <IOKit/IOKitLib.h>

typedef OSStatus (*AudioDriverPlugInDevicePropertyChangedProc)(AudioDeviceID, UInt32, Boolean, AudioDevicePropertyID);
typedef OSStatus (*AudioDriverPlugInStreamPropertyChangedProc)(AudioDeviceID, io_object_t, UInt32, AudioDevicePropertyID);

#ifdef __cplusplus
extern "C" {
#endif

/// What the driver's plug-in is told of the host that opens it.
struct AudioDriverPlugInHostInfo {
    AudioDeviceID mDeviceID;
    io_object_t mIOAudioDevice;
    io_object_t mIOAudioEngine;
    AudioDriverPlugInDevicePropertyChangedProc _Nonnull mDevicePropertyChangedProc;
    AudioDriverPlugInStreamPropertyChangedProc _Nonnull mStreamPropertyChangedProc;
};
typedef struct AudioDriverPlugInHostInfo AudioDriverPlugInHostInfo;
/// Opens the plug-in of a driver. Always fails: such plug-ins are unsupported.
extern OSStatus AudioDriverPlugInOpen(AudioDriverPlugInHostInfo * _Nonnull inHostInfo);
/// Closes the plug-in of a driver. Always fails, as opening one does.
extern OSStatus AudioDriverPlugInClose(AudioDeviceID inDevice);
/// The size of a driver's property. Always fails, as opening a plug-in does.
extern OSStatus AudioDriverPlugInDeviceGetPropertyInfo(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable);
/// The value of a driver's property. Always fails, as opening a plug-in does.
extern OSStatus AudioDriverPlugInDeviceGetProperty(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData);
/// Sets a driver's property. Always fails, as opening a plug-in does.
extern OSStatus AudioDriverPlugInDeviceSetProperty(AudioDeviceID inDevice, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData);
/// The size of a property of a driver's stream. Always fails, as opening a plug-in does.
extern OSStatus AudioDriverPlugInStreamGetPropertyInfo(AudioDeviceID inDevice, io_object_t inIOAudioStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable);
/// The value of a property of a driver's stream. Always fails, as opening a plug-in does.
extern OSStatus AudioDriverPlugInStreamGetProperty(AudioDeviceID inDevice, io_object_t inIOAudioStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData);
/// Sets a property of a driver's stream. Always fails, as opening a plug-in does.
extern OSStatus AudioDriverPlugInStreamSetProperty(AudioDeviceID inDevice, io_object_t inIOAudioStream, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData);

#ifdef __cplusplus
}
#endif
