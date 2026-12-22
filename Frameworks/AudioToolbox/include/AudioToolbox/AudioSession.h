#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <CoreAudio/AudioHardware.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kAudioSessionNoError = 0,
    kAudioSessionNotInitialized = '!ini',
    kAudioSessionAlreadyInitialized = 'init',
    kAudioSessionInitializationError = 0x696e693f,
    kAudioSessionUnsupportedPropertyError = 0x7074793f,
    kAudioSessionBadPropertySizeError = '!siz',
    kAudioSessionNotActiveError = '!act',
    kAudioServicesNoHardwareError = 'nohw',
    kAudioSessionNoCategorySet = 0x3f636174,
    kAudioSessionIncompatibleCategory = '!cat',
    kAudioSessionUnspecifiedError = 'what'
};
typedef UInt32 AudioSessionPropertyID;

enum {
    kAudioSessionBeginInterruption = 1,
    kAudioSessionEndInterruption = 0
};

enum {
    kAudioSessionCategory_AmbientSound = 'ambi',
    kAudioSessionCategory_SoloAmbientSound = 'solo',
    kAudioSessionCategory_MediaPlayback = 'medi',
    kAudioSessionCategory_RecordAudio = 'reca',
    kAudioSessionCategory_PlayAndRecord = 'plar',
    kAudioSessionCategory_AudioProcessing = 'proc'
};

enum {
    kAudioSessionOverrideAudioRoute_None = 0,
    kAudioSessionOverrideAudioRoute_Speaker = 'spkr'
};

enum {
    kAudioSessionRouteChangeReason_Unknown = 0,
    kAudioSessionRouteChangeReason_NewDeviceAvailable = 1,
    kAudioSessionRouteChangeReason_OldDeviceUnavailable = 2,
    kAudioSessionRouteChangeReason_CategoryChange = 3,
    kAudioSessionRouteChangeReason_Override = 4,
    kAudioSessionRouteChangeReason_WakeFromSleep = 6,
    kAudioSessionRouteChangeReason_NoSuitableRouteForCategory = 7,
    kAudioSessionRouteChangeReason_RouteConfigurationChange = 8
};

#define kAudioSession_AudioRouteChangeKey_Reason "OutputDeviceDidChange_Reason"

