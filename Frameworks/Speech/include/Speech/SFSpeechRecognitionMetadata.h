#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class SFVoiceAnalytics;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.5), macos(11.3)) API_UNAVAILABLE(tvos)
@interface SFSpeechRecognitionMetadata : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic) double speakingRate;
@property (readonly, nonatomic) NSTimeInterval averagePauseDuration;
@property (readonly, nonatomic) NSTimeInterval speechStartTimestamp;
@property (readonly, nonatomic) NSTimeInterval speechDuration;
@property (readonly, nonatomic, nullable) SFVoiceAnalytics *voiceAnalytics;
@end

#ifdef __cplusplus
}
#endif
