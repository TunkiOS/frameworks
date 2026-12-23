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

API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos)
@interface AVAudioSession : NSObject {
@private
    void *_impl;
}
+ (nonnull AVAudioSession *)sharedInstance API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
@property (nonnull, readonly, nonatomic) NSArray<AVAudioSessionCategory> *availableCategories API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
- (BOOL)setCategory:(nonnull AVAudioSessionCategory)category error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
- (BOOL)setCategory:(nonnull AVAudioSessionCategory)category withOptions:(AVAudioSessionCategoryOptions)options error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
- (BOOL)setCategory:(nonnull AVAudioSessionCategory)category mode:(nonnull AVAudioSessionMode)mode options:(AVAudioSessionCategoryOptions)options error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(10.0), watchos(3.0), tvos(10.0)) API_UNAVAILABLE(macos);
- (BOOL)setCategory:(nonnull AVAudioSessionCategory)category mode:(nonnull AVAudioSessionMode)mode routeSharingPolicy:(AVAudioSessionRouteSharingPolicy)policy options:(AVAudioSessionCategoryOptions)options error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(11.0), tvos(11.0), watchos(5.0)) API_UNAVAILABLE(macos);
@property (readonly) AVAudioSessionCategory category API_AVAILABLE(ios(3.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) AVAudioSessionCategoryOptions categoryOptions API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) AVAudioSessionRouteSharingPolicy routeSharingPolicy API_AVAILABLE(ios(11.0), tvos(11.0), watchos(5.0)) API_UNAVAILABLE(macos);
@property (nonnull, readonly) NSArray<AVAudioSessionMode> *availableModes API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
- (BOOL)setMode:(nonnull AVAudioSessionMode)mode error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(5.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
@property (readonly) AVAudioSessionMode mode API_AVAILABLE(ios(5.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
- (BOOL)setAllowHapticsAndSystemSoundsDuringRecording:(BOOL)inValue error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(13.0), watchos(6.0), tvos(13.0)) API_UNAVAILABLE(macos);
@property (readonly) BOOL allowHapticsAndSystemSoundsDuringRecording API_AVAILABLE(ios(13.0), tvos(13.0), watchos(6.0)) API_UNAVAILABLE(macos);
@property (readonly) AVAudioSessionRecordPermission recordPermission API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(4.0, 10.0)) API_UNAVAILABLE(macos, tvos);
- (void)requestRecordPermission:(nonnull void (^)(BOOL))response API_DEPRECATED("No longer supported.", ios(7.0, 17.0), watchos(4.0, 10.0)) API_UNAVAILABLE(macos, tvos);
- (BOOL)overrideOutputAudioPort:(AVAudioSessionPortOverride)portOverride error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
- (BOOL)setPreferredInput:(nullable AVAudioSessionPortDescription *)inPort error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
@property (readonly, nullable) AVAudioSessionPortDescription *preferredInput API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
- (BOOL)setPrefersNoInterruptionsFromSystemAlerts:(BOOL)inValue error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(14.5), watchos(7.3), tvos(14.5)) API_UNAVAILABLE(macos);
@property (readonly, nonatomic) BOOL prefersNoInterruptionsFromSystemAlerts API_AVAILABLE(ios(14.5), tvos(14.5), watchos(7.3)) API_UNAVAILABLE(macos);
@property (readonly) AVAudioSessionRenderingMode renderingMode API_AVAILABLE(ios(17.2), tvos(17.2)) API_UNAVAILABLE(macos, watchos, visionos);
- (BOOL)setPrefersEchoCancelledInput:(BOOL)value error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@property (readonly, nonatomic) BOOL prefersEchoCancelledInput API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@property (readonly, nonatomic) BOOL isEchoCancelledInputEnabled API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@property (readonly, nonatomic) BOOL isEchoCancelledInputAvailable API_AVAILABLE(ios(18.2)) API_UNAVAILABLE(macos, tvos, watchos);
- (BOOL)setOutputMuted:(BOOL)muted error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos, macos);
@property (readonly, getter=isOutputMuted) BOOL outputMuted API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
@end

@interface AVAudioSession(Activation)
- (BOOL)setActive:(BOOL)active error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(3.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
- (BOOL)setActive:(BOOL)active withOptions:(AVAudioSessionSetActiveOptions)options error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), watchos(2.0), tvos(9.0)) API_UNAVAILABLE(macos);
- (void)activateWithOptions:(AVAudioSessionActivationOptions)options completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler API_AVAILABLE(ios(27.0), watchos(5.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos);
- (void)deactivateWithOptions:(AVAudioSessionDeactivationOptions)options completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos);
@end

