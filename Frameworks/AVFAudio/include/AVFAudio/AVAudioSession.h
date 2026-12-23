#pragma once
#include <os/availability.h>
#import <os/availability.h>
#import <AVFAudio/AVAudioSessionRoute.h>
#import <AVFAudio/AVAudioSessionTypes.h>
#import <CoreAudioTypes/AudioSessionTypes.h>

@class NSError;
@class NSString;
@class NSNumber;
@class AVAudioChannelLayout;
@class AVAudioSessionInterruptionContext;
@class AVAudioSessionDeactivationContext;
@class AVAudioSessionResumptionContext;

#ifdef __cplusplus
extern "C" {
#endif

/// How an app uses sound, and what the device does for that. Here there is no system service that shares the devices among apps: the settings are kept and checked.
API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos)
@interface AVAudioSession : NSObject {
@private
    void *_impl;
}
/// The app's session.
+ (nonnull AVAudioSession *)sharedInstance API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// The categories that can be set.
@property (nonnull, readonly, nonatomic) NSArray<AVAudioSessionCategory> *availableCategories API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Sets what the app uses sound for.
- (BOOL)setCategory:(nonnull AVAudioSessionCategory)category error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Sets what the app uses sound for, with options.
- (BOOL)setCategory:(nonnull AVAudioSessionCategory)category withOptions:(AVAudioSessionCategoryOptions)options error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Sets what the app uses sound for, more closely, with options.
- (BOOL)setCategory:(nonnull AVAudioSessionCategory)category mode:(nonnull AVAudioSessionMode)mode options:(AVAudioSessionCategoryOptions)options error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(10.0), watchos(3.0), tvos(10.0)) API_UNAVAILABLE(macos);
/// Sets what the app uses sound for, more closely, with options and which devices it shares with other apps.
- (BOOL)setCategory:(nonnull AVAudioSessionCategory)category mode:(nonnull AVAudioSessionMode)mode routeSharingPolicy:(AVAudioSessionRouteSharingPolicy)policy options:(AVAudioSessionCategoryOptions)options error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(11.0), tvos(11.0), watchos(5.0)) API_UNAVAILABLE(macos);
/// What the app uses sound for. It is `AVAudioSessionCategorySoloAmbient` at first.
@property (readonly) AVAudioSessionCategory category API_AVAILABLE(ios(3.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The options of the category.
@property (readonly) AVAudioSessionCategoryOptions categoryOptions API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Which devices the app shares with other apps.
@property (readonly) AVAudioSessionRouteSharingPolicy routeSharingPolicy API_AVAILABLE(ios(11.0), tvos(11.0), watchos(5.0)) API_UNAVAILABLE(macos);
/// The modes that can be set with the category.
@property (nonnull, readonly) NSArray<AVAudioSessionMode> *availableModes API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Sets what the app does with sound more closely than the category does.
- (BOOL)setMode:(nonnull AVAudioSessionMode)mode error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// What the app does with sound more closely than the category says.
@property (readonly) AVAudioSessionMode mode API_AVAILABLE(ios(5.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Sets whether the device may make sounds and shake while the app records.
- (BOOL)setAllowHapticsAndSystemSoundsDuringRecording:(BOOL)inValue error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(13.0), watchos(6.0), tvos(13.0)) API_UNAVAILABLE(macos);
/// Whether the device may make sounds and shake while the app records.
@property (readonly) BOOL allowHapticsAndSystemSoundsDuringRecording API_AVAILABLE(ios(13.0), tvos(13.0), watchos(6.0)) API_UNAVAILABLE(macos);
/// Whether the user lets the app record.
@property (readonly) AVAudioSessionRecordPermission recordPermission API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(4.0, 10.0)) API_UNAVAILABLE(macos, tvos);
/// Asks the user whether the app may record, and gives a block the answer.
- (void)requestRecordPermission:(nonnull void (^)(BOOL))response API_DEPRECATED("No longer supported.", ios(7.0, 17.0), watchos(4.0, 10.0)) API_UNAVAILABLE(macos, tvos);
/// Plays through the speaker for now, whatever the category says.
- (BOOL)overrideOutputAudioPort:(AVAudioSessionPortOverride)portOverride error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Sets which device to record from, or nil for the system's choice.
- (BOOL)setPreferredInput:(nullable AVAudioSessionPortDescription *)inPort error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
/// The device to record from that the app chose.
@property (readonly, nullable) AVAudioSessionPortDescription *preferredInput API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// Sets whether a call that comes in should leave the app's sound alone until the user answers.
- (BOOL)setPrefersNoInterruptionsFromSystemAlerts:(BOOL)inValue error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(14.5), watchos(7.3), tvos(14.5)) API_UNAVAILABLE(macos);
/// Whether a call that comes in should leave the app's sound alone.
@property (readonly, nonatomic) BOOL prefersNoInterruptionsFromSystemAlerts API_AVAILABLE(ios(14.5), tvos(14.5), watchos(7.3)) API_UNAVAILABLE(macos);
/// How sound with more channels is played now.
@property (readonly) AVAudioSessionRenderingMode renderingMode API_AVAILABLE(ios(17.2), tvos(17.2)) API_UNAVAILABLE(macos, watchos, visionos);
/// Sets whether to record without the sound that the device plays.
- (BOOL)setPrefersEchoCancelledInput:(BOOL)value error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
/// Whether the app wants to record without the sound that the device plays.
@property (readonly, nonatomic) BOOL prefersEchoCancelledInput API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
/// Whether it records without the sound that the device plays.
@property (readonly, nonatomic) BOOL isEchoCancelledInputEnabled API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
/// Whether the device can do that.
@property (readonly, nonatomic) BOOL isEchoCancelledInputAvailable API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macos, tvos, watchos);
/// Sets whether the app is silent.
- (BOOL)setOutputMuted:(BOOL)muted error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos);
/// Whether the app is silent.
@property (readonly, getter=isOutputMuted) BOOL outputMuted API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@end

