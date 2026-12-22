#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVAudioProcessingSettings.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMBase.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>
#import <MediaToolbox/MTAudioProcessingTap.h>

@class AVAudioMixInternal;
@class AVAudioMixInputParameters;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVAudioMix : NSObject <NSCopying, NSMutableCopying> {
@private
    AVAudioMixInternal *_audioMix;
}
@property (readonly, copy, nonatomic) NSArray<AVAudioMixInputParameters *> * _Nonnull inputParameters;
@end

@class AVMutableAudioMixInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableAudioMix : AVAudioMix {
@private
    AVMutableAudioMixInternal *_mutableAudioMix;
}
+ (nonnull instancetype)audioMix;
@property (copy, nonatomic) NSArray<AVAudioMixInputParameters *> * _Nonnull inputParameters;
@end

enum __attribute__((enum_extensibility(open))) AVAudioMixInputParametersTrackID : CMPersistentTrackID;
typedef enum AVAudioMixInputParametersTrackID AVAudioMixInputParametersTrackID;

enum API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) AVAudioMixInputParametersTrackID : CMPersistentTrackID {
    AVAudioMixInputParametersTrackMixID = 0
};
@class AVAudioMixInputParametersInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVAudioMixInputParameters : NSObject <NSCopying, NSMutableCopying> {
@private
    AVAudioMixInputParametersInternal *_inputParameters;
}
@property (readonly, nonatomic) CMPersistentTrackID trackID;
@property (readonly, copy, nonatomic, nullable) AVAudioTimePitchAlgorithm audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, retain, nonatomic, nullable) __attribute__((NSObject)) MTAudioProcessingTapRef audioTapProcessor API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)getVolumeRampForTime:(CMTime)time startVolume:(nullable float *)startVolume endVolume:(nullable float *)endVolume timeRange:(nullable CMTimeRange *)timeRange;
@end

@class AVAssetTrack;
@class AVPlayerItemTrack;
@class AVMutableAudioMixInputParametersInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableAudioMixInputParameters : AVAudioMixInputParameters {
@private
    AVMutableAudioMixInputParametersInternal *_mutableInputParameters;
}
+ (nonnull instancetype)audioMixInputParametersWithTrack:(nullable AVAssetTrack *)track;
+ (nonnull instancetype)audioMixInputParameters;
@property (nonatomic) CMPersistentTrackID trackID;
@property (copy, nonatomic, nullable) AVAudioTimePitchAlgorithm audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (retain, nonatomic, nullable) __attribute__((NSObject)) MTAudioProcessingTapRef audioTapProcessor API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)setVolumeRampFromStartVolume:(float)startVolume toEndVolume:(float)endVolume timeRange:(CMTimeRange)timeRange;
- (void)setVolume:(float)volume atTime:(CMTime)time;
@end

#ifdef __cplusplus
}
#endif
