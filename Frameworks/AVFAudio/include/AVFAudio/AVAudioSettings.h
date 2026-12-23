#pragma once
#include <os/availability.h>
#import <Foundation/NSObject.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The format, as an identifier of Core Audio.
extern NSString *const AVFormatIDKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
/// How many frames there are in a second.
extern NSString *const AVSampleRateKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
/// How many channels there are.
extern NSString *const AVNumberOfChannelsKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
/// How many bits a sample has.
extern NSString *const AVLinearPCMBitDepthKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
/// Whether the highest byte of a sample comes first.
extern NSString *const AVLinearPCMIsBigEndianKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
/// Whether samples are floats.
extern NSString *const AVLinearPCMIsFloatKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
/// Whether each channel is by itself.
extern NSString *const AVLinearPCMIsNonInterleaved API_AVAILABLE(macos(10.7), ios(4.0), watchos(2.0), tvos(9.0));
/// The type of the file, as an identifier of AudioToolbox.
extern NSString *const AVAudioFileTypeKey API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
/// How good an encoder is to be, as an AVAudioQuality.
extern NSString *const AVEncoderAudioQualityKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
/// How good it is to be when the bit rate varies.
extern NSString *const AVEncoderAudioQualityForVBRKey API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// The bits in a second.
extern NSString *const AVEncoderBitRateKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
/// The bits in a second for each channel.
extern NSString *const AVEncoderBitRatePerChannelKey API_AVAILABLE(macos(10.7), ios(4.0), watchos(2.0), tvos(9.0));
/// How strictly the bit rate is kept.
extern NSString *const AVEncoderBitRateStrategyKey API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// How many bits the samples had before.
extern NSString *const AVEncoderBitDepthHintKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
/// How loud and quiet parts are to be evened out.
extern NSString *const AVEncoderDynamicRangeControlConfigurationKey API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0));
/// Where the sound comes from.
extern NSString *const AVEncoderContentSourceKey API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0));
/// How often a packet can be decoded by itself.
extern NSString *const AVEncoderASPFrequencyKey API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0));
/// How rates are converted.
extern NSString *const AVSampleRateConverterAlgorithmKey API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// How carefully rates are converted, as an AVAudioQuality.
extern NSString *const AVSampleRateConverterAudioQualityKey API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// The bytes of a layout of channels.
extern NSString *const AVChannelLayoutKey API_AVAILABLE(macos(10.7), ios(4.0), watchos(2.0), tvos(9.0));
/// It is always the same.
extern NSString *const AVAudioBitRateStrategy_Constant API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// It is the same over a long time.
extern NSString *const AVAudioBitRateStrategy_LongTermAverage API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// It varies up to a limit.
extern NSString *const AVAudioBitRateStrategy_VariableConstrained API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// It varies as the sound needs it.
extern NSString *const AVAudioBitRateStrategy_Variable API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// The usual way.
extern NSString *const AVSampleRateConverterAlgorithm_Normal API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// The most careful way.
extern NSString *const AVSampleRateConverterAlgorithm_Mastering API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
/// The way that holds sound back least.
extern NSString *const AVSampleRateConverterAlgorithm_MinimumPhase API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));
enum __attribute__((enum_extensibility(open))) AVAudioQuality : NSInteger;
typedef enum AVAudioQuality AVAudioQuality;

/// How good something is to be, for the time it takes.
enum AVAudioQuality : NSInteger {
    /// The worst, and the fastest.
    AVAudioQualityMin = 0,
    /// Not good.
    AVAudioQualityLow = 32,
    /// In the middle.
    AVAudioQualityMedium = 64,
    /// Good.
    AVAudioQualityHigh = 96,
    /// The best, and the slowest.
    AVAudioQualityMax = 127
};
enum __attribute__((enum_extensibility(open))) AVAudioDynamicRangeControlConfiguration : NSInteger;
typedef enum AVAudioDynamicRangeControlConfiguration AVAudioDynamicRangeControlConfiguration;

