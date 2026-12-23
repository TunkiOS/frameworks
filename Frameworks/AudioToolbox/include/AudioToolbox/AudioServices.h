#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <CoreAudio/AudioHardware.h>
#include <AudioToolbox/AudioHardwareService.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kAudioServicesNoError = 0,
    /// A sound has no such property.
    kAudioServicesUnsupportedPropertyError = 0x7074793f,
    /// The property takes another number of bytes.
    kAudioServicesBadPropertySizeError = '!siz',
    /// What the question is about has the wrong size.
    kAudioServicesBadSpecifierSizeError = '!spc',
    kAudioServicesSystemSoundUnspecifiedError = -1500,
    kAudioServicesSystemSoundClientTimedOutError = -1501,
    kAudioServicesSystemSoundExceededMaximumDurationError = -1502
};
#else

enum {
    kAudioServicesNoError = 0,
    /// A sound has no such property.
    kAudioServicesUnsupportedPropertyError = 0x7074793f,
    /// The property takes another number of bytes.
    kAudioServicesBadPropertySizeError = '!siz',
    /// What the question is about has the wrong size.
    kAudioServicesBadSpecifierSizeError = '!spc',
    kAudioServicesSystemSoundUnspecifiedError = -1500,
    kAudioServicesSystemSoundClientTimedOutError = -1501,
    kAudioServicesSystemSoundExceededMaximumDurationError = -1502
};
#endif
typedef UInt32 SystemSoundID;
typedef UInt32 AudioServicesPropertyID;
/// Is told that a sound has ended.
typedef void (*AudioServicesSystemSoundCompletionProc)(SystemSoundID, void * _Nullable);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : SystemSoundID {
    kSystemSoundID_UserPreferredAlert = 4096,
    kSystemSoundID_FlashScreen = 4094,
    kUserPreferredAlert = kSystemSoundID_UserPreferredAlert
};
#else

enum {
    kSystemSoundID_UserPreferredAlert = 4096,
    kSystemSoundID_FlashScreen = 4094,
    kUserPreferredAlert = kSystemSoundID_UserPreferredAlert
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : SystemSoundID {
    kSystemSoundID_Vibrate = 4095
};
#else

enum {
    kSystemSoundID_Vibrate = 4095
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioServicesPropertyID {
    /// Whether the sound keeps quiet when the user wants no sounds from the interface.
    kAudioServicesPropertyIsUISound = 'isui',
    /// Whether the sound goes on to its end without the program. It is kept without effect.
    kAudioServicesPropertyCompletePlaybackIfAppDies = 'ifdi'
};
#else

enum {
    /// Whether the sound keeps quiet when the user wants no sounds from the interface.
    kAudioServicesPropertyIsUISound = 'isui',
    /// Whether the sound goes on to its end without the program. It is kept without effect.
    kAudioServicesPropertyCompletePlaybackIfAppDies = 'ifdi'
};
#endif
/// Makes a short sound out of a file.
extern OSStatus AudioServicesCreateSystemSoundID(CFURLRef _Nonnull inFileURL, SystemSoundID * _Nonnull outSystemSoundID) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Gets rid of a sound.
extern OSStatus AudioServicesDisposeSystemSoundID(SystemSoundID inSystemSoundID) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Plays a sound that alerts the user, then calls a block.
extern void AudioServicesPlayAlertSoundWithCompletion(SystemSoundID inSystemSoundID, void (^ _Nullable inCompletionBlock)(void)) API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
/// Plays a sound, then calls a block.
extern void AudioServicesPlaySystemSoundWithCompletion(SystemSoundID inSystemSoundID, void (^ _Nullable inCompletionBlock)(void)) API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
/// How many bytes a property takes, and whether it can be set.
extern OSStatus AudioServicesGetPropertyInfo(AudioServicesPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nullable outPropertyDataSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Copies the value of a property out.
extern OSStatus AudioServicesGetProperty(AudioServicesPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nonnull ioPropertyDataSize, void * _Nullable outPropertyData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Gives a property a value.
extern OSStatus AudioServicesSetProperty(AudioServicesPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Plays a sound that alerts the user.
extern void AudioServicesPlayAlertSound(SystemSoundID inSystemSoundID) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Plays a sound.
extern void AudioServicesPlaySystemSound(SystemSoundID inSystemSoundID) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Has a function told, on a run loop, each time a sound has ended.
extern OSStatus AudioServicesAddSystemSoundCompletion(SystemSoundID inSystemSoundID, CFRunLoopRef _Nullable inRunLoop, CFStringRef _Nullable inRunLoopMode, AudioServicesSystemSoundCompletionProc _Nonnull inCompletionRoutine, void * _Nullable inClientData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Stops telling anybody when a sound has ended.
extern void AudioServicesRemoveSystemSoundCompletion(SystemSoundID inSystemSoundID) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFStringRef kAudioServicesDetailIntendedSpatialExperience API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos, macos) __attribute__((swift_private));
/// Plays a sound. Details are taken and not used.
extern void AudioServicesPlaySystemSoundWithDetails(SystemSoundID inSystemSoundID, CFDictionaryRef _Nullable inDetails, void (^ _Nullable inCompletionBlock)(void)) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos, macos) __attribute__((swift_private));
/// Plays a sound that alerts the user. Details are taken and not used.
extern void AudioServicesPlayAlertSoundWithDetails(SystemSoundID inSystemSoundID, CFDictionaryRef _Nullable inDetails, void (^ _Nullable inCompletionBlock)(void)) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos, macos) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
