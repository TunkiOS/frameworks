#pragma once
#include <os/availability.h>
#import <CoreAudioTypes/CoreAudioTypes.h>
#import <Foundation/Foundation.h>
#import <os/base.h>

typedef NSString *AVAudioSessionPort __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortContinuityMicrophone API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortLineIn API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBuiltInMic API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortHeadsetMic API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortLineOut API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortHeadphones API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBluetoothA2DP API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBuiltInReceiver API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBuiltInSpeaker API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortHDMI API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortAirPlay API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBluetoothLE API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortBluetoothHFP API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortUSBAudio API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortCarAudio API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortVirtual API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortPCI API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortFireWire API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortDisplayPort API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortAVB API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortThunderbolt API_AVAILABLE(ios(14.0), watchos(7.0), tvos(14.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionPort AVAudioSessionPortMediaDeviceExtension API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos);
typedef NSString *AVAudioSessionCategory __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryAmbient API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategorySoloAmbient API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryPlayback API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryRecord API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryPlayAndRecord API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryAudioProcessing API_DEPRECATED("No longer supported.", ios(3.0, 10.0)) API_UNAVAILABLE(watchos, tvos, macos);
__attribute__((visibility("default"))) extern const AVAudioSessionCategory AVAudioSessionCategoryMultiRoute API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
typedef NSString *AVAudioSessionMode __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeDefault API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeVoiceChat API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeGameChat API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeVideoRecording API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeMeasurement API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeMoviePlayback API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeVideoChat API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeSpokenAudio API_AVAILABLE(ios(9.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeVoicePrompt API_AVAILABLE(ios(12.0), watchos(5.0), tvos(12.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeShortFormVideo API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos);
__attribute__((visibility("default"))) extern const AVAudioSessionMode AVAudioSessionModeDualRoute API_AVAILABLE(ios(26.2)) API_UNAVAILABLE(watchos, tvos, visionos, macos);
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionInterruptionNotification API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_DEPRECATED("No longer supported.", visionos(1.0, 27.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionRouteChangeNotification API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionMediaServicesWereLostNotification API_AVAILABLE(ios(7.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionMediaServicesWereResetNotification API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionSilenceSecondaryAudioHintNotification API_AVAILABLE(ios(8.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionSpatialPlaybackCapabilitiesChangedNotification API_AVAILABLE(ios(15.0), watchos(8.0), tvos(15.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.spatialPlaybackCapabilitiesChangedNotification")));
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionRenderingModeChangeNotification API_AVAILABLE(ios(17.2), tvos(17.2)) API_UNAVAILABLE(watchos, macos, visionos) __attribute__((swift_name("AVAudioSession.renderingModeChangeNotification")));
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionRenderingCapabilitiesChangeNotification API_AVAILABLE(ios(17.2), tvos(17.2)) API_UNAVAILABLE(watchos, macos, visionos) __attribute__((swift_name("AVAudioSession.renderingCapabilitiesChangeNotification")));
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionMicrophoneInjectionCapabilitiesChangeNotification API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(tvos, watchos, macos) __attribute__((swift_name("AVAudioSession.microphoneInjectionCapabilitiesChangeNotification")));
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionOutputMuteStateChangeNotification API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos) __attribute__((swift_name("AVAudioSession.outputMuteStateChangeNotification")));
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionMuteStateKey API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos) __attribute__((swift_name("AVAudioSession.muteStateKey")));
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionUserIntentToUnmuteOutputNotification API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos) __attribute__((swift_name("AVAudioSession.userIntentToUnmuteOutputNotification")));
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionDidBecomeActiveNotification API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.didBecomeActiveNotification")));
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionDidBecomeInactiveNotification API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.didBecomeInactiveNotification")));
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionResumptionRecommendationNotification API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.resumptionRecommendationNotification")));
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionSpatialAudioEnabledKey API_AVAILABLE(ios(15.0), watchos(8.0), tvos(15.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionInterruptionTypeKey API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_DEPRECATED("No longer supported.", visionos(1.0, 27.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionInterruptionOptionKey API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_DEPRECATED("No longer supported.", visionos(1.0, 27.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionInterruptionReasonKey API_AVAILABLE(ios(14.5), watchos(7.3)) API_DEPRECATED("No longer supported.", visionos(1.0, 27.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionInterruptionWasSuspendedKey API_DEPRECATED("No longer supported.", ios(10.3, 14.5), watchos(3.2, 7.3), tvos(10.3, 14.5));
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionRouteChangeReasonKey API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionRouteChangePreviousRouteKey API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionSilenceSecondaryAudioHintTypeKey API_AVAILABLE(ios(8.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionRenderingModeNewRenderingModeKey API_AVAILABLE(ios(17.2), tvos(17.2)) API_UNAVAILABLE(watchos, macos, visionos);
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionMicrophoneInjectionIsAvailableKey API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(tvos, watchos, macos);
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionDeactivationContextKey API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.deactivationContextKey")));
__attribute__((visibility("default"))) extern NSString *const AVAudioSessionResumptionContextKey API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.resumptionContextKey")));
__attribute__((visibility("default"))) extern const NSNotificationName AVAudioSessionAvailableInputsChangeNotification API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos) __attribute__((swift_name("AVAudioSession.availableInputsChangeNotification")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSessionActivationOptions : NSUInteger;
typedef enum AVAudioSessionActivationOptions AVAudioSessionActivationOptions;

enum AVAudioSessionActivationOptions : NSUInteger {
    AVAudioSessionActivationOptionNone = 0
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSessionDeactivationOptions : NSUInteger;
typedef enum AVAudioSessionDeactivationOptions AVAudioSessionDeactivationOptions;

enum AVAudioSessionDeactivationOptions : NSUInteger {
    AVAudioSessionDeactivationOptionNone = 0,
    AVAudioSessionDeactivationOptionNotifyOthersOnDeactivation API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) = 1 << 0
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionPortOverride : NSUInteger;
typedef enum AVAudioSessionPortOverride AVAudioSessionPortOverride;

enum AVAudioSessionPortOverride : NSUInteger {
    AVAudioSessionPortOverrideNone = 0,
    AVAudioSessionPortOverrideSpeaker API_UNAVAILABLE(tvos, watchos, macos) = 'spkr'
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionRouteChangeReason : NSUInteger;
typedef enum AVAudioSessionRouteChangeReason AVAudioSessionRouteChangeReason;

enum AVAudioSessionRouteChangeReason : NSUInteger {
    AVAudioSessionRouteChangeReasonUnknown = 0,
    AVAudioSessionRouteChangeReasonNewDeviceAvailable = 1,
    AVAudioSessionRouteChangeReasonOldDeviceUnavailable = 2,
    AVAudioSessionRouteChangeReasonCategoryChange = 3,
    AVAudioSessionRouteChangeReasonOverride = 4,
    AVAudioSessionRouteChangeReasonWakeFromSleep = 6,
    AVAudioSessionRouteChangeReasonNoSuitableRouteForCategory = 7,
    AVAudioSessionRouteChangeReasonRouteConfigurationChange = 8
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSessionCategoryOptions : NSUInteger;
typedef enum AVAudioSessionCategoryOptions AVAudioSessionCategoryOptions;

enum AVAudioSessionCategoryOptions : NSUInteger {
    AVAudioSessionCategoryOptionMixWithOthers = 1,
    AVAudioSessionCategoryOptionDuckOthers = 2,
    AVAudioSessionCategoryOptionAllowBluetooth API_DEPRECATED("No longer supported.", ios(1.0, 8.0), watchos(11.0, 11.0), tvos(17.0, 17.0), visionos(1.0, 1.0)) API_UNAVAILABLE(macos) = 4,
    AVAudioSessionCategoryOptionAllowBluetoothHFP API_AVAILABLE(ios(1.0), watchos(11.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(macos) = 4,
    AVAudioSessionCategoryOptionDefaultToSpeaker API_UNAVAILABLE(tvos, watchos, macos) = 8,
    AVAudioSessionCategoryOptionInterruptSpokenAudioAndMixWithOthers API_AVAILABLE(ios(9.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos) = 17,
    AVAudioSessionCategoryOptionAllowBluetoothA2DP API_AVAILABLE(ios(10.0), watchos(3.0), tvos(10.0)) API_UNAVAILABLE(macos) = 32,
    AVAudioSessionCategoryOptionAllowAirPlay API_AVAILABLE(ios(10.0), tvos(10.0)) API_UNAVAILABLE(watchos, macos) = 64,
    AVAudioSessionCategoryOptionOverrideMutedMicrophoneInterruption API_AVAILABLE(ios(14.5), watchos(7.3)) API_UNAVAILABLE(tvos, macos) = 128,
    AVAudioSessionCategoryOptionFarFieldInput API_AVAILABLE(ios(26.2)) API_UNAVAILABLE(watchos, tvos, macos, visionos) = 1 << 18,
    AVAudioSessionCategoryOptionBluetoothHighQualityRecording API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst, visionos, macos) = 1 << 19
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionInterruptionType : NSUInteger;
typedef enum AVAudioSessionInterruptionType AVAudioSessionInterruptionType;

enum API_DEPRECATED("No longer supported.", ios(6.0, 27.0), watchos(2.0, 27.0), tvos(9.0, 27.0), visionos(1.0, 27.0)) AVAudioSessionInterruptionType : NSUInteger {
    AVAudioSessionInterruptionTypeBegan = 1,
    AVAudioSessionInterruptionTypeEnded = 0
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSessionInterruptionOptions : NSUInteger;
typedef enum AVAudioSessionInterruptionOptions AVAudioSessionInterruptionOptions;

enum API_DEPRECATED("No longer supported.", ios(6.0, 27.0), watchos(2.0, 27.0), tvos(9.0, 27.0), visionos(1.0, 27.0)) AVAudioSessionInterruptionOptions : NSUInteger {
    AVAudioSessionInterruptionOptionShouldResume = 1
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionInterruptionReason : NSUInteger;
typedef enum AVAudioSessionInterruptionReason AVAudioSessionInterruptionReason;

enum __attribute__((swift_name("AVAudioSession.InterruptionReason"))) AVAudioSessionInterruptionReason : NSUInteger {
    AVAudioSessionInterruptionReasonDefault = 0,
    AVAudioSessionInterruptionReasonAppWasSuspended API_DEPRECATED("No longer supported.", ios(14.5, 16.0)) = 1,
    AVAudioSessionInterruptionReasonBuiltInMicMuted = 2,
    AVAudioSessionInterruptionReasonRouteDisconnected API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0)) API_UNAVAILABLE(macos) = 4
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionDeactivationSource : NSInteger;
typedef enum AVAudioSessionDeactivationSource AVAudioSessionDeactivationSource;

enum __attribute__((swift_name("AVAudioSession.DeactivationSource"))) API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) AVAudioSessionDeactivationSource : NSInteger {
    AVAudioSessionDeactivationSourceApp = 1,
    AVAudioSessionDeactivationSourceSystem = 2
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionResumptionRecommendation : NSInteger;
typedef enum AVAudioSessionResumptionRecommendation AVAudioSessionResumptionRecommendation;

enum __attribute__((swift_name("AVAudioSession.ResumptionRecommendation"))) API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) AVAudioSessionResumptionRecommendation : NSInteger {
    AVAudioSessionResumptionRecommendationShouldNotResume = 0,
    AVAudioSessionResumptionRecommendationShouldResume = 1
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSessionSetActiveOptions : NSUInteger;
typedef enum AVAudioSessionSetActiveOptions AVAudioSessionSetActiveOptions;

enum AVAudioSessionSetActiveOptions : NSUInteger {
    AVAudioSessionSetActiveOptionNotifyOthersOnDeactivation = 1
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionSilenceSecondaryAudioHintType : NSUInteger;
typedef enum AVAudioSessionSilenceSecondaryAudioHintType AVAudioSessionSilenceSecondaryAudioHintType;

enum AVAudioSessionSilenceSecondaryAudioHintType : NSUInteger {
    AVAudioSessionSilenceSecondaryAudioHintTypeBegin = 1,
    AVAudioSessionSilenceSecondaryAudioHintTypeEnd = 0
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionIOType : NSUInteger;
typedef enum AVAudioSessionIOType AVAudioSessionIOType;

enum AVAudioSessionIOType : NSUInteger {
    AVAudioSessionIOTypeNotSpecified = 0,
    AVAudioSessionIOTypeAggregated = 1
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionRouteSharingPolicy : NSUInteger;
typedef enum AVAudioSessionRouteSharingPolicy AVAudioSessionRouteSharingPolicy;

enum AVAudioSessionRouteSharingPolicy : NSUInteger {
    AVAudioSessionRouteSharingPolicyDefault = 0,
    AVAudioSessionRouteSharingPolicyLongFormAudio = 1,
    AVAudioSessionRouteSharingPolicyLongForm API_DEPRECATED("No longer supported.", ios(11.0, 13.0), watchos(4.0, 6.0), tvos(11.0, 13.0)) API_UNAVAILABLE(macos) = AVAudioSessionRouteSharingPolicyLongFormAudio,
    AVAudioSessionRouteSharingPolicyIndependent = 2,
    AVAudioSessionRouteSharingPolicyLongFormVideo API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos, tvos, macos) = 3
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionPromptStyle : NSUInteger;
typedef enum AVAudioSessionPromptStyle AVAudioSessionPromptStyle;

enum AVAudioSessionPromptStyle : NSUInteger {
    AVAudioSessionPromptStyleNone = 'none',
    AVAudioSessionPromptStyleShort = 'shrt',
    AVAudioSessionPromptStyleNormal = 'nrml'
};
enum __attribute__((enum_extensibility(open))) AVAudioStereoOrientation : NSInteger;
typedef enum AVAudioStereoOrientation AVAudioStereoOrientation;

enum __attribute__((swift_name("AVAudioSession.StereoOrientation"))) AVAudioStereoOrientation : NSInteger {
    AVAudioStereoOrientationNone = 0,
    AVAudioStereoOrientationPortrait = 1,
    AVAudioStereoOrientationPortraitUpsideDown = 2,
    AVAudioStereoOrientationLandscapeRight = 3,
    AVAudioStereoOrientationLandscapeLeft = 4
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionRecordPermission : NSUInteger;
typedef enum AVAudioSessionRecordPermission AVAudioSessionRecordPermission;

enum AVAudioSessionRecordPermission : NSUInteger {
    AVAudioSessionRecordPermissionUndetermined API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(4.0, 10.0)) API_UNAVAILABLE(macos, tvos) = 'undt',
    AVAudioSessionRecordPermissionDenied API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(4.0, 10.0)) API_UNAVAILABLE(macos, tvos) = 'deny',
    AVAudioSessionRecordPermissionGranted API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(4.0, 10.0)) API_UNAVAILABLE(macos, tvos) = 'grnt'
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionRenderingMode : NSInteger;
typedef enum AVAudioSessionRenderingMode AVAudioSessionRenderingMode;

enum __attribute__((swift_name("AVAudioSession.RenderingMode"))) AVAudioSessionRenderingMode : NSInteger {
    AVAudioSessionRenderingModeNotApplicable = 0,
    AVAudioSessionRenderingModeMonoStereo = 1,
    AVAudioSessionRenderingModeSurround = 2,
    AVAudioSessionRenderingModeSpatialAudio = 3,
    AVAudioSessionRenderingModeDolbyAudio = 4,
    AVAudioSessionRenderingModeDolbyAtmos = 5
};
enum __attribute__((enum_extensibility(open))) AVAudioSessionMicrophoneInjectionMode : NSInteger;
typedef enum AVAudioSessionMicrophoneInjectionMode AVAudioSessionMicrophoneInjectionMode;

enum __attribute__((swift_name("AVAudioSession.MicrophoneInjectionMode"))) AVAudioSessionMicrophoneInjectionMode : NSInteger {
    AVAudioSessionMicrophoneInjectionModeNone = 0,
    AVAudioSessionMicrophoneInjectionModeSpokenAudio = 1
};

#ifdef __cplusplus
}
#endif
