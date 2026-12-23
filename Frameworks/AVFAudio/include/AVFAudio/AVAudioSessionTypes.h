#pragma once
#include <os/availability.h>
#import <CoreAudioTypes/CoreAudioTypes.h>
#import <Foundation/Foundation.h>
#import <os/base.h>

/// A kind of device.
typedef NSString *AVAudioSessionPort __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// The microphone of a nearby iPhone.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortContinuityMicrophone API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0)) API_UNAVAILABLE(macos);
/// A line-in socket.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortLineIn API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// The device's own microphone.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBuiltInMic API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// The microphone of a wired headset.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortHeadsetMic API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A line-out socket.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortLineOut API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Wired headphones.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortHeadphones API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A Bluetooth device for music.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBluetoothA2DP API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// The speaker that is held to the ear for calls.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBuiltInReceiver API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// The device's own speaker.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBuiltInSpeaker API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A television or the like on HDMI.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortHDMI API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A device on the network, through AirPlay.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortAirPlay API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A device with Bluetooth Low Energy.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBluetoothLE API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A Bluetooth headset for calls.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBluetoothHFP API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A device on USB.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortUSBAudio API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A car.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortCarAudio API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A device that is only software.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortVirtual API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
/// A device on PCI.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortPCI API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
/// A device on FireWire.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortFireWire API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
/// A display on DisplayPort.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortDisplayPort API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
/// A device on the network, through Audio Video Bridging.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortAVB API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
/// A device on Thunderbolt.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortThunderbolt API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
/// A device that an extension of an app provides.
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortMediaDeviceExtension API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos);
/// What an app uses sound for.
typedef NSString *AVAudioSessionCategory __attribute__((swift_wrapper(enum)));
/// Sound that isn't important. It mixes with other apps', and the silent switch turns it off.
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryAmbient API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// The same, but other apps have to be silent. This is the first category.
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategorySoloAmbient API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Sound that the app is there for, which the silent switch leaves alone.
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryPlayback API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Recording, without playing.
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryRecord API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Recording and playing, as for calls.
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryPlayAndRecord API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Neither recording nor playing, only computing.
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryAudioProcessing API_DEPRECATED("No longer supported.", ios(3.0, 10.0)) API_UNAVAILABLE(watchos, tvos, macos);
/// Different sound on more than one device at a time.
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryMultiRoute API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// What an app does with sound within its category.
typedef NSString *AVAudioSessionMode __attribute__((swift_wrapper(enum)));
/// Nothing special.
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeDefault API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A call.
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeVoiceChat API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A call that a game makes.
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeGameChat API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Recording a movie.
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeVideoRecording API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Measuring, with as little change to the sound as can be.
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeMeasurement API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Playing a movie.
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeMoviePlayback API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// A call with video.
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeVideoChat API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Somebody speaking, as in a podcast, which should stop rather than get quieter.
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeSpokenAudio API_AVAILABLE(ios(9.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Spoken directions, as for driving.
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeVoicePrompt API_AVAILABLE(ios(12.0), watchos(5.0), tvos(12.0)) API_UNAVAILABLE(macos);
/// Short videos, one after another.
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeShortFormVideo API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos);
/// Playing on two devices.
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeDualRoute API_AVAILABLE(ios(26.2)) API_UNAVAILABLE(watchos, tvos, visionos, macos);
/// The app was interrupted, or may go on.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionInterruptionNotification API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_DEPRECATED("No longer supported.", visionos(1.0, 27.0)) API_UNAVAILABLE(macos);
/// The devices in use changed.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionRouteChangeNotification API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// The system's sound service ended.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionMediaServicesWereLostNotification API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// The system's sound service is back, and the app has to set up its sound anew.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionMediaServicesWereResetNotification API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Another app began or ended sound that is more important.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionSilenceSecondaryAudioHintNotification API_AVAILABLE(ios(8.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Sound can come from all around now, or no longer.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionSpatialPlaybackCapabilitiesChangedNotification API_AVAILABLE(ios(15.0), watchos(8.0), tvos(15.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.spatialPlaybackCapabilitiesChangedNotification")));
/// How sound with more channels is played changed.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionRenderingModeChangeNotification API_AVAILABLE(ios(17.2), tvos(17.2)) API_UNAVAILABLE(watchos, macos, visionos) __attribute__((swift_name("AVAudioSession.renderingModeChangeNotification")));
/// How sound can be played changed.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionRenderingCapabilitiesChangeNotification API_AVAILABLE(ios(17.2), tvos(17.2)) API_UNAVAILABLE(watchos, macos, visionos) __attribute__((swift_name("AVAudioSession.renderingCapabilitiesChangeNotification")));
/// The app's sound can be added to a call now, or no longer.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionMicrophoneInjectionCapabilitiesChangeNotification API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(tvos, watchos, macos) __attribute__((swift_name("AVAudioSession.microphoneInjectionCapabilitiesChangeNotification")));
/// The app was made silent, or no longer is.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionOutputMuteStateChangeNotification API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos) __attribute__((swift_name("AVAudioSession.outputMuteStateChangeNotification")));
/// Whether the app is silent, as a number.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionMuteStateKey API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos) __attribute__((swift_name("AVAudioSession.muteStateKey")));
/// The user seems to want to hear the app again.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionUserIntentToUnmuteOutputNotification API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos) __attribute__((swift_name("AVAudioSession.userIntentToUnmuteOutputNotification")));
/// The use of sound began.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionDidBecomeActiveNotification API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.didBecomeActiveNotification")));
/// The use of sound ended.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionDidBecomeInactiveNotification API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.didBecomeInactiveNotification")));
/// The app is told whether to go on.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionResumptionRecommendationNotification API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.resumptionRecommendationNotification")));
/// Whether sound can come from all around, as a number.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionSpatialAudioEnabledKey API_AVAILABLE(ios(15.0), watchos(8.0), tvos(15.0)) API_UNAVAILABLE(macos);
/// Whether the interruption begins or ends, as a number.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionInterruptionTypeKey API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_DEPRECATED("No longer supported.", visionos(1.0, 27.0)) API_UNAVAILABLE(macos);
/// What to do after the interruption, as a number.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionInterruptionOptionKey API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_DEPRECATED("No longer supported.", visionos(1.0, 27.0)) API_UNAVAILABLE(macos);
/// Why the app is interrupted, as a number.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionInterruptionReasonKey API_AVAILABLE(ios(14.5), watchos(7.3)) API_DEPRECATED("No longer supported.", visionos(1.0, 27.0)) API_UNAVAILABLE(macos);
/// Whether the app was interrupted because it had been suspended, as a number.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionInterruptionWasSuspendedKey API_DEPRECATED("No longer supported.", ios(10.3, 14.5), watchos(3.2, 7.3), tvos(10.3, 14.5));
/// Why the devices changed, as a number.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionRouteChangeReasonKey API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// The devices that were in use before.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionRouteChangePreviousRouteKey API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Whether the more important sound begins or ends, as a number.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionSilenceSecondaryAudioHintTypeKey API_AVAILABLE(ios(8.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// How sound is played now, as a number.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionRenderingModeNewRenderingModeKey API_AVAILABLE(ios(17.2), tvos(17.2)) API_UNAVAILABLE(watchos, macos, visionos);
/// Whether the app's sound can be added to a call, as a number.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionMicrophoneInjectionIsAvailableKey API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(tvos, watchos, macos);
/// How the use of sound ended.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionDeactivationContextKey API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.deactivationContextKey")));
/// What to do after an interruption.
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionResumptionContextKey API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.resumptionContextKey")));
/// The devices that can be recorded from changed.
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionAvailableInputsChangeNotification API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos) __attribute__((swift_name("AVAudioSession.availableInputsChangeNotification")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSessionActivationOptions : NSUInteger;
typedef enum AVAudioSessionActivationOptions AVAudioSessionActivationOptions;

/// How the use of sound begins.
enum AVAudioSessionActivationOptions : NSUInteger {
    /// Nothing special.
    AVAudioSessionActivationOptionNone = 0
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSessionDeactivationOptions : NSUInteger;
typedef enum AVAudioSessionDeactivationOptions AVAudioSessionDeactivationOptions;

/// How the use of sound ends.
enum AVAudioSessionDeactivationOptions : NSUInteger {
    /// Nothing special.
    AVAudioSessionDeactivationOptionNone = 0,
    /// Other apps are told that they can go on.
    AVAudioSessionDeactivationOptionNotifyOthersOnDeactivation API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) = 1 << 0
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionPortOverride : NSUInteger;
typedef enum AVAudioSessionPortOverride AVAudioSessionPortOverride;

/// Which speaker to use for now.
enum AVAudioSessionPortOverride : NSUInteger {
    /// The one that the category says.
    AVAudioSessionPortOverrideNone = 0,
    /// The device's loud speaker.
    AVAudioSessionPortOverrideSpeaker API_UNAVAILABLE(tvos, watchos, macos) = 'spkr'
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionRouteChangeReason : NSUInteger;
typedef enum AVAudioSessionRouteChangeReason AVAudioSessionRouteChangeReason;

/// Why the devices in use changed.
enum AVAudioSessionRouteChangeReason : NSUInteger {
    /// It isn't known.
    AVAudioSessionRouteChangeReasonUnknown = 0,
    /// There is a new device.
    AVAudioSessionRouteChangeReasonNewDeviceAvailable = 1,
    /// The device is gone.
    AVAudioSessionRouteChangeReasonOldDeviceUnavailable = 2,
    /// The category changed.
    AVAudioSessionRouteChangeReasonCategoryChange = 3,
    /// The app chose the speaker for now, or no longer.
    AVAudioSessionRouteChangeReasonOverride = 4,
    /// The device woke up.
    AVAudioSessionRouteChangeReasonWakeFromSleep = 6,
    /// No device does what the category needs.
    AVAudioSessionRouteChangeReasonNoSuitableRouteForCategory = 7,
    /// The devices are the same, and set up differently.
    AVAudioSessionRouteChangeReasonRouteConfigurationChange = 8
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSessionCategoryOptions : NSUInteger;
typedef enum AVAudioSessionCategoryOptions AVAudioSessionCategoryOptions;

/// More about how an app uses sound.
enum AVAudioSessionCategoryOptions : NSUInteger {
    /// Other apps can play at the same time.
    AVAudioSessionCategoryOptionMixWithOthers = 1,
    /// Other apps get quieter.
    AVAudioSessionCategoryOptionDuckOthers = 2,
    /// The old name of the next one.
    AVAudioSessionCategoryOptionAllowBluetooth API_DEPRECATED("No longer supported.", ios(1.0, 8.0), watchos(11.0, 11.0), tvos(17.0, 17.0), visionos(1.0, 1.0)) API_UNAVAILABLE(macos) = 4,
    /// Bluetooth headsets for calls can be used.
    AVAudioSessionCategoryOptionAllowBluetoothHFP API_AVAILABLE(ios(1.0), watchos(11.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos) = 4,
    /// Sound comes from the loud speaker, not the one at the ear.
    AVAudioSessionCategoryOptionDefaultToSpeaker API_UNAVAILABLE(tvos, watchos, macos) = 8,
    /// Apps that speak stop, and others can play at the same time.
    AVAudioSessionCategoryOptionInterruptSpokenAudioAndMixWithOthers API_AVAILABLE(ios(9.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos) = 17,
    /// Bluetooth devices for music can be used.
    AVAudioSessionCategoryOptionAllowBluetoothA2DP API_AVAILABLE(ios(10.0), watchos(3.0), tvos(10.0)) API_UNAVAILABLE(macos) = 32,
    /// Devices on the network can be used.
    AVAudioSessionCategoryOptionAllowAirPlay API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(watchos, macos) = 64,
    /// The app goes on when the microphone is turned off.
    AVAudioSessionCategoryOptionOverrideMutedMicrophoneInterruption API_AVAILABLE(ios(14.5), watchos(7.3)) API_UNAVAILABLE(tvos, macos) = 128,
    /// Somebody who is further away is recorded.
    AVAudioSessionCategoryOptionFarFieldInput API_AVAILABLE(ios(26.2)) API_UNAVAILABLE(watchos, tvos, macos, visionos) = 1 << 18,
    /// Bluetooth microphones record in a higher quality.
    AVAudioSessionCategoryOptionBluetoothHighQualityRecording API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst, visionos, macos) = 1 << 19
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionInterruptionType : NSUInteger;
typedef enum AVAudioSessionInterruptionType AVAudioSessionInterruptionType;

/// Whether an interruption begins or ends.
enum API_DEPRECATED("No longer supported.", ios(6.0, 27.0), watchos(2.0, 27.0), tvos(9.0, 27.0), visionos(1.0, 27.0)) AVAudioSessionInterruptionType : NSUInteger {
    /// It begins.
    AVAudioSessionInterruptionTypeBegan = 1,
    /// It ends.
    AVAudioSessionInterruptionTypeEnded = 0
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSessionInterruptionOptions : NSUInteger;
typedef enum AVAudioSessionInterruptionOptions AVAudioSessionInterruptionOptions;

/// What to do after an interruption.
enum API_DEPRECATED("No longer supported.", ios(6.0, 27.0), watchos(2.0, 27.0), tvos(9.0, 27.0), visionos(1.0, 27.0)) AVAudioSessionInterruptionOptions : NSUInteger {
    /// The app should go on.
    AVAudioSessionInterruptionOptionShouldResume = 1
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionInterruptionReason : NSUInteger;
typedef enum AVAudioSessionInterruptionReason AVAudioSessionInterruptionReason;

/// Why an app is interrupted.
enum __attribute__((swift_name("AVAudioSession.InterruptionReason"))) AVAudioSessionInterruptionReason : NSUInteger {
    /// Another app uses sound.
    AVAudioSessionInterruptionReasonDefault = 0,
    /// The app had been suspended.
    AVAudioSessionInterruptionReasonAppWasSuspended API_DEPRECATED("No longer supported.", ios(14.5, 16.0)) = 1,
    /// The microphone was turned off.
    AVAudioSessionInterruptionReasonBuiltInMicMuted = 2,
    /// The device is gone.
    AVAudioSessionInterruptionReasonRouteDisconnected API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0)) API_UNAVAILABLE(macos) = 4
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionDeactivationSource : NSInteger;
typedef enum AVAudioSessionDeactivationSource AVAudioSessionDeactivationSource;

/// Who ended the use of sound.
enum __attribute__((swift_name("AVAudioSession.DeactivationSource"))) API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) AVAudioSessionDeactivationSource : NSInteger {
    /// The app itself.
    AVAudioSessionDeactivationSourceApp = 1,
    /// The system.
    AVAudioSessionDeactivationSourceSystem = 2
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionResumptionRecommendation : NSInteger;
typedef enum AVAudioSessionResumptionRecommendation AVAudioSessionResumptionRecommendation;

/// Whether to go on after an interruption.
enum __attribute__((swift_name("AVAudioSession.ResumptionRecommendation"))) API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) AVAudioSessionResumptionRecommendation : NSInteger {
    /// The app should wait for the user.
    AVAudioSessionResumptionRecommendationShouldNotResume = 0,
    /// The app should go on.
    AVAudioSessionResumptionRecommendationShouldResume = 1
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSessionSetActiveOptions : NSUInteger;
typedef enum AVAudioSessionSetActiveOptions AVAudioSessionSetActiveOptions;

/// How the use of sound begins or ends.
enum AVAudioSessionSetActiveOptions : NSUInteger {
    /// Other apps are told that they can go on.
    AVAudioSessionSetActiveOptionNotifyOthersOnDeactivation = 1
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionSilenceSecondaryAudioHintType : NSUInteger;
typedef enum AVAudioSessionSilenceSecondaryAudioHintType AVAudioSessionSilenceSecondaryAudioHintType;

/// Whether more important sound of another app begins or ends.
enum AVAudioSessionSilenceSecondaryAudioHintType : NSUInteger {
    /// It begins.
    AVAudioSessionSilenceSecondaryAudioHintTypeBegin = 1,
    /// It ends.
    AVAudioSessionSilenceSecondaryAudioHintTypeEnd = 0
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionIOType : NSUInteger;
typedef enum AVAudioSessionIOType AVAudioSessionIOType;

/// Whether recording and playing run on one clock.
enum AVAudioSessionIOType : NSUInteger {
    /// They may not.
    AVAudioSessionIOTypeNotSpecified = 0,
    /// They do.
    AVAudioSessionIOTypeAggregated = 1
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionRouteSharingPolicy : NSUInteger;
typedef enum AVAudioSessionRouteSharingPolicy AVAudioSessionRouteSharingPolicy;

/// Which devices an app shares with others.
enum AVAudioSessionRouteSharingPolicy : NSUInteger {
    /// Those of ordinary sound.
    AVAudioSessionRouteSharingPolicyDefault = 0,
    /// Those that music and podcasts are played on.
    AVAudioSessionRouteSharingPolicyLongFormAudio = 1,
    /// The old name of the one before.
    AVAudioSessionRouteSharingPolicyLongForm API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0), tvos(11.0, 13.0)) API_UNAVAILABLE(macos) = AVAudioSessionRouteSharingPolicyLongFormAudio,
    /// The app chooses its devices by itself.
    AVAudioSessionRouteSharingPolicyIndependent = 2,
    /// Those that movies are played on.
    AVAudioSessionRouteSharingPolicyLongFormVideo API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos, macos) = 3
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionPromptStyle : NSUInteger;
typedef enum AVAudioSessionPromptStyle AVAudioSessionPromptStyle;

/// How long spoken directions should be.
enum AVAudioSessionPromptStyle : NSUInteger {
    /// There should be none.
    AVAudioSessionPromptStyleNone = 'none',
    /// They should be short, or only a tone.
    AVAudioSessionPromptStyleShort = 'shrt',
    /// They can be as long as they are.
    AVAudioSessionPromptStyleNormal = 'nrml'
};
enum __attribute__((enum_extensibility(open))) AVAudioStereoOrientation : NSInteger;
typedef enum AVAudioStereoOrientation AVAudioStereoOrientation;

/// How a device is held while it records in stereo.
enum __attribute__((swift_name("AVAudioSession.StereoOrientation"))) AVAudioStereoOrientation : NSInteger {
    /// It isn't said.
    AVAudioStereoOrientationNone = 0,
    /// Upright.
    AVAudioStereoOrientationPortrait = 1,
    /// Upright, with the top down.
    AVAudioStereoOrientationPortraitUpsideDown = 2,
    /// On its side, with the charging port on the right.
    AVAudioStereoOrientationLandscapeRight = 3,
    /// On its side, with the charging port on the left.
    AVAudioStereoOrientationLandscapeLeft = 4
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionRecordPermission : NSUInteger;
typedef enum AVAudioSessionRecordPermission AVAudioSessionRecordPermission;

/// Whether an app may record.
enum AVAudioSessionRecordPermission : NSUInteger {
    /// The user hasn't been asked.
    AVAudioSessionRecordPermissionUndetermined API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(4.0, 10.0)) API_UNAVAILABLE(macos, tvos) = 'undt',
    /// It may not.
    AVAudioSessionRecordPermissionDenied API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(4.0, 10.0)) API_UNAVAILABLE(macos, tvos) = 'deny',
    /// It may.
    AVAudioSessionRecordPermissionGranted API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(4.0, 10.0)) API_UNAVAILABLE(macos, tvos) = 'grnt'
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionRenderingMode : NSInteger;
typedef enum AVAudioSessionRenderingMode AVAudioSessionRenderingMode;

/// How sound with more channels is played.
enum __attribute__((swift_name("AVAudioSession.RenderingMode"))) AVAudioSessionRenderingMode : NSInteger {
    /// Nothing is played.
    AVAudioSessionRenderingModeNotApplicable = 0,
    /// With one or two channels.
    AVAudioSessionRenderingModeMonoStereo = 1,
    /// With more channels.
    AVAudioSessionRenderingModeSurround = 2,
    /// So that it comes from all around.
    AVAudioSessionRenderingModeSpatialAudio = 3,
    /// As Dolby Audio.
    AVAudioSessionRenderingModeDolbyAudio = 4,
    /// As Dolby Atmos.
    AVAudioSessionRenderingModeDolbyAtmos = 5
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionMicrophoneInjectionMode : NSInteger;
typedef enum AVAudioSessionMicrophoneInjectionMode AVAudioSessionMicrophoneInjectionMode;

/// Whether an app's sound is added to a call.
enum __attribute__((swift_name("AVAudioSession.MicrophoneInjectionMode"))) AVAudioSessionMicrophoneInjectionMode : NSInteger {
    /// It isn't.
    AVAudioSessionMicrophoneInjectionModeNone = 0,
    /// Speech is.
    AVAudioSessionMicrophoneInjectionModeSpokenAudio = 1
};

#ifdef __cplusplus
}
#endif
