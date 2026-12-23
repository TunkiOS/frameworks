#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>
#import <AVFAudio/AVAudioMixing.h>

#define AVAUDIOIONODE_HAVE_AUDIOUNIT 1

#import <AudioToolbox/AudioUnit.h>

/// Gives an engine that renders on demand so many frames of input, or nothing.
typedef const AudioBufferList * _Nullable (^AVAudioIONodeInputBlock)(AVAudioFrameCount) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// The same, for a thread that can't wait.
typedef const AudioBufferList * _Nullable (^AVAudioIONodeInputBlockRealtimeSafe)(AVAudioFrameCount) __attribute__((nonblocking)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioVoiceProcessingSpeechActivityEvent : NSInteger;
typedef enum AVAudioVoiceProcessingSpeechActivityEvent AVAudioVoiceProcessingSpeechActivityEvent;

/// What somebody does who is muted.
enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) AVAudioVoiceProcessingSpeechActivityEvent : NSInteger {
    /// They began to speak.
    AVAudioVoiceProcessingSpeechActivityStarted = 0,
    /// They stopped.
    AVAudioVoiceProcessingSpeechActivityEnded = 1
};
enum __attribute__((enum_extensibility(open))) AVAudioVoiceProcessingOtherAudioDuckingLevel : NSInteger;
typedef enum AVAudioVoiceProcessingOtherAudioDuckingLevel AVAudioVoiceProcessingOtherAudioDuckingLevel;

/// How much quieter other sound gets while somebody speaks.
enum API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_name("AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level"))) AVAudioVoiceProcessingOtherAudioDuckingLevel : NSInteger {
    /// As usual.
    AVAudioVoiceProcessingOtherAudioDuckingLevelDefault = 0,
    /// As little as possible.
    AVAudioVoiceProcessingOtherAudioDuckingLevelMin = 10,
    /// Somewhat.
    AVAudioVoiceProcessingOtherAudioDuckingLevelMid = 20,
    /// As much as possible.
    AVAudioVoiceProcessingOtherAudioDuckingLevelMax = 30
};

/// How other sound gives way to a voice.
struct API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos) AVAudioVoiceProcessingOtherAudioDuckingConfiguration {
    /// Whether it depends on who speaks at the moment.
    BOOL enableAdvancedDucking;
    /// How much quieter it gets.
    AVAudioVoiceProcessingOtherAudioDuckingLevel duckingLevel;
};
typedef struct AVAudioVoiceProcessingOtherAudioDuckingConfiguration AVAudioVoiceProcessingOtherAudioDuckingConfiguration API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos);
@class CASpatialAudioExperience;

/// A node that stands for a device.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioIONode : AVAudioNode
/// The seconds between the engine and the device.
@property (readonly, nonatomic) NSTimeInterval presentationLatency;
/// The audio unit below. Null, as there is none here.
@property (readonly, nonatomic, nullable) AudioUnit audioUnit __attribute__((swift_private));
/// Whether echoes and noise are taken out of a voice. Never here.
@property (readonly, getter=isVoiceProcessingEnabled, nonatomic) BOOL voiceProcessingEnabled API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Turns that on or off. Turning it on fails, as nothing here can do it.
- (BOOL)setVoiceProcessingEnabled:(BOOL)enabled error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
@end

/// What the engine hears.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(4.0), tvos(11.0))
@interface AVAudioInputNode : AVAudioIONode <AVAudioMixing>
/// Not for use: an engine has one.
- (nonnull instancetype)init __attribute__((unavailable));
/// Sets what gives the input when the engine renders on demand. No if the engine is running or doesn't.
- (BOOL)setManualRenderingInputPCMFormat:(nonnull AVAudioFormat *)format inputBlock:(nonnull AVAudioIONodeInputBlock)block API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// The same, with a block for a thread that can't wait.
- (BOOL)setRealtimeSafeManualRenderingInputPCMFormat:(nonnull AVAudioFormat *)format inputBlock:(nonnull AVAudioIONodeInputBlockRealtimeSafe)block API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// Whether a voice is left as it is.
@property (getter=isVoiceProcessingBypassed, nonatomic) BOOL voiceProcessingBypassed API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Whether a voice is kept at an even level.
@property (getter=isVoiceProcessingAGCEnabled, nonatomic) BOOL voiceProcessingAGCEnabled API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Whether a voice is muted.
@property (getter=isVoiceProcessingInputMuted, nonatomic) BOOL voiceProcessingInputMuted API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Sets what is told when somebody speaks while muted. No here, as nothing listens for a voice.
- (BOOL)setMutedSpeechActivityEventListener:(nullable void (^)(AVAudioVoiceProcessingSpeechActivityEvent))listenerBlock API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// How other sound gives way to a voice.
@property (nonatomic) AVAudioVoiceProcessingOtherAudioDuckingConfiguration voiceProcessingOtherAudioDuckingConfiguration API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// What plays the engine's sound.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioOutputNode : AVAudioIONode
/// Not for use: an engine has one.
- (nonnull instancetype)init __attribute__((unavailable));
/// How the sound is to be placed around somebody. It is kept, and changes nothing here.
@property (copy, nonnull) CASpatialAudioExperience *intendedSpatialExperience __attribute__((swift_private)) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, macos, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
