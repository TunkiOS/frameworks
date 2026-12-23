#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreAudio/AudioHardware.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioHardwareServiceProperty_ServiceRestarted = 'srst',
    kAudioHardwareServiceDeviceProperty_VirtualMainVolume = 'vmvc',
    kAudioHardwareServiceDeviceProperty_VirtualMasterVolume API_DEPRECATED("No longer supported.", macos(10.5, 10.5)) API_UNAVAILABLE(ios, watchos, tvos) = kAudioHardwareServiceDeviceProperty_VirtualMainVolume,
    kAudioHardwareServiceDeviceProperty_VirtualMainBalance = 'vmbc',
    kAudioHardwareServiceDeviceProperty_VirtualMasterBalance API_DEPRECATED("No longer supported.", macos(10.5, 10.5)) API_UNAVAILABLE(ios, watchos, tvos) = kAudioHardwareServiceDeviceProperty_VirtualMainBalance
};
#else

enum {
    kAudioHardwareServiceProperty_ServiceRestarted = 'srst',
    kAudioHardwareServiceDeviceProperty_VirtualMainVolume = 'vmvc',
    kAudioHardwareServiceDeviceProperty_VirtualMasterVolume API_DEPRECATED("No longer supported.", macos(10.5, 10.5)) API_UNAVAILABLE(ios, watchos, tvos) = kAudioHardwareServiceDeviceProperty_VirtualMainVolume,
    kAudioHardwareServiceDeviceProperty_VirtualMainBalance = 'vmbc',
    kAudioHardwareServiceDeviceProperty_VirtualMasterBalance API_DEPRECATED("No longer supported.", macos(10.5, 10.5)) API_UNAVAILABLE(ios, watchos, tvos) = kAudioHardwareServiceDeviceProperty_VirtualMainBalance
};
#endif
/// Whether an audio object has a property. The same as asking Core Audio.
extern Boolean AudioHardwareServiceHasProperty(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, watchos, tvos);
/// Whether a property of an audio object can be set.
extern OSStatus AudioHardwareServiceIsPropertySettable(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, Boolean *outIsSettable) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, watchos, tvos);
/// How many bytes a property of an audio object takes.
extern OSStatus AudioHardwareServiceGetPropertyDataSize(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, UInt32 inQualifierDataSize, const void *inQualifierData, UInt32 *outDataSize) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, watchos, tvos);
/// Copies a property of an audio object out.
extern OSStatus AudioHardwareServiceGetPropertyData(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, UInt32 inQualifierDataSize, const void *inQualifierData, UInt32 *ioDataSize, void *outData) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, watchos, tvos);
/// Gives a property of an audio object a value.
extern OSStatus AudioHardwareServiceSetPropertyData(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, UInt32 inQualifierDataSize, const void *inQualifierData, UInt32 inDataSize, const void *inData) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, watchos, tvos);
/// Has a function told when a property of an audio object changes.
extern OSStatus AudioHardwareServiceAddPropertyListener(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, AudioObjectPropertyListenerProc inListener, void *inClientData) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, watchos, tvos);
/// Stops telling a function about a property of an audio object.
extern OSStatus AudioHardwareServiceRemovePropertyListener(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, AudioObjectPropertyListenerProc inListener, void *inClientData) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
