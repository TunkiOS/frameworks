#pragma once
#include <os/availability.h>
#import <Foundation/NSObject.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const AVFormatIDKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
extern NSString *const AVSampleRateKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
extern NSString *const AVNumberOfChannelsKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
extern NSString *const AVLinearPCMBitDepthKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
extern NSString *const AVLinearPCMIsBigEndianKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
extern NSString *const AVLinearPCMIsFloatKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
extern NSString *const AVLinearPCMIsNonInterleaved API_AVAILABLE(macos(10.7), ios(4.0), watchos(2.0), tvos(9.0));
extern NSString *const AVAudioFileTypeKey API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
extern NSString *const AVEncoderAudioQualityKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
extern NSString *const AVEncoderAudioQualityForVBRKey API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern NSString *const AVEncoderBitRateKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
extern NSString *const AVEncoderBitRatePerChannelKey API_AVAILABLE(macos(10.7), ios(4.0), watchos(2.0), tvos(9.0));
extern NSString *const AVEncoderBitRateStrategyKey API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern NSString *const AVEncoderBitDepthHintKey API_AVAILABLE(macos(10.7), ios(3.0), watchos(3.0), tvos(9.0));
extern NSString *const AVEncoderDynamicRangeControlConfigurationKey API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0));
extern NSString *const AVEncoderContentSourceKey API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0));
extern NSString *const AVEncoderASPFrequencyKey API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0));
extern NSString *const AVSampleRateConverterAlgorithmKey API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern NSString *const AVSampleRateConverterAudioQualityKey API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern NSString *const AVChannelLayoutKey API_AVAILABLE(macos(10.7), ios(4.0), watchos(2.0), tvos(9.0));
extern NSString *const AVAudioBitRateStrategy_Constant API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern NSString *const AVAudioBitRateStrategy_LongTermAverage API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern NSString *const AVAudioBitRateStrategy_VariableConstrained API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern NSString *const AVAudioBitRateStrategy_Variable API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern NSString *const AVSampleRateConverterAlgorithm_Normal API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern NSString *const AVSampleRateConverterAlgorithm_Mastering API_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));
extern NSString *const AVSampleRateConverterAlgorithm_MinimumPhase API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));
enum __attribute__((enum_extensibility(open))) AVAudioQuality : NSInteger;
typedef enum AVAudioQuality AVAudioQuality;

enum AVAudioQuality : NSInteger {
    AVAudioQualityMin = 0,
    AVAudioQualityLow = 32,
    AVAudioQualityMedium = 64,
    AVAudioQualityHigh = 96,
    AVAudioQualityMax = 127
};
enum __attribute__((enum_extensibility(open))) AVAudioDynamicRangeControlConfiguration : NSInteger;
typedef enum AVAudioDynamicRangeControlConfiguration AVAudioDynamicRangeControlConfiguration;

enum AVAudioDynamicRangeControlConfiguration : NSInteger {
    AVAudioDynamicRangeControlConfiguration_None = 0,
    AVAudioDynamicRangeControlConfiguration_Music = 1,
    AVAudioDynamicRangeControlConfiguration_Speech = 2,
    AVAudioDynamicRangeControlConfiguration_Movie = 3,
    AVAudioDynamicRangeControlConfiguration_Capture = 4
};
enum __attribute__((enum_extensibility(open))) AVAudioContentSource : NSInteger;
typedef enum AVAudioContentSource AVAudioContentSource;

enum API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0)) AVAudioContentSource : NSInteger {
    AVAudioContentSource_Unspecified = -1,
    AVAudioContentSource_Reserved = 0,
    AVAudioContentSource_AppleCapture_Traditional = 1,
    AVAudioContentSource_AppleCapture_Spatial = 2,
    AVAudioContentSource_AppleCapture_Spatial_Enhanced = 3,
    AVAudioContentSource_AppleMusic_Traditional = 4,
    AVAudioContentSource_AppleMusic_Spatial = 5,
    AVAudioContentSource_AppleAV_Traditional_Offline = 6,
    AVAudioContentSource_AppleAV_Spatial_Offline = 7,
    AVAudioContentSource_AppleAV_Traditional_Live = 8,
    AVAudioContentSource_AppleAV_Spatial_Live = 9,
    AVAudioContentSource_ApplePassthrough = 10,
    AVAudioContentSource_Capture_Traditional = 33,
    AVAudioContentSource_Capture_Spatial = 34,
    AVAudioContentSource_Capture_Spatial_Enhanced = 35,
    AVAudioContentSource_Music_Traditional = 36,
    AVAudioContentSource_Music_Spatial = 37,
    AVAudioContentSource_AV_Traditional_Offline = 38,
    AVAudioContentSource_AV_Spatial_Offline = 39,
    AVAudioContentSource_AV_Traditional_Live = 40,
    AVAudioContentSource_AV_Spatial_Live = 41,
    AVAudioContentSource_Passthrough = 42,
    AVAudioContentSource_Podcast_Audiobook_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 43,
    AVAudioContentSource_Podcast_Audiobook_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 44,
    AVAudioContentSource_Alarm_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 45,
    AVAudioContentSource_Alarm_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 46,
    AVAudioContentSource_Ringtone_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 47,
    AVAudioContentSource_Ringtone_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 48,
    AVAudioContentSource_SpokenResponse_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 49,
    AVAudioContentSource_SpokenResponse_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 50,
    AVAudioContentSource_FeedbackSound_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 51,
    AVAudioContentSource_FeedbackSound_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 52,
    AVAudioContentSource_OtherSystemSound_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 53,
    AVAudioContentSource_OtherSystemSound_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3)) = 54
};

#ifdef __cplusplus
}
#endif
