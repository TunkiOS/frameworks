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

/// How loud the tracks of an asset are.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVAudioMix : NSObject <NSCopying, NSMutableCopying> {
@private
    AVAudioMixInternal *_audioMix;
}
/// What holds for each track. One that has nothing is left as it is.
@property (readonly, copy, nonatomic) NSArray<AVAudioMixInputParameters *> * _Nonnull inputParameters;
@end

@class AVMutableAudioMixInternal;

/// One that can be changed.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableAudioMix : AVAudioMix {
@private
    AVMutableAudioMixInternal *_mutableAudioMix;
}
/// One without parameters.
+ (nonnull instancetype)audioMix;
/// What holds for each track. One that has nothing is left as it is.
@property (copy, nonatomic) NSArray<AVAudioMixInputParameters *> * _Nonnull inputParameters;
@end

enum __attribute__((enum_extensibility(open))) AVAudioMixInputParametersTrackID : CMPersistentTrackID;
typedef enum AVAudioMixInputParametersTrackID AVAudioMixInputParametersTrackID;

/// Numbers that mean more than one track.
enum API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) AVAudioMixInputParametersTrackID : CMPersistentTrackID {
    /// The mix of all tracks.
    AVAudioMixInputParametersTrackMixID = 0
};
@class AVAudioMixInputParametersInternal;

/// How loud one track is.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVAudioMixInputParameters : NSObject <NSCopying, NSMutableCopying> {
@private
    AVAudioMixInputParametersInternal *_inputParameters;
}
/// The number of the track.
@property (readonly, nonatomic) CMPersistentTrackID trackID;
/// How the pitch is kept when the rate isn't 1.
@property (readonly, copy, nonatomic, nullable) AVAudioTimePitchAlgorithm audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// What looks at the sound or changes it on the way. Kept, but not called here.
@property (readonly, retain, nonatomic, nullable) __attribute__((NSObject)) MTAudioProcessingTapRef audioTapProcessor API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The change of volume that a time lies in. NO if there is none.
- (BOOL)getVolumeRampForTime:(CMTime)time startVolume:(nullable float *)startVolume endVolume:(nullable float *)endVolume timeRange:(nullable CMTimeRange *)timeRange;
@end

@class AVAssetTrack;
@class AVPlayerItemTrack;
@class AVMutableAudioMixInputParametersInternal;

/// Those that can be changed.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableAudioMixInputParameters : AVAudioMixInputParameters {
@private
    AVMutableAudioMixInputParametersInternal *_mutableInputParameters;
}
/// Some for a track, or for none.
+ (nonnull instancetype)audioMixInputParametersWithTrack:(nullable AVAssetTrack *)track;
/// Some that belong to no track yet.
+ (nonnull instancetype)audioMixInputParameters;
/// The number of the track, which no other one of the asset has.
@property (nonatomic) CMPersistentTrackID trackID;
/// How the pitch is kept when the rate isn't 1.
@property (copy, nonatomic, nullable) AVAudioTimePitchAlgorithm audioTimePitchAlgorithm API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// What looks at the sound or changes it on the way. Kept, but not called here.
@property (retain, nonatomic, nullable) __attribute__((NSObject)) MTAudioProcessingTapRef audioTapProcessor API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Changes the volume evenly over some time.
- (void)setVolumeRampFromStartVolume:(float)startVolume toEndVolume:(float)endVolume timeRange:(CMTimeRange)timeRange;
/// Sets the volume from a time on.
- (void)setVolume:(float)volume atTime:(CMTime)time;
@end

#ifdef __cplusplus
}
#endif
