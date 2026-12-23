#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

/// How the pitch is kept at another rate.
typedef NSString *AVAudioTimePitchAlgorithm __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// Quick and coarse.
extern const AVAudioTimePitchAlgorithm _Nonnull AVAudioTimePitchAlgorithmLowQualityZeroLatency API_DEPRECATED("No longer supported.", ios(7.0, 15.0), tvos(9.0, 15.0), watchos(1.0, 8.0)) API_UNAVAILABLE(macos, visionos);
/// Good for voices.
extern const AVAudioTimePitchAlgorithm _Nonnull AVAudioTimePitchAlgorithmTimeDomain API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Good for music.
extern const AVAudioTimePitchAlgorithm _Nonnull AVAudioTimePitchAlgorithmSpectral API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Not at all: the pitch follows the rate.
extern const AVAudioTimePitchAlgorithm _Nonnull AVAudioTimePitchAlgorithmVarispeed API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAudioSpatializationFormats : NSUInteger;
typedef enum AVAudioSpatializationFormats AVAudioSpatializationFormats;

/// Which sound may be made spatial.
enum AVAudioSpatializationFormats : NSUInteger {
    /// None.
    AVAudioSpatializationFormatNone = 0UL,
    /// One or two channels.
    AVAudioSpatializationFormatMonoAndStereo = 3UL,
    /// More channels.
    AVAudioSpatializationFormatMultichannel = 4UL,
    /// Any.
    AVAudioSpatializationFormatMonoStereoAndMultichannel = 7UL
};

#ifdef __cplusplus
}
#endif
