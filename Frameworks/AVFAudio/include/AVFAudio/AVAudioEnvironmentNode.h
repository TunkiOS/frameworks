#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>
#import <AVFAudio/AVAudioUnitReverb.h>
#import <AVFAudio/AVAudioUnitEQ.h>
#import <AVFAudio/AVAudioMixing.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioEnvironmentDistanceAttenuationModel : NSInteger;
typedef enum AVAudioEnvironmentDistanceAttenuationModel AVAudioEnvironmentDistanceAttenuationModel;

enum API_AVAILABLE(macos(10.10)) AVAudioEnvironmentDistanceAttenuationModel : NSInteger {
    AVAudioEnvironmentDistanceAttenuationModelExponential = 1,
    AVAudioEnvironmentDistanceAttenuationModelInverse = 2,
    AVAudioEnvironmentDistanceAttenuationModelLinear = 3
};

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioEnvironmentDistanceAttenuationParameters : NSObject {
@private
    void *_impl;
}
- (nonnull instancetype)init __attribute__((unavailable));
@property (nonatomic) AVAudioEnvironmentDistanceAttenuationModel distanceAttenuationModel;
@property (nonatomic) float referenceDistance;
@property (nonatomic) float maximumDistance;
@property (nonatomic) float rolloffFactor;
@end

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioEnvironmentReverbParameters : NSObject {
@private
    void *_impl;
}
- (nonnull instancetype)init __attribute__((unavailable));
@property (nonatomic) BOOL enable;
@property (nonatomic) float level;
@property (readonly, nonatomic) AVAudioUnitEQFilterParameters * _Nonnull filterParameters;
- (void)loadFactoryReverbPreset:(AVAudioUnitReverbPreset)preset;
@end

enum __attribute__((enum_extensibility(open))) AVAudioEnvironmentOutputType : NSInteger;
typedef enum AVAudioEnvironmentOutputType AVAudioEnvironmentOutputType;

enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) AVAudioEnvironmentOutputType : NSInteger {
    AVAudioEnvironmentOutputTypeAuto = 0,
    AVAudioEnvironmentOutputTypeHeadphones = 1,
    AVAudioEnvironmentOutputTypeBuiltInSpeakers = 2,
    AVAudioEnvironmentOutputTypeExternalSpeakers = 3
};

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioEnvironmentNode : AVAudioNode <AVAudioMixing>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (nonatomic) AVAudioEnvironmentOutputType outputType API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) float outputVolume;
@property (readonly, nonatomic) AVAudioNodeBus nextAvailableInputBus;
@property (nonatomic) AVAudio3DPoint listenerPosition;
@property (nonatomic) AVAudio3DVectorOrientation listenerVectorOrientation;
@property (nonatomic) AVAudio3DAngularOrientation listenerAngularOrientation;
@property (readonly, nonatomic) AVAudioEnvironmentDistanceAttenuationParameters * _Nonnull distanceAttenuationParameters;
@property (readonly, nonatomic) AVAudioEnvironmentReverbParameters * _Nonnull reverbParameters;
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull applicableRenderingAlgorithms;
@property (getter=isListenerHeadTrackingEnabled, nonatomic) BOOL listenerHeadTrackingEnabled API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
