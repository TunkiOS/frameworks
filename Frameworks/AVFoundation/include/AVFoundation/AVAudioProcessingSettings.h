#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

typedef NSString *AVAudioTimePitchAlgorithm __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

extern const AVAudioTimePitchAlgorithm AVAudioTimePitchAlgorithmLowQualityZeroLatency API_DEPRECATED("No longer supported.", ios(7.0, 15.0), tvos(9.0, 15.0), watchos(1.0, 8.0)) API_UNAVAILABLE(macos, visionos);
extern const AVAudioTimePitchAlgorithm AVAudioTimePitchAlgorithmTimeDomain API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const AVAudioTimePitchAlgorithm AVAudioTimePitchAlgorithmSpectral API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const AVAudioTimePitchAlgorithm AVAudioTimePitchAlgorithmVarispeed API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSpatializationFormats : NSUInteger;
typedef enum AVAudioSpatializationFormats AVAudioSpatializationFormats;

enum AVAudioSpatializationFormats : NSUInteger {
    AVAudioSpatializationFormatNone = 0UL,
    AVAudioSpatializationFormatMonoAndStereo = 3UL,
    AVAudioSpatializationFormatMultichannel = 4UL,
    AVAudioSpatializationFormatMonoStereoAndMultichannel = 7UL
};

#ifdef __cplusplus
}
#endif