extern const CFStringRef kAudioSession_RouteChangeKey_Reason API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSession_AudioRouteChangeKey_PreviousRouteDescription API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSession_AudioRouteChangeKey_CurrentRouteDescription API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSession_AudioRouteKey_Inputs API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSession_AudioRouteKey_Outputs API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSession_AudioRouteKey_Type API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionInputRoute_LineIn API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionInputRoute_BuiltInMic API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionInputRoute_HeadsetMic API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionInputRoute_BluetoothHFP API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionInputRoute_USBAudio API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionOutputRoute_LineOut API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionOutputRoute_Headphones API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionOutputRoute_BluetoothHFP API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionOutputRoute_BluetoothA2DP API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionOutputRoute_BuiltInReceiver API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionOutputRoute_BuiltInSpeaker API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionOutputRoute_USBAudio API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionOutputRoute_HDMI API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSessionOutputRoute_AirPlay API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSession_InputSourceKey_ID API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSession_InputSourceKey_Description API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSession_OutputDestinationKey_ID API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern const CFStringRef kAudioSession_OutputDestinationKey_Description API_DEPRECATED("No longer supported.", ios(5.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);

enum {
    kAudioSessionInterruptionType_ShouldResume = 'irsm',
    kAudioSessionInterruptionType_ShouldNotResume = '!rsm'
};
typedef UInt32 AudioSessionInterruptionType;

enum {
    kAudioSessionMode_Default = 'dflt',
    kAudioSessionMode_VoiceChat = 'vcct',
    kAudioSessionMode_VideoRecording = 'vrcd',
    kAudioSessionMode_Measurement = 'msmt',
    kAudioSessionMode_GameChat = 'gmct'
};

enum {
    kAudioSessionProperty_PreferredHardwareSampleRate = 'hwsr',
    kAudioSessionProperty_PreferredHardwareIOBufferDuration = 'iobd',
    kAudioSessionProperty_AudioCategory = 'acat',
    kAudioSessionProperty_AudioRouteChange = 'roch',
    kAudioSessionProperty_CurrentHardwareSampleRate = 'chsr',
    kAudioSessionProperty_CurrentHardwareInputNumberChannels = 'chic',
    kAudioSessionProperty_CurrentHardwareOutputNumberChannels = 'choc',
    kAudioSessionProperty_CurrentHardwareOutputVolume = 'chov',
    kAudioSessionProperty_CurrentHardwareInputLatency = 'cilt',
    kAudioSessionProperty_CurrentHardwareOutputLatency = 'colt',
    kAudioSessionProperty_CurrentHardwareIOBufferDuration = 'chbd',
    kAudioSessionProperty_OtherAudioIsPlaying = 'othr',
    kAudioSessionProperty_OverrideAudioRoute = 'ovrd',
    kAudioSessionProperty_AudioInputAvailable = 'aiav',
    kAudioSessionProperty_ServerDied = 'died',
    kAudioSessionProperty_OtherMixableAudioShouldDuck = 'duck',
    kAudioSessionProperty_OverrideCategoryMixWithOthers = 'cmix',
    kAudioSessionProperty_OverrideCategoryDefaultToSpeaker = 'cspk',
    kAudioSessionProperty_OverrideCategoryEnableBluetoothInput = 'cblu',
    kAudioSessionProperty_InterruptionType = 'type',
    kAudioSessionProperty_Mode = 'mode',
    kAudioSessionProperty_InputSources = 'srcs',
    kAudioSessionProperty_OutputDestinations = 'dsts',
    kAudioSessionProperty_InputSource = 'isrc',
    kAudioSessionProperty_OutputDestination = 'odst',
    kAudioSessionProperty_InputGainAvailable = 'igav',
    kAudioSessionProperty_InputGainScalar = 'igsc',
    kAudioSessionProperty_AudioRouteDescription = 'crar'
};
typedef void (*AudioSessionInterruptionListener)(void *, UInt32);
typedef void (*AudioSessionPropertyListener)(void *, AudioSessionPropertyID, UInt32, const void *);
extern OSStatus AudioSessionInitialize(CFRunLoopRef inRunLoop, CFStringRef inRunLoopMode, AudioSessionInterruptionListener inInterruptionListener, void *inClientData) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern OSStatus AudioSessionSetActive(Boolean active) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);

enum {
    kAudioSessionSetActiveFlag_NotifyOthersOnDeactivation = (1 << 0)
};
extern OSStatus AudioSessionSetActiveWithFlags(Boolean active, UInt32 inFlags) API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern OSStatus AudioSessionGetProperty(AudioSessionPropertyID inID, UInt32 *ioDataSize, void *outData) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern OSStatus AudioSessionSetProperty(AudioSessionPropertyID inID, UInt32 inDataSize, const void *inData) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern OSStatus AudioSessionGetPropertySize(AudioSessionPropertyID inID, UInt32 *outDataSize) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern OSStatus AudioSessionAddPropertyListener(AudioSessionPropertyID inID, AudioSessionPropertyListener inProc, void *inClientData) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern OSStatus AudioSessionRemovePropertyListener(AudioSessionPropertyID inID) API_DEPRECATED("No longer supported.", ios(2.0, 2.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
extern OSStatus AudioSessionRemovePropertyListenerWithUserData(AudioSessionPropertyID inID, AudioSessionPropertyListener inProc, void *inClientData) API_DEPRECATED("No longer supported.", ios(2.1, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);

enum {
    kAudioSessionCategory_UserInterfaceSoundEffects = 'uifx',
    kAudioSessionCategory_LiveAudio = 'live'
};

enum {
    kAudioSessionProperty_AudioRoute = 'rout'
};

#define kAudioSession_AudioRouteChangeKey_OldRoute "OutputDeviceDidChange_OldRoute"

#ifdef __cplusplus
}
#endif
