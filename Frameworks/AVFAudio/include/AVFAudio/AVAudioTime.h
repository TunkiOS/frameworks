#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A moment, as a time of the computer, as a number of frames, or both.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioTime : NSObject {
@private
    AudioTimeStamp _ats;
    double _sampleRate;
    void *_reserved;
}
/// Makes one from a time stamp of Core Audio.
- (nonnull instancetype)initWithAudioTimeStamp:(nonnull const AudioTimeStamp *)ts sampleRate:(double)sampleRate;
/// Makes one from a time of the computer.
- (nonnull instancetype)initWithHostTime:(uint64_t)hostTime;
/// Makes one from a number of frames.
- (nonnull instancetype)initWithSampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate;
/// Makes one from both.
- (nonnull instancetype)initWithHostTime:(uint64_t)hostTime sampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate;
/// Makes one from a time stamp of Core Audio.
+ (nonnull instancetype)timeWithAudioTimeStamp:(nonnull const AudioTimeStamp *)ts sampleRate:(double)sampleRate;
/// Makes one from a time of the computer.
+ (nonnull instancetype)timeWithHostTime:(uint64_t)hostTime;
/// Makes one from a number of frames.
+ (nonnull instancetype)timeWithSampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate;
/// Makes one from both.
+ (nonnull instancetype)timeWithHostTime:(uint64_t)hostTime sampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate;
/// The time of the computer for some seconds.
+ (uint64_t)hostTimeForSeconds:(NSTimeInterval)seconds;
/// The seconds for a time of the computer.
+ (NSTimeInterval)secondsForHostTime:(uint64_t)hostTime;
/// Finds the time of the computer for a number of frames, from a moment that has both; nil if it can't.
- (nullable AVAudioTime *)extrapolateTimeFromAnchor:(nonnull AVAudioTime *)anchorTime;
/// Whether it has a time of the computer.
@property (readonly, getter=isHostTimeValid, nonatomic) BOOL hostTimeValid;
/// The time of the computer, in ticks of mach_absolute_time.
@property (readonly, nonatomic) uint64_t hostTime;
/// Whether it has a number of frames.
@property (readonly, getter=isSampleTimeValid, nonatomic) BOOL sampleTimeValid;
/// The number of frames.
@property (readonly, nonatomic) AVAudioFramePosition sampleTime;
/// How many frames there are in a second.
@property (readonly, nonatomic) double sampleRate;
/// The same as a time stamp of Core Audio.
@property (readonly, nonatomic) AudioTimeStamp audioTimeStamp;
@end

#ifdef __cplusplus
}
#endif
