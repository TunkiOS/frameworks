#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioTime : NSObject {
@private
    AudioTimeStamp _ats;
    double _sampleRate;
    void *_reserved;
}
- (nonnull instancetype)initWithAudioTimeStamp:(nonnull const AudioTimeStamp *)ts sampleRate:(double)sampleRate;
- (nonnull instancetype)initWithHostTime:(uint64_t)hostTime;
- (nonnull instancetype)initWithSampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate;
- (nonnull instancetype)initWithHostTime:(uint64_t)hostTime sampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate;
+ (nonnull instancetype)timeWithAudioTimeStamp:(nonnull const AudioTimeStamp *)ts sampleRate:(double)sampleRate;
+ (nonnull instancetype)timeWithHostTime:(uint64_t)hostTime;
+ (nonnull instancetype)timeWithSampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate;
+ (nonnull instancetype)timeWithHostTime:(uint64_t)hostTime sampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate;
+ (uint64_t)hostTimeForSeconds:(NSTimeInterval)seconds;
+ (NSTimeInterval)secondsForHostTime:(uint64_t)hostTime;
- (nullable AVAudioTime *)extrapolateTimeFromAnchor:(nonnull AVAudioTime *)anchorTime;
@property (readonly, getter=isHostTimeValid, nonatomic) BOOL hostTimeValid;
@property (readonly, nonatomic) uint64_t hostTime;
@property (readonly, getter=isSampleTimeValid, nonatomic) BOOL sampleTimeValid;
@property (readonly, nonatomic) AVAudioFramePosition sampleTime;
@property (readonly, nonatomic) double sampleRate;
@property (readonly, nonatomic) AudioTimeStamp audioTimeStamp;
@end

#ifdef __cplusplus
}
#endif