/// Beginning and ending the use of sound.
@interface AVAudioSession(Activation)
/// Begins or ends the use of sound.
- (BOOL)setActive:(BOOL)active error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Begins or ends the use of sound, with options.
- (BOOL)setActive:(BOOL)active withOptions:(AVAudioSessionSetActiveOptions)options error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
/// Begins the use of sound, and tells a block when that is done.
- (void)activateWithOptions:(AVAudioSessionActivationOptions)options completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler API_AVAILABLE(ios(27.0), watchos(5.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos);
/// Ends the use of sound, and tells a block when that is done.
- (void)deactivateWithOptions:(AVAudioSessionDeactivationOptions)options completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos);
@end

/// What the app wants of the devices, and what they do.
@interface AVAudioSession(AVAudioSessionHardwareConfiguration)
/// Sets how many samples a second the app wants.
- (BOOL)setPreferredSampleRate:(double)sampleRate error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
/// How many samples a second the app wants, or 0 if it hasn't said.
@property (readonly) double preferredSampleRate API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// Sets how much sound, in seconds, the app wants to handle at a time.
- (BOOL)setPreferredIOBufferDuration:(NSTimeInterval)duration error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(3.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
/// How much sound, in seconds, the app wants to handle at a time, or 0 if it hasn't said.
@property (readonly) NSTimeInterval preferredIOBufferDuration API_AVAILABLE(ios(3.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// Sets how many channels the app wants to record.
- (BOOL)setPreferredInputNumberOfChannels:(NSInteger)count error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
/// How many channels the app wants to record.
@property (readonly) NSInteger preferredInputNumberOfChannels API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// Sets how many channels the app wants to play.
- (BOOL)setPreferredOutputNumberOfChannels:(NSInteger)count error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
/// How many channels the app wants to play.
@property (readonly) NSInteger preferredOutputNumberOfChannels API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// Sets how the device is held, for recording in stereo.
- (BOOL)setPreferredInputOrientation:(AVAudioStereoOrientation)orientation error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos, macos);
/// How the app said the device is held.
@property (readonly) AVAudioStereoOrientation preferredInputOrientation API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// How the device is held as far as recording in stereo goes.
@property (readonly) AVAudioStereoOrientation inputOrientation API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The most channels that the current devices record.
@property (readonly) NSInteger maximumInputNumberOfChannels API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The most channels that the current devices play.
@property (readonly) NSInteger maximumOutputNumberOfChannels API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Sets how loud recordings are, from 0 to 1.
- (BOOL)setInputGain:(float)gain error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
/// How loud recordings are, from 0 to 1.
@property (readonly) float inputGain API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// Whether that can be set.
@property (readonly, getter=isInputGainSettable) BOOL inputGainSettable API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
/// Whether there is something to record from.
@property (readonly, getter=isInputAvailable) BOOL inputAvailable API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The microphones, or the like, of the device that is recorded from.
@property (readonly, nullable) NSArray<AVAudioSessionDataSourceDescription *> *inputDataSources API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The one that is used.
@property (readonly, nullable) AVAudioSessionDataSourceDescription *inputDataSource API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Chooses one, or nil for the system's choice.
- (BOOL)setInputDataSource:(nullable AVAudioSessionDataSourceDescription *)dataSource error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
/// The speakers, or the like, of the device that plays.
@property (readonly, nullable) NSArray<AVAudioSessionDataSourceDescription *> *outputDataSources API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The one that is used.
@property (readonly, nullable) AVAudioSessionDataSourceDescription *outputDataSource API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Chooses one, or nil for the system's choice.
- (BOOL)setOutputDataSource:(nullable AVAudioSessionDataSourceDescription *)dataSource error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
/// How many samples a second there are now.
@property (readonly) double sampleRate API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// How many channels are recorded now.
@property (readonly) NSInteger inputNumberOfChannels API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// How many channels are played now.
@property (readonly) NSInteger outputNumberOfChannels API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// How many seconds late recorded sound is.
@property (readonly) NSTimeInterval inputLatency API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// How many seconds late played sound is.
@property (readonly) NSTimeInterval outputLatency API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// How much sound, in seconds, is handled at a time.
@property (readonly) NSTimeInterval IOBufferDuration API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The arrangements of speakers that the current devices have.
@property (readonly) NSArray<AVAudioChannelLayout *> * _Nonnull supportedOutputChannelLayouts API_AVAILABLE(ios(17.2), tvos(17.2)) API_UNAVAILABLE(macos, watchos, visionos);
@end

/// What other apps and the user do.
@interface AVAudioSession(Observation)
/// Whether another app plays sound.
@property (readonly, getter=isOtherAudioPlaying) BOOL otherAudioPlaying API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Whether an app should leave out sound that isn't important, as another one plays.
@property (readonly) BOOL secondaryAudioShouldBeSilencedHint API_AVAILABLE(ios(8.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The volume that the user has set, from 0 to 1.
@property (readonly) float outputVolume API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// How long spoken directions should be.
@property (readonly) AVAudioSessionPromptStyle promptStyle API_AVAILABLE(ios(13.0), tvos(13.0), watchos(6.0)) API_UNAVAILABLE(macos);
@end

/// Which devices are used.
@interface AVAudioSession(RoutingConfiguration)
/// The devices that can be recorded from with the category.
@property (readonly, nullable) NSArray<AVAudioSessionPortDescription *> *availableInputs API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// The devices in use.
@property (nonnull, readonly) AVAudioSessionRouteDescription *currentRoute API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
/// Sets whether recording and playing should run on one clock.
- (BOOL)setAggregatedIOPreference:(AVAudioSessionIOType)inIOType error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(tvos, watchos, macos);
/// Sets whether the app plays sound with more than two channels.
- (BOOL)setSupportsMultichannelContent:(BOOL)inValue error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(15.0), watchos(8.0), tvos(15.0)) API_UNAVAILABLE(macos);
/// Whether the app plays sound with more than two channels.
@property (readonly) BOOL supportsMultichannelContent API_AVAILABLE(ios(15.0), tvos(15.0), watchos(8.0)) API_UNAVAILABLE(macos);
/// Sets whether to interrupt the app when the device that it plays through goes away.
- (BOOL)setPrefersInterruptionOnRouteDisconnect:(BOOL)inValue error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0)) API_UNAVAILABLE(macos);
/// Whether to interrupt the app when the device that it plays through goes away.
@property (readonly) BOOL prefersInterruptionOnRouteDisconnect API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
@end

/// Adding the app's sound to what others record.
@interface AVAudioSession(MicrophoneInjection)
/// Sets whether the app's sound is added to a call's microphone.
- (BOOL)setPreferredMicrophoneInjectionMode:(AVAudioSessionMicrophoneInjectionMode)inValue error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(tvos, watchos, macos);
/// Whether the app's sound is added to a call's microphone.
@property (readonly) AVAudioSessionMicrophoneInjectionMode preferredMicrophoneInjectionMode API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(macos, tvos, watchos);
/// Whether that is possible now.
@property (readonly) BOOL isMicrophoneInjectionAvailable API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(macos, tvos, watchos);
@end

/// What interrupted the app.
API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.InterruptionContext")))
@interface AVAudioSessionInterruptionContext : NSObject
/// Why it was interrupted.
@property (readonly, nonatomic) AVAudioSessionInterruptionReason reason;
/// Makes one with its defaults.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: there is one already, or it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

/// How the use of sound ended.
API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.DeactivationContext")))
@interface AVAudioSessionDeactivationContext : NSObject
/// Who ended it.
@property (readonly, nonatomic) AVAudioSessionDeactivationSource source;
/// The interruption that ended it, if one did.
@property (readonly, nonatomic, nullable) AVAudioSessionInterruptionContext *interruptionContext;
/// Makes one with its defaults.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: there is one already, or it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

/// What to do after an interruption.
API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.ResumptionContext")))
@interface AVAudioSessionResumptionContext : NSObject
/// Whether to go on.
@property (readonly, nonatomic) AVAudioSessionResumptionRecommendation recommendation;
/// Makes one with its defaults.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: there is one already, or it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif

#import <AVFAudio/AVAudioSessionDeprecated.h>
