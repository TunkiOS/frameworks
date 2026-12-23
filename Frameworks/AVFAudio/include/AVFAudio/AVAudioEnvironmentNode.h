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

/// How sound gets quieter with distance.
enum API_AVAILABLE(macos(10.10)) AVAudioEnvironmentDistanceAttenuationModel : NSInteger {
    /// By a power of the distance.
    AVAudioEnvironmentDistanceAttenuationModelExponential = 1,
    /// By one part in the distance.
    AVAudioEnvironmentDistanceAttenuationModelInverse = 2,
    /// Evenly, until the maximum distance.
    AVAudioEnvironmentDistanceAttenuationModelLinear = 3
};

/// The numbers for that.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioEnvironmentDistanceAttenuationParameters : NSObject {
@private
    void *_impl;
}
/// Not for use: an environment has them.
- (nonnull instancetype)init __attribute__((unavailable));
/// Which way is used.
@property (nonatomic) AVAudioEnvironmentDistanceAttenuationModel distanceAttenuationModel;
/// The distance within which nothing is lost, in meters.
@property (nonatomic) float referenceDistance;
/// The distance beyond which no more is lost, in meters.
@property (nonatomic) float maximumDistance;
/// How fast it gets quieter; 1 is as in nature, less is slower.
@property (nonatomic) float rolloffFactor;
@end

/// The echo of the room around a listener.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioEnvironmentReverbParameters : NSObject {
@private
    void *_impl;
}
/// Not for use: an environment has them.
- (nonnull instancetype)init __attribute__((unavailable));
/// Whether there is an echo.
@property (nonatomic) BOOL enable;
/// How loud it is, in decibels.
@property (nonatomic) float level;
/// A filter for the echo.
@property (readonly, nonatomic) AVAudioUnitEQFilterParameters * _Nonnull filterParameters;
/// Chooses a kind of room.
- (void)loadFactoryReverbPreset:(AVAudioUnitReverbPreset)preset;
@end

enum __attribute__((enum_extensibility(open))) AVAudioEnvironmentOutputType : NSInteger;
typedef enum AVAudioEnvironmentOutputType AVAudioEnvironmentOutputType;

/// What the listener hears with.
enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) AVAudioEnvironmentOutputType : NSInteger {
    /// Whatever is in use.
    AVAudioEnvironmentOutputTypeAuto = 0,
    /// Headphones.
    AVAudioEnvironmentOutputTypeHeadphones = 1,
    /// The loudspeakers of the computer.
    AVAudioEnvironmentOutputTypeBuiltInSpeakers = 2,
    /// Loudspeakers of their own.
    AVAudioEnvironmentOutputTypeExternalSpeakers = 3
};

/// Places its inputs around a listener.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioEnvironmentNode : AVAudioNode <AVAudioMixing>
/// Makes one with its defaults.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// What the listener hears with. It is kept; the sound is always made for two loudspeakers here.
@property (nonatomic) AVAudioEnvironmentOutputType outputType API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
/// How loud the whole is, from 0 to 1.
@property (nonatomic) float outputVolume;
/// The first input that nothing is connected to.
@property (readonly, nonatomic) AVAudioNodeBus nextAvailableInputBus;
/// Where the listener is, in meters.
@property (nonatomic) AVAudio3DPoint listenerPosition;
/// Where the listener looks, as directions.
@property (nonatomic) AVAudio3DVectorOrientation listenerVectorOrientation;
/// Where the listener looks, as angles in degrees.
@property (nonatomic) AVAudio3DAngularOrientation listenerAngularOrientation;
/// How sound gets quieter with distance.
@property (readonly, nonatomic) AVAudioEnvironmentDistanceAttenuationParameters * _Nonnull distanceAttenuationParameters;
/// The echo of the room.
@property (readonly, nonatomic) AVAudioEnvironmentReverbParameters * _Nonnull reverbParameters;
/// The ways to place a sound that go with the output format.
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull applicableRenderingAlgorithms;
/// Whether headphones turn the listener. It is kept, and changes nothing here.
@property (getter=isListenerHeadTrackingEnabled, nonatomic) BOOL listenerHeadTrackingEnabled API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