/// What loud and quiet parts are evened out for.
enum AVAudioDynamicRangeControlConfiguration : NSInteger {
    /// They aren't.
    AVAudioDynamicRangeControlConfiguration_None = 0,
    /// For music.
    AVAudioDynamicRangeControlConfiguration_Music = 1,
    /// For speech.
    AVAudioDynamicRangeControlConfiguration_Speech = 2,
    /// For movies.
    AVAudioDynamicRangeControlConfiguration_Movie = 3,
    /// For capture.
    AVAudioDynamicRangeControlConfiguration_Capture = 4
};
enum __attribute__((enum_extensibility(open))) AVAudioContentSource : NSInteger;
typedef enum AVAudioContentSource AVAudioContentSource;

/// Where sound comes from, for those who decode it.
enum API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0)) AVAudioContentSource : NSInteger {
    /// It isn't said.
    AVAudioContentSource_Unspecified = -1,
    /// Not for use.
    AVAudioContentSource_Reserved = 0,
    /// Capture by Apple's programs, traditional.
    AVAudioContentSource_AppleCapture_Traditional = 1,
    /// Capture by Apple's programs, spatial.
    AVAudioContentSource_AppleCapture_Spatial = 2,
    /// Capture by Apple's programs, spatial enhanced.
    AVAudioContentSource_AppleCapture_Spatial_Enhanced = 3,
    /// Music by Apple's programs, traditional.
    AVAudioContentSource_AppleMusic_Traditional = 4,
    /// Music by Apple's programs, spatial.
    AVAudioContentSource_AppleMusic_Spatial = 5,
    /// AV by Apple's programs, traditional offline.
    AVAudioContentSource_AppleAV_Traditional_Offline = 6,
    /// AV by Apple's programs, spatial offline.
    AVAudioContentSource_AppleAV_Spatial_Offline = 7,
    /// AV by Apple's programs, traditional live.
    AVAudioContentSource_AppleAV_Traditional_Live = 8,
    /// AV by Apple's programs, spatial live.
    AVAudioContentSource_AppleAV_Spatial_Live = 9,
    /// Passed on by Apple's programs as it was.
    AVAudioContentSource_ApplePassthrough = 10,
    /// Capture, traditional.
    AVAudioContentSource_Capture_Traditional = 33,
    /// Capture, spatial.
    AVAudioContentSource_Capture_Spatial = 34,
    /// Capture, spatial enhanced.
    AVAudioContentSource_Capture_Spatial_Enhanced = 35,
    /// Music, traditional.
    AVAudioContentSource_Music_Traditional = 36,
    /// Music, spatial.
    AVAudioContentSource_Music_Spatial = 37,
    /// AV, traditional offline.
    AVAudioContentSource_AV_Traditional_Offline = 38,
    /// AV, spatial offline.
    AVAudioContentSource_AV_Spatial_Offline = 39,
    /// AV, traditional live.
    AVAudioContentSource_AV_Traditional_Live = 40,
    /// AV, spatial live.
    AVAudioContentSource_AV_Spatial_Live = 41,
    /// Passed on as it was.
    AVAudioContentSource_Passthrough = 42,
    /// Podcasts and audiobooks, traditional.
    AVAudioContentSource_Podcast_Audiobook_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 43,
    /// Podcasts and audiobooks, spatial.
    AVAudioContentSource_Podcast_Audiobook_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 44,
    /// Alarm, traditional.
    AVAudioContentSource_Alarm_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 45,
    /// Alarm, spatial.
    AVAudioContentSource_Alarm_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 46,
    /// Ringtone, traditional.
    AVAudioContentSource_Ringtone_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 47,
    /// Ringtone, spatial.
    AVAudioContentSource_Ringtone_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 48,
    /// Spoken response, traditional.
    AVAudioContentSource_SpokenResponse_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 49,
    /// Spoken response, spatial.
    AVAudioContentSource_SpokenResponse_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 50,
    /// Feedback sound, traditional.
    AVAudioContentSource_FeedbackSound_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 51,
    /// Feedback sound, spatial.
    AVAudioContentSource_FeedbackSound_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 52,
    /// Other system sound, traditional.
    AVAudioContentSource_OtherSystemSound_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 53,
    /// Other system sound, spatial.
    AVAudioContentSource_OtherSystemSound_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 54
};

#ifdef __cplusplus
}
#endif
