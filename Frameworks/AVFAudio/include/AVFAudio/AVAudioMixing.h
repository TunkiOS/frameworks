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

API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(2.0))
@protocol AVAudioMixing <AVAudioStereoMixing, AVAudio3DMixing>
- (nullable AVAudioMixingDestination *)destinationForMixer:(nonnull AVAudioNode *)mixer bus:(AVAudioNodeBus)bus API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
@property (nonatomic) float volume;
@end

API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(2.0))
@protocol AVAudioStereoMixing <NSObject>
@property (nonatomic) float pan;
@end

enum __attribute__((enum_extensibility(open))) AVAudio3DMixingRenderingAlgorithm : NSInteger;
typedef enum AVAudio3DMixingRenderingAlgorithm AVAudio3DMixingRenderingAlgorithm;

enum API_AVAILABLE(macos(10.10)) AVAudio3DMixingRenderingAlgorithm : NSInteger {
    AVAudio3DMixingRenderingAlgorithmEqualPowerPanning = 0,
    AVAudio3DMixingRenderingAlgorithmSphericalHead = 1,
    AVAudio3DMixingRenderingAlgorithmHRTF = 2,
    AVAudio3DMixingRenderingAlgorithmSoundField = 3,
    AVAudio3DMixingRenderingAlgorithmStereoPassThrough = 5,
    AVAudio3DMixingRenderingAlgorithmHRTFHQ = 6,
    AVAudio3DMixingRenderingAlgorithmAuto API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) = 7
};
enum __attribute__((enum_extensibility(open))) AVAudio3DMixingSourceMode : NSInteger;
typedef enum AVAudio3DMixingSourceMode AVAudio3DMixingSourceMode;

enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) AVAudio3DMixingSourceMode : NSInteger {
    AVAudio3DMixingSourceModeSpatializeIfMono = 0,
    AVAudio3DMixingSourceModeBypass = 1,
    AVAudio3DMixingSourceModePointSource = 2,
    AVAudio3DMixingSourceModeAmbienceBed = 3
};
enum __attribute__((enum_extensibility(open))) AVAudio3DMixingPointSourceInHeadMode : NSInteger;
typedef enum AVAudio3DMixingPointSourceInHeadMode AVAudio3DMixingPointSourceInHeadMode;

enum API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos) AVAudio3DMixingPointSourceInHeadMode : NSInteger {
    AVAudio3DMixingPointSourceInHeadModeMono = 0,
    AVAudio3DMixingPointSourceInHeadModeBypass = 1
};

@protocol AVAudio3DMixing <NSObject>
@property (nonatomic) AVAudio3DMixingRenderingAlgorithm renderingAlgorithm API_UNAVAILABLE(watchos);
@property (nonatomic) AVAudio3DMixingSourceMode sourceMode API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) AVAudio3DMixingPointSourceInHeadMode pointSourceInHeadMode API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) float rate API_UNAVAILABLE(watchos);
@property (nonatomic) float reverbBlend API_UNAVAILABLE(watchos);
@property (nonatomic) float obstruction API_UNAVAILABLE(watchos);
@property (nonatomic) float occlusion API_UNAVAILABLE(watchos);
@property (nonatomic) AVAudio3DPoint position API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AVAudioMixingDestination : NSObject <AVAudioMixing> {
@private
    void *_impl;
}
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) AVAudioConnectionPoint * _Nonnull connectionPoint;
@end

#ifdef __cplusplus
}
#endif
