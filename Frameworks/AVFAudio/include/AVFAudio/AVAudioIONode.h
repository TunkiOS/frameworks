#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>
#import <AVFAudio/AVAudioMixing.h>

#define AVAUDIOIONODE_HAVE_AUDIOUNIT 1

#import <AudioToolbox/AudioUnit.h>

typedef const AudioBufferList * _Nullable (^AVAudioIONodeInputBlock)(AVAudioFrameCount) API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
typedef const AudioBufferList * _Nullable (^AVAudioIONodeInputBlockRealtimeSafe)(AVAudioFrameCount) __attribute__((nonblocking)) API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioVoiceProcessingSpeechActivityEvent : NSInteger;
typedef enum AVAudioVoiceProcessingSpeechActivityEvent AVAudioVoiceProcessingSpeechActivityEvent;

enum API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) AVAudioVoiceProcessingSpeechActivityEvent : NSInteger {
    AVAudioVoiceProcessingSpeechActivityStarted = 0,
    AVAudioVoiceProcessingSpeechActivityEnded = 1
};
enum __attribute__((enum_extensibility(open))) AVAudioVoiceProcessingOtherAudioDuckingLevel : NSInteger;
typedef enum AVAudioVoiceProcessingOtherAudioDuckingLevel AVAudioVoiceProcessingOtherAudioDuckingLevel;

enum API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_name("AVAudioVoiceProcessingOtherAudioDuckingConfiguration.Level"))) AVAudioVoiceProcessingOtherAudioDuckingLevel : NSInteger {
    AVAudioVoiceProcessingOtherAudioDuckingLevelDefault = 0,
    AVAudioVoiceProcessingOtherAudioDuckingLevelMin = 10,
    AVAudioVoiceProcessingOtherAudioDuckingLevelMid = 20,
    AVAudioVoiceProcessingOtherAudioDuckingLevelMax = 30
};

struct API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos) AVAudioVoiceProcessingOtherAudioDuckingConfiguration {
    BOOL enableAdvancedDucking;
    AVAudioVoiceProcessingOtherAudioDuckingLevel duckingLevel;
};
typedef struct AVAudioVoiceProcessingOtherAudioDuckingConfiguration AVAudioVoiceProcessingOtherAudioDuckingConfiguration API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos);
@class CASpatialAudioExperience;

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioIONode : AVAudioNode
@property (readonly, nonatomic) NSTimeInterval presentationLatency;
@property (readonly, nonatomic, nullable) AudioUnit audioUnit __attribute__((swift_private));
@property (readonly, getter=isVoiceProcessingEnabled, nonatomic) BOOL voiceProcessingEnabled API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
- (BOOL)setVoiceProcessingEnabled:(BOOL)enabled error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
@end

API_AVAILABLE(macos(10.10), ios(8.0), watchos(4.0), tvos(11.0))
@interface AVAudioInputNode : AVAudioIONode <AVAudioMixing>
- (nonnull instancetype)init __attribute__((unavailable));
- (BOOL)setManualRenderingInputPCMFormat:(nonnull AVAudioFormat *)format inputBlock:(nonnull AVAudioIONodeInputBlock)block API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
- (BOOL)setRealtimeSafeManualRenderingInputPCMFormat:(nonnull AVAudioFormat *)format inputBlock:(nonnull AVAudioIONodeInputBlockRealtimeSafe)block API_AVAILABLE(macos(27.0), ios(27.0), watchos(27.0), tvos(27.0), visionos(27.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@property (getter=isVoiceProcessingBypassed, nonatomic) BOOL voiceProcessingBypassed API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (getter=isVoiceProcessingAGCEnabled, nonatomic) BOOL voiceProcessingAGCEnabled API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (getter=isVoiceProcessingInputMuted, nonatomic) BOOL voiceProcessingInputMuted API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
- (BOOL)setMutedSpeechActivityEventListener:(nullable void (^)(AVAudioVoiceProcessingSpeechActivityEvent))listenerBlock API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) AVAudioVoiceProcessingOtherAudioDuckingConfiguration voiceProcessingOtherAudioDuckingConfiguration API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioOutputNode : AVAudioIONode
- (nonnull instancetype)init __attribute__((unavailable));
@property (copy, nonnull) CASpatialAudioExperience *intendedSpatialExperience __attribute__((swift_private)) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, macos, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
