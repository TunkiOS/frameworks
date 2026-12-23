#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

@class AVAudioNode;
@class AVAudioConnectionPoint;
@class AVAudioMixingDestination;
@protocol AVAudioStereoMixing;
@protocol AVAudio3DMixing;

#ifdef __cplusplus
extern "C" {
#endif

/// What a mixer does with the sound of a node.
API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(2.0))
@protocol AVAudioMixing <AVAudioStereoMixing, AVAudio3DMixing>
/// The settings for one of the mixers the node is connected to; nil if it isn't.
- (nullable AVAudioMixingDestination *)destinationForMixer:(nonnull AVAudioNode *)mixer bus:(AVAudioNodeBus)bus API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
/// How loud the node is, from 0 to 1.
@property (nonatomic) float volume;
@end

/// What a mixer with two channels does besides.
API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(2.0))
@protocol AVAudioStereoMixing <NSObject>
/// From -1, all left, to 1, all right.
@property (nonatomic) float pan;
@end

enum __attribute__((enum_extensibility(open))) AVAudio3DMixingRenderingAlgorithm : NSInteger;
typedef enum AVAudio3DMixingRenderingAlgorithm AVAudio3DMixingRenderingAlgorithm;

/// The ways to place a sound around a listener.
enum API_AVAILABLE(macos(10.10)) AVAudio3DMixingRenderingAlgorithm : NSInteger {
    /// By how loud the two sides are.
    AVAudio3DMixingRenderingAlgorithmEqualPowerPanning = 0,
    /// As a ball for a head would hear it.
    AVAudio3DMixingRenderingAlgorithmSphericalHead = 1,
    /// As a head with ears would hear it.
    AVAudio3DMixingRenderingAlgorithmHRTF = 2,
    /// As a field for any number of loudspeakers.
    AVAudio3DMixingRenderingAlgorithmSoundField = 3,
    /// Not at all.
    AVAudio3DMixingRenderingAlgorithmStereoPassThrough = 5,
    /// As a head with ears would hear it, more carefully.
    AVAudio3DMixingRenderingAlgorithmHRTFHQ = 6,
    /// Whatever suits the output best.
    AVAudio3DMixingRenderingAlgorithmAuto API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) = 7
};
enum __attribute__((enum_extensibility(open))) AVAudio3DMixingSourceMode : NSInteger;
typedef enum AVAudio3DMixingSourceMode AVAudio3DMixingSourceMode;

/// What is done with the channels of a sound that is to be placed.
enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) AVAudio3DMixingSourceMode : NSInteger {
    /// One channel is placed, more are left as they are.
    AVAudio3DMixingSourceModeSpatializeIfMono = 0,
    /// They are left as they are.
    AVAudio3DMixingSourceModeBypass = 1,
    /// They become one, which is placed.
    AVAudio3DMixingSourceModePointSource = 2,
    /// They are all around, and turn with the listener.
    AVAudio3DMixingSourceModeAmbienceBed = 3
};
enum __attribute__((enum_extensibility(open))) AVAudio3DMixingPointSourceInHeadMode : NSInteger;
typedef enum AVAudio3DMixingPointSourceInHeadMode AVAudio3DMixingPointSourceInHeadMode;

/// What happens to a sound inside the listener's head.
enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) AVAudio3DMixingPointSourceInHeadMode : NSInteger {
    /// Its channels become one.
    AVAudio3DMixingPointSourceInHeadModeMono = 0,
    /// Its channels stay as they are.
    AVAudio3DMixingPointSourceInHeadModeBypass = 1
};

/// What an environment does with the sound of a node.
@protocol AVAudio3DMixing <NSObject>
/// How the sound is placed.
@property (nonatomic) AVAudio3DMixingRenderingAlgorithm renderingAlgorithm API_UNAVAILABLE(watchos);
/// What is done with its channels.
@property (nonatomic) AVAudio3DMixingSourceMode sourceMode API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
/// What happens to it inside the listener's head.
@property (nonatomic) AVAudio3DMixingPointSourceInHeadMode pointSourceInHeadMode API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
/// How fast it plays, from 0.5 to 2.
@property (nonatomic) float rate API_UNAVAILABLE(watchos);
/// How much of it goes to the echo of the room, from 0 to 1.
@property (nonatomic) float reverbBlend API_UNAVAILABLE(watchos);
/// How many decibels something in the way takes from what comes straight.
@property (nonatomic) float obstruction API_UNAVAILABLE(watchos);
/// How many decibels something in the way takes from all of it.
@property (nonatomic) float occlusion API_UNAVAILABLE(watchos);
/// Where it is, in meters.
@property (nonatomic) AVAudio3DPoint position API_UNAVAILABLE(watchos);
@end

/// What one mixer does with the sound of a node.
API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AVAudioMixingDestination : NSObject <AVAudioMixing> {
@private
    void *_impl;
}
/// Not for use: a node gives them.
- (nonnull instancetype)init __attribute__((unavailable));
/// The input of the mixer.
@property (readonly, nonatomic) AVAudioConnectionPoint * _Nonnull connectionPoint;
@end

#ifdef __cplusplus
}
#endif
