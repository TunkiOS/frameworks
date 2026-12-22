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
    kAudioServicesUnsupportedPropertyError = 0x7074793f,
    kAudioServicesBadPropertySizeError = '!siz',
    kAudioServicesBadSpecifierSizeError = '!spc',
    kAudioServicesSystemSoundUnspecifiedError = -1500,
    kAudioServicesSystemSoundClientTimedOutError = -1501,
    kAudioServicesSystemSoundExceededMaximumDurationError = -1502
};
#else

enum {
    kAudioServicesNoError = 0,
    kAudioServicesUnsupportedPropertyError = 0x7074793f,
    kAudioServicesBadPropertySizeError = '!siz',
    kAudioServicesBadSpecifierSizeError = '!spc',
    kAudioServicesSystemSoundUnspecifiedError = -1500,
    kAudioServicesSystemSoundClientTimedOutError = -1501,
    kAudioServicesSystemSoundExceededMaximumDurationError = -1502
};
#endif
typedef UInt32 SystemSoundID;
typedef UInt32 AudioServicesPropertyID;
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
    kAudioServicesPropertyIsUISound = 'isui',
    kAudioServicesPropertyCompletePlaybackIfAppDies = 'ifdi'
};
#else

enum {
    kAudioServicesPropertyIsUISound = 'isui',
    kAudioServicesPropertyCompletePlaybackIfAppDies = 'ifdi'
};
#endif
extern OSStatus AudioServicesCreateSystemSoundID(CFURLRef _Nonnull inFileURL, SystemSoundID * _Nonnull outSystemSoundID) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioServicesDisposeSystemSoundID(SystemSoundID inSystemSoundID) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern void AudioServicesPlayAlertSoundWithCompletion(SystemSoundID inSystemSoundID, void (^ _Nullable inCompletionBlock)(void)) API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
extern void AudioServicesPlaySystemSoundWithCompletion(SystemSoundID inSystemSoundID, void (^ _Nullable inCompletionBlock)(void)) API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioServicesGetPropertyInfo(AudioServicesPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nullable outPropertyDataSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioServicesGetProperty(AudioServicesPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nonnull ioPropertyDataSize, void * _Nullable outPropertyData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioServicesSetProperty(AudioServicesPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern void AudioServicesPlayAlertSound(SystemSoundID inSystemSoundID) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern void AudioServicesPlaySystemSound(SystemSoundID inSystemSoundID) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioServicesAddSystemSoundCompletion(SystemSoundID inSystemSoundID, CFRunLoopRef _Nullable inRunLoop, CFStringRef _Nullable inRunLoopMode, AudioServicesSystemSoundCompletionProc _Nonnull inCompletionRoutine, void * _Nullable inClientData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern void AudioServicesRemoveSystemSoundCompletion(SystemSoundID inSystemSoundID) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
extern const CFStringRef kAudioServicesDetailIntendedSpatialExperience API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos, macos) __attribute__((swift_private));
extern void AudioServicesPlaySystemSoundWithDetails(SystemSoundID inSystemSoundID, CFDictionaryRef _Nullable inDetails, void (^ _Nullable inCompletionBlock)(void)) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos, macos) __attribute__((swift_private));
extern void AudioServicesPlayAlertSoundWithDetails(SystemSoundID inSystemSoundID, CFDictionaryRef _Nullable inDetails, void (^ _Nullable inCompletionBlock)(void)) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos, macos) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