@interface AVAudioSession(AVAudioSessionHardwareConfiguration)
- (BOOL)setPreferredSampleRate:(double)sampleRate error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
@property (readonly) double preferredSampleRate API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
- (BOOL)setPreferredIOBufferDuration:(NSTimeInterval)duration error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(3.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
@property (readonly) NSTimeInterval preferredIOBufferDuration API_AVAILABLE(ios(3.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
- (BOOL)setPreferredInputNumberOfChannels:(NSInteger)count error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
@property (readonly) NSInteger preferredInputNumberOfChannels API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
- (BOOL)setPreferredOutputNumberOfChannels:(NSInteger)count error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
@property (readonly) NSInteger preferredOutputNumberOfChannels API_AVAILABLE(ios(7.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
- (BOOL)setPreferredInputOrientation:(AVAudioStereoOrientation)orientation error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos, macos);
@property (readonly) AVAudioStereoOrientation preferredInputOrientation API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly) AVAudioStereoOrientation inputOrientation API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly) NSInteger maximumInputNumberOfChannels API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) NSInteger maximumOutputNumberOfChannels API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
- (BOOL)setInputGain:(float)gain error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
@property (readonly) float inputGain API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
@property (readonly, getter=isInputGainSettable) BOOL inputGainSettable API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, watchos);
@property (readonly, getter=isInputAvailable) BOOL inputAvailable API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly, nullable) NSArray<AVAudioSessionDataSourceDescription *> *inputDataSources API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly, nullable) AVAudioSessionDataSourceDescription *inputDataSource API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
- (BOOL)setInputDataSource:(nullable AVAudioSessionDataSourceDescription *)dataSource error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
@property (readonly, nullable) NSArray<AVAudioSessionDataSourceDescription *> *outputDataSources API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly, nullable) AVAudioSessionDataSourceDescription *outputDataSource API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
- (BOOL)setOutputDataSource:(nullable AVAudioSessionDataSourceDescription *)dataSource error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(watchos, macos);
@property (readonly) double sampleRate API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) NSInteger inputNumberOfChannels API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) NSInteger outputNumberOfChannels API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) NSTimeInterval inputLatency API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) NSTimeInterval outputLatency API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) NSTimeInterval IOBufferDuration API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) NSArray<AVAudioChannelLayout *> * _Nonnull supportedOutputChannelLayouts API_AVAILABLE(ios(17.2), tvos(17.2)) API_UNAVAILABLE(macos, watchos, visionos);
@end

@interface AVAudioSession(Observation)
@property (readonly, getter=isOtherAudioPlaying) BOOL otherAudioPlaying API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) BOOL secondaryAudioShouldBeSilencedHint API_AVAILABLE(ios(8.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) float outputVolume API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (readonly) AVAudioSessionPromptStyle promptStyle API_AVAILABLE(ios(13.0), tvos(13.0), watchos(6.0)) API_UNAVAILABLE(macos);
@end

@interface AVAudioSession(RoutingConfiguration)
@property (readonly, nullable) NSArray<AVAudioSessionPortDescription *> *availableInputs API_AVAILABLE(ios(7.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
@property (nonnull, readonly) AVAudioSessionRouteDescription *currentRoute API_AVAILABLE(ios(6.0), tvos(9.0), watchos(2.0)) API_UNAVAILABLE(macos);
- (BOOL)setAggregatedIOPreference:(AVAudioSessionIOType)inIOType error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(tvos, watchos, macos);
- (BOOL)setSupportsMultichannelContent:(BOOL)inValue error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(15.0), watchos(8.0), tvos(15.0)) API_UNAVAILABLE(macos);
@property (readonly) BOOL supportsMultichannelContent API_AVAILABLE(ios(15.0), tvos(15.0), watchos(8.0)) API_UNAVAILABLE(macos);
- (BOOL)setPrefersInterruptionOnRouteDisconnect:(BOOL)inValue error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(17.0), watchos(10.0), tvos(17.0)) API_UNAVAILABLE(macos);
@property (readonly) BOOL prefersInterruptionOnRouteDisconnect API_AVAILABLE(ios(17.0), tvos(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
@end

@interface AVAudioSession(MicrophoneInjection)
- (BOOL)setPreferredMicrophoneInjectionMode:(AVAudioSessionMicrophoneInjectionMode)inValue error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(tvos, watchos, macos);
@property (readonly) AVAudioSessionMicrophoneInjectionMode preferredMicrophoneInjectionMode API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly) BOOL isMicrophoneInjectionAvailable API_AVAILABLE(ios(18.2), visionos(2.2)) API_UNAVAILABLE(macos, tvos, watchos);
@end

API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.InterruptionContext")))
@interface AVAudioSessionInterruptionContext : NSObject
@property (readonly, nonatomic) AVAudioSessionInterruptionReason reason;
/// Makes one with its defaults.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: there is one already, or it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.DeactivationContext")))
@interface AVAudioSessionDeactivationContext : NSObject
@property (readonly, nonatomic) AVAudioSessionDeactivationSource source;
@property (readonly, nonatomic, nullable) AVAudioSessionInterruptionContext *interruptionContext;
/// Makes one with its defaults.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: there is one already, or it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(macos) __attribute__((swift_name("AVAudioSession.ResumptionContext")))
@interface AVAudioSessionResumptionContext : NSObject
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
