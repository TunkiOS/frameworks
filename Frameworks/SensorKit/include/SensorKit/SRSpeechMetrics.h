#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>
#import <Speech/Speech.h>
#import <SoundAnalysis/SoundAnalysis.h>
#import <CoreMedia/CoreMedia.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, tvos, macos)
@interface SRSpeechExpression : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSString * _Nonnull version;
@property (readonly, assign, nonatomic) CMTimeRange timeRange;
@property (readonly, assign, nonatomic) double confidence;
@property (readonly, assign, nonatomic) double mood;
@property (readonly, assign, nonatomic) double valence;
@property (readonly, assign, nonatomic) double activation;
@property (readonly, assign, nonatomic) double dominance;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, tvos, macos)
@interface SRAudioLevel : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, assign, nonatomic) CMTimeRange timeRange;
@property (readonly, assign, nonatomic) double loudness;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SRSpeechMetricsSessionFlags : NSUInteger;
typedef enum SRSpeechMetricsSessionFlags SRSpeechMetricsSessionFlags;

enum API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, tvos, macos) SRSpeechMetricsSessionFlags : NSUInteger {
    SRSpeechMetricsSessionFlagsDefault = 0,
    SRSpeechMetricsSessionFlagsBypassVoiceProcessing = (1U << 0)
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, tvos, macos)
@interface SRSpeechMetrics : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSString * _Nonnull sessionIdentifier;
@property (readonly, assign, nonatomic) SRSpeechMetricsSessionFlags sessionFlags;
@property (readonly, nonatomic, strong) NSDate * _Nonnull timestamp;
@property (readonly, assign, nonatomic) NSTimeInterval timeSinceAudioStart API_AVAILABLE(ios(17.2)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nonatomic, strong, nullable) SRAudioLevel *audioLevel;
@property (readonly, nonatomic, strong, nullable) SFSpeechRecognitionResult *speechRecognition;
@property (readonly, nonatomic, strong, nullable) SNClassificationResult *soundClassification;
@property (readonly, nonatomic, strong, nullable) SRSpeechExpression *speechExpression;
@end

#ifdef __cplusplus
}
#endif
