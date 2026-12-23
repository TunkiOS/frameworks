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
    /// The session wasn't initialized.
    kAudioSessionNotInitialized = '!ini',
    /// The session was initialized before.
    kAudioSessionAlreadyInitialized = 'init',
    kAudioSessionInitializationError = 0x696e693f,
    /// There is no such property, or it can't be set.
    kAudioSessionUnsupportedPropertyError = 0x7074793f,
    /// The property takes another number of bytes.
    kAudioSessionBadPropertySizeError = '!siz',
    kAudioSessionNotActiveError = '!act',
    kAudioServicesNoHardwareError = 'nohw',
    kAudioSessionNoCategorySet = 0x3f636174,
    /// There is no such category.
    kAudioSessionIncompatibleCategory = '!cat',
    kAudioSessionUnspecifiedError = 'what'
};
typedef UInt32 AudioSessionPropertyID;

enum {
    kAudioSessionBeginInterruption = 1,
    kAudioSessionEndInterruption = 0
};

enum {
    /// Sound that isn't essential, along with that of other programs.
    kAudioSessionCategory_AmbientSound = 'ambi',
    /// Sound that isn't essential, but in place of other programs.
    kAudioSessionCategory_SoloAmbientSound = 'solo',
    /// Sound that the program is there for.
    kAudioSessionCategory_MediaPlayback = 'medi',
    /// Recording.
    kAudioSessionCategory_RecordAudio = 'reca',
    /// Playing and recording at once.
    kAudioSessionCategory_PlayAndRecord = 'plar',
    /// Neither playing nor recording, only working on sound.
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
    /// No special use.
    kAudioSessionMode_Default = 'dflt',
    kAudioSessionMode_VoiceChat = 'vcct',
    kAudioSessionMode_VideoRecording = 'vrcd',
    kAudioSessionMode_Measurement = 'msmt',
    kAudioSessionMode_GameChat = 'gmct'
};

enum {
    /// The sample rate that the program would like. It is kept.
    kAudioSessionProperty_PreferredHardwareSampleRate = 'hwsr',
    /// How many seconds the program would like in a buffer. It is kept.
    kAudioSessionProperty_PreferredHardwareIOBufferDuration = 'iobd',
    /// What the program uses sound for.
    kAudioSessionProperty_AudioCategory = 'acat',
    kAudioSessionProperty_AudioRouteChange = 'roch',
    /// The sample rate of the device.
    kAudioSessionProperty_CurrentHardwareSampleRate = 'chsr',
    /// How many channels can be recorded.
    kAudioSessionProperty_CurrentHardwareInputNumberChannels = 'chic',
    /// How many channels can be played.
    kAudioSessionProperty_CurrentHardwareOutputNumberChannels = 'choc',
    /// How loud the device is set. Always 1.
    kAudioSessionProperty_CurrentHardwareOutputVolume = 'chov',
    /// How late sound comes in. Always 0.
    kAudioSessionProperty_CurrentHardwareInputLatency = 'cilt',
    /// How late sound goes out. Always 0.
    kAudioSessionProperty_CurrentHardwareOutputLatency = 'colt',
    /// How many seconds are in a buffer.
    kAudioSessionProperty_CurrentHardwareIOBufferDuration = 'chbd',
    /// Whether another program plays. Always 0.
    kAudioSessionProperty_OtherAudioIsPlaying = 'othr',
    /// Whether sound goes to the loudspeaker whatever is plugged in.
    kAudioSessionProperty_OverrideAudioRoute = 'ovrd',
    /// Whether something can be recorded.
    kAudioSessionProperty_AudioInputAvailable = 'aiav',
    kAudioSessionProperty_ServerDied = 'died',
    /// Whether others should be softer meanwhile.
    kAudioSessionProperty_OtherMixableAudioShouldDuck = 'duck',
    /// Whether others may play along.
    kAudioSessionProperty_OverrideCategoryMixWithOthers = 'cmix',
    /// Whether the loudspeaker is used in place of the receiver.
    kAudioSessionProperty_OverrideCategoryDefaultToSpeaker = 'cspk',
    /// Whether Bluetooth headsets may record.
    kAudioSessionProperty_OverrideCategoryEnableBluetoothInput = 'cblu',
    kAudioSessionProperty_InterruptionType = 'type',
    /// A special use within the category.
    kAudioSessionProperty_Mode = 'mode',
    kAudioSessionProperty_InputSources = 'srcs',
    kAudioSessionProperty_OutputDestinations = 'dsts',
    kAudioSessionProperty_InputSource = 'isrc',
    kAudioSessionProperty_OutputDestination = 'odst',
    /// Whether the loudness of the input can be set. Always 0.
    kAudioSessionProperty_InputGainAvailable = 'igav',
    kAudioSessionProperty_InputGainScalar = 'igsc',
    /// The devices that sound comes from and goes to.
    kAudioSessionProperty_AudioRouteDescription = 'crar'
};
/// Would be told of interruptions. Nothing interrupts a program here.
typedef void (*AudioSessionInterruptionListener)(void *, UInt32);
/// Is told that a property of the session has changed.
typedef void (*AudioSessionPropertyListener)(void *, AudioSessionPropertyID, UInt32, const void *);
/// Sets the session up. A program does it once.
extern OSStatus AudioSessionInitialize(CFRunLoopRef inRunLoop, CFStringRef inRunLoopMode, AudioSessionInterruptionListener inInterruptionListener, void *inClientData) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// Turns the session on or off.
extern OSStatus AudioSessionSetActive(Boolean active) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);

enum {
    kAudioSessionSetActiveFlag_NotifyOthersOnDeactivation = (1 << 0)
};
/// Turns the session on or off, with a word on what others should know.
extern OSStatus AudioSessionSetActiveWithFlags(Boolean active, UInt32 inFlags) API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// Copies the value of a property out.
extern OSStatus AudioSessionGetProperty(AudioSessionPropertyID inID, UInt32 *ioDataSize, void *outData) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// Gives a property a value.
extern OSStatus AudioSessionSetProperty(AudioSessionPropertyID inID, UInt32 inDataSize, const void *inData) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// How many bytes a property takes.
extern OSStatus AudioSessionGetPropertySize(AudioSessionPropertyID inID, UInt32 *outDataSize) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// Has a function told whenever a property changes.
extern OSStatus AudioSessionAddPropertyListener(AudioSessionPropertyID inID, AudioSessionPropertyListener inProc, void *inClientData) API_DEPRECATED("No longer supported.", ios(2.0, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// Stops telling anybody about a property.
extern OSStatus AudioSessionRemovePropertyListener(AudioSessionPropertyID inID) API_DEPRECATED("No longer supported.", ios(2.0, 2.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);
/// Stops telling one function about a property.
extern OSStatus AudioSessionRemovePropertyListenerWithUserData(AudioSessionPropertyID inID, AudioSessionPropertyListener inProc, void *inClientData) API_DEPRECATED("No longer supported.", ios(2.1, 7.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos, watchos, tvos);

enum {
    /// An older name for sounds of the interface.
    kAudioSessionCategory_UserInterfaceSoundEffects = 'uifx',
    /// An older name for playing an instrument.
    kAudioSessionCategory_LiveAudio = 'live'
};

enum {
    /// The name of the device that sound goes to.
    kAudioSessionProperty_AudioRoute = 'rout'
};

#define kAudioSession_AudioRouteChangeKey_OldRoute "OutputDeviceDidChange_OldRoute"

#ifdef __cplusplus
}
#endif
